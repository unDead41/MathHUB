import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

// Clockwise in eighth-turns. Keep the sequence continuous across the back.
enum EmberlynView {
  front,
  frontRight,
  right,
  backRight,
  back,
  backLeft,
  left,
  frontLeft;

  bool get rear => this == back || this == backLeft || this == backRight;

  // Match the original chibi's round head and short legs at the four
  // intermediate angles. Keep the crown and the soles on their marks.
  Offset register(double x, double y) {
    if (index.isEven) return Offset(x, y);
    final head = _Joint._ramp(y, 73, 49);
    final chin = y < 55 ? (y - 3) / 52 : (96 - y) / 41;
    return Offset(
      x + (x - 50) * (rear ? .14 : .11) * head,
      y + 2.8 * chin.clamp(0.0, 1.0),
    );
  }
}

/// Displacements in the sprite's 100-unit coordinate system. Long hair
/// trails the head further than the ribbon, collar and pleated skirt.
typedef EmberlynDrape = ({
  double swing,
  double fall,
  double flutter,
  double spread,
  double skirt,
  double bounce,
});

/// One continuous surface keeps the outlines closed between adjacent locks.
/// The face, hair roots, shoulders and feet remain registered to the drawing.
class EmberlynMotion extends CustomPainter {
  const EmberlynMotion(
    this.image,
    this.view,
    this.drape, {
    this.directPaint = false,
  });
  final ui.Image image;
  final EmberlynView view;
  final EmberlynDrape drape;
  final bool directPaint;

  static final _rigs = <EmberlynView, _Rig>{};

  @override
  void paint(Canvas canvas, Size size) {
    if (directPaint) {
      _paintSprite(canvas, size);
      return;
    }
    final rig = _rigs.putIfAbsent(view, () => _Rig(view));
    final points = Float32List.fromList(rig.pose);
    for (final (i, joint) in rig.joints) {
      final offset = joint.move(drape);
      points[i] += offset.dx;
      points[i + 1] += offset.dy;
    }
    final mesh = ui.Vertices.raw(
      ui.VertexMode.triangles,
      points,
      textureCoordinates: _Rig.rest,
      indices: _Rig.triangles,
    );
    final texture = ui.ImageShader(
      // CanvasKit releases its source handle when the shader is disposed.
      // Keep the handle owned by Image alive for the next frame.
      kIsWeb ? image.clone() : image,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.diagonal3Values(100 / image.width, 100 / image.height, 1).storage,
      filterQuality: FilterQuality.medium,
    );
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawVertices(mesh, BlendMode.srcOver, Paint()..shader = texture);
    canvas.restore();
    texture.dispose();
    mesh.dispose();
  }

  // Use the original PNG directly on phones. No vertex texture or shader
  // is needed, and the face stays aligned with the independently drawn eyes.
  void _paintSprite(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.low;
    final sx = image.width / 100, sy = image.height / 100;
    final dx = size.width / 100, dy = size.height / 100;
    void section(
      double l,
      double t,
      double r,
      double b, {
      double left = 0,
      double right = 0,
      double top = 0,
      double bottom = 0,
    }) {
      canvas.drawImageRect(
        image,
        Rect.fromLTRB(l * sx, t * sy, r * sx, b * sy),
        Rect.fromLTRB(
          (l + left) * dx,
          (t + top) * dy,
          (r + right) * dx,
          (b + bottom) * dy,
        ),
        paint,
      );
    }

    if (drape == _stillDrape) {
      section(0, 0, 100, 100);
      return;
    }
    final left = view == EmberlynView.left ? 0.0 : 26.0;
    final right = view == EmberlynView.right ? 100.0 : 72.0;
    // Pin the fringe and jaw. Let only the outer tips and hem trail a jump.
    section(0, 0, 100, 26, top: drape.bounce, right: .16 * drape.flutter);
    section(0, 26, 100, 54);
    if (left > 0) {
      section(
        0,
        54,
        left,
        100,
        left: .47 * (drape.swing - drape.spread),
        bottom: .65 * drape.fall,
      );
    }
    if (right < 100) {
      section(
        right,
        54,
        100,
        100,
        right: .47 * (drape.swing + drape.spread),
        bottom: .65 * drape.fall,
      );
    }
    final hem = .24 * drape.skirt;
    section(left, 54, right, 78, bottom: hem);
    section(left, 78, right, 100, top: hem);
  }

  static const EmberlynDrape _stillDrape = (
    swing: 0,
    fall: 0,
    flutter: 0,
    spread: 0,
    skirt: 0,
    bounce: 0,
  );

  @override
  bool shouldRepaint(EmberlynMotion old) =>
      image != old.image ||
      view != old.view ||
      drape != old.drape ||
      directPaint != old.directPaint;
}

class _Rig {
  static const n = 32, stride = n + 1;
  static final rest = Float32List.fromList([
    for (var y = 0; y <= n; y++)
      for (var x = 0; x <= n; x++) ...[100 * x / n, 100 * y / n],
  ]);
  static final triangles = Uint16List.fromList([
    for (var j = 0; j < stride * n; j++)
      if (j % stride < n) ...[
        j,
        j + 1,
        j + stride,
        j + 1,
        j + stride + 1,
        j + stride,
      ],
  ]);

  _Rig(EmberlynView view) {
    for (var i = 0; i < rest.length; i += 2) {
      final p = view.register(rest[i], rest[i + 1]);
      pose[i] = p.dx;
      pose[i + 1] = p.dy;
      final joint = _Joint.bind(view, rest[i], rest[i + 1]);
      if (joint.movable) joints.add((i, joint));
    }
  }
  final pose = Float32List(rest.length);
  final joints = <(int, _Joint)>[];
}

// Bind once per view. The two profile sprites have different proportions.
class _Joint {
  const _Joint(
    this.side,
    this.hair,
    this.lock,
    this.ribbon,
    this.hem,
    this.tie,
    this.bun,
    this.fringe,
    this.coat,
  );
  final double side, hair, lock, ribbon, hem, tie, bun, fringe, coat;

  bool get movable =>
      hair + lock + ribbon + hem + tie + bun + fringe + coat > 0;

  static double _ramp(double x, double a, double b) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  factory _Joint.bind(EmberlynView view, double x, double y) {
    final (center, bowX, bowY) = switch (view) {
      EmberlynView.front => (48.2, 75.0, 24.0),
      EmberlynView.frontLeft => (42.5, 65.0, 26.0),
      EmberlynView.frontRight => (54.5, -20.0, 25.0),
      EmberlynView.backLeft => (45.0, 65.0, 25.0),
      EmberlynView.backRight => (55.0, -20.0, 25.0),
      EmberlynView.left => (37.0, 58.5, 26.0),
      EmberlynView.right => (61.0, 37.0, 25.0),
      EmberlynView.back => (50.0, 25.0, 25.0),
    };
    final d = (x - center).abs();
    final side = x < center ? -1.0 : 1.0;
    final front = view == EmberlynView.front;
    final back = view.rear;
    final outer = switch (view) {
      EmberlynView.front ||
      EmberlynView.frontLeft ||
      EmberlynView.frontRight => _ramp(d, 17, 27),
      EmberlynView.left => _ramp(x, 49, 65),
      EmberlynView.right => _ramp(x, 49, 33),
      EmberlynView.back ||
      EmberlynView.backLeft ||
      EmberlynView.backRight => 1.0,
    };
    final hair = outer * _ramp(y, 39, 91);
    final lock = front
        ? _ramp(d, 9, 18) *
              _ramp(d, 34, 25) *
              _ramp(y, 48, 64) *
              _ramp(y, 71, 64)
        : 0.0;
    final ribbon =
        _ramp((x - bowX).abs(), 13, 5) *
        _ramp(y, bowY, bowY + 16) *
        _ramp(y, bowY + 25, bowY + 17);
    // Keep the centre of the hem attached to the legs. The outer pleats
    // pivot at the waistband and lift independently of the coat.
    final hem = back
        ? 0.0
        : _ramp(d, 4, 14) *
              _ramp(d, 22, 15) *
              _ramp(y, 73, 79) *
              _ramp(y, 85, 79);
    final tie = front
        ? _ramp(d, 8, 4) * _ramp(y, 56, 63) * _ramp(y, 69, 64)
        : 0.0;
    final coat = front
        ? _ramp(d, 14, 9) * _ramp(y, 63, 73) * _ramp(y, 79, 73)
        : 0.0;
    final bunX = switch (view) {
      EmberlynView.front => 69.0,
      EmberlynView.frontLeft || EmberlynView.backLeft => 62.0,
      EmberlynView.frontRight || EmberlynView.backRight => 39.0,
      EmberlynView.left => 62.0,
      EmberlynView.right => 47.0,
      EmberlynView.back => 29.0,
    };
    final bun = _ramp((x - bunX).abs(), 19, 8) * _ramp(y, 24, 7);
    // Only the centre bang reaches between the eyes. Pin both lash lines.
    final fringe = front
        ? _ramp(d, 5, 2) * _ramp(y, 23, 39) * _ramp(y, 46, 41)
        : 0.0;
    return _Joint(side, hair, lock, ribbon, hem, tie, bun, fringe, coat);
  }

  Offset move(EmberlynDrape m) {
    final flick = m.flutter;
    return Offset(
      hair * (m.swing + side * m.spread) +
          lock * (.4 * flick + side * .35 * m.spread) +
          ribbon * flick +
          bun * (.19 * flick - .12 * m.swing) +
          fringe * .37 * flick +
          coat * .42 * m.skirt +
          tie * .4 * flick +
          hem * (m.skirt + side * .65 * m.spread),
      hair * (m.fall + side * .3 * m.swing - .42 * m.spread) +
          lock * (.45 * m.fall + side * .3 * flick) +
          ribbon * (.38 * m.fall - .32 * flick.abs()) +
          bun * m.bounce +
          fringe * .26 * m.fall +
          coat * .15 * (m.fall - m.spread) +
          tie * .3 * m.fall +
          hem * (.36 * m.fall - .58 * m.spread + side * .4 * m.skirt),
    );
  }
}
