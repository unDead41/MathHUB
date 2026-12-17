import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/design/app_design.dart';

enum AmbientPattern { circular, ripple, triangle }

class _Dot {
  _Dot(this.position, this.phase, this.spectrum) : heading = phase;
  Offset position;
  Offset velocity = Offset.zero;
  final double phase;
  // Assigned once, independently of position, heading and wave phase.
  final double spectrum;
  double heading;
  double heat = 0;
}

/// The renderer supplies a body-local canvas and the same live text/icon
/// exclusion rectangles as the static grid. Only paint invalidates on a tick.
class AppAmbientWaves extends ChangeNotifier {
  AppAmbientWaves({this.population, double spacing = 24}) : _gap = spacing;

  /// An explicit pool lets a custom foreground reuse the moving dots.
  final int? population;
  final double _gap;
  final _random = math.Random();
  final _dots = <_Dot>[];
  final _bins = <int, List<_Dot>>{};
  int _columns = 0;
  double _paintedAt = 0;
  Size _bounds = Size.zero;
  double _pitch = 0;
  double _time = 0, _age = 0, _lastPoint = -1;
  Offset _pointer = Offset.zero, _origin = Offset.zero;
  int _wave = -1;
  double _angle = 0;
  double speed = 1;

  @visibleForTesting
  double get debugPitch => _pitch;

  @visibleForTesting
  static void Function(AmbientPattern, Offset, double, double)? debugDot;

  static const _halo = AppDesignContract.canvasDotHaloRadius;
  static const _inset = _halo + 1;
  static const _period = 3.7;
  static const _spectrum = [
    Color(0xff538bfa),
    Color(0xff13bebb),
    Color(0xff76b947),
    Color(0xffe58529),
    Color(0xffed5277),
    Color(0xff9966ea),
  ];

  void advance(Duration elapsed) {
    final dt = math.min(
      .1,
      elapsed.inMicroseconds / Duration.microsecondsPerSecond,
    );
    _time += dt;
    _age += dt * speed;
    if (_age >= _period) _begin();
    notifyListeners();
  }

  void point(Offset local, {bool tap = false}) {
    if (!_bounds.contains(local)) return;
    _pointer = local;
    _lastPoint = _time;
    if (tap) _begin(local);
  }

  void _begin([Offset? tap]) {
    _age = 0;
    if (tap == null) _wave++;
    _angle = _random.nextDouble() * 2 * math.pi;
    _origin =
        tap ??
        Offset(
          _bounds.width * (.16 + _random.nextDouble() * .68),
          _bounds.height * (.15 + _random.nextDouble() * .70),
        );
  }

  int _bin(Offset p) => (p.dy ~/ _gap) * _columns + (p.dx ~/ _gap);

  // Each accepted movement updates the spatial index before the next dot
  // moves, so two neighbouring particles cannot converge on the same gap.
  bool _free(Offset point, [_Dot? self]) {
    final cell = _bin(point);
    for (int row = -1; row <= 1; row++) {
      for (int col = -1; col <= 1; col++) {
        final near = _bins[cell + row * _columns + col];
        if (near == null) continue;
        for (final dot in near) {
          if (dot != self &&
              (dot.position - point).distanceSquared < _gap * _gap) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void _move(_Dot dot, Offset flow, double heat, double dt) {
    dot.heat += (heat - dot.heat) * (1 - math.exp(-dt * (heat > .1 ? 12 : 5)));
    dot.heading +=
        dt *
        (.53 * math.sin(_time * .83 + dot.phase) +
            .38 * math.cos(dot.phase * 3));
    final wind =
        Offset.fromDirection(dot.heading, 14 + 4 * math.sin(dot.phase)) +
        Offset(
          4 * math.sin(dot.position.dy * .017 + _time * .83),
          4 * math.cos(dot.position.dx * .018 - _time * .69),
        );
    final desired = wind + flow + const Offset(8, -5) * dot.heat;
    dot.velocity = Offset.lerp(dot.velocity, desired, 1 - math.exp(-dt * 7))!;
    final step =
        dot.velocity *
        (dt * math.min(1.0, 30 / math.max(1, dot.velocity.distance)));
    final next = dot.position + step;
    if (next.dx < _inset || next.dx > _bounds.width - _inset) {
      dot.heading = math.pi - dot.heading;
      dot.velocity = Offset(-dot.velocity.dx * .5, dot.velocity.dy);
      return;
    }
    if (next.dy < _inset || next.dy > _bounds.height - _inset) {
      dot.heading = -dot.heading;
      dot.velocity = Offset(dot.velocity.dx, -dot.velocity.dy * .5);
      return;
    }
    if (!_free(next, dot)) {
      dot.heading += math.pi * .67;
      dot.velocity = Offset(-dot.velocity.dy, dot.velocity.dx) * .5;
      return;
    }
    final before = _bin(dot.position), after = _bin(next);
    if (before != after) {
      _bins[before]!.remove(dot);
      (_bins[after] ??= []).add(dot);
    }
    dot.position = next;
  }

  void _scatter(Size size, double pitch) {
    _bounds = size;
    _pitch = pitch;
    _dots.clear();
    _bins.clear();
    const inset = _inset;
    if (size.shortestSide <= 2 * inset) return;
    final target =
        population ??
        (size.width * size.height / (pitch * pitch)).round().clamp(1, 610);
    _columns = (size.width / _gap).ceil() + 2;
    for (var n = 0; n < target * 8 && _dots.length < target; n++) {
      final point = Offset(
        inset + _random.nextDouble() * (size.width - 2 * inset),
        inset + _random.nextDouble() * (size.height - 2 * inset),
      );
      if (!_free(point)) continue;
      final dot = _Dot(
        point,
        _random.nextDouble() * 2 * math.pi,
        _random.nextDouble(),
      );
      (_bins[_bin(point)] ??= []).add(dot);
      _dots.add(dot);
    }
    _begin();
  }

  void paint(
    Canvas canvas,
    Size size,
    double pitch,
    List<Rect> obstacles,
    Color tint,
    Color connection, {
    void Function(Offset point, double strength, double spectrum)? sample,
  }) {
    if (size != _bounds || pitch != _pitch) _scatter(size, pitch);
    if (_dots.isEmpty) return;
    final mode = AmbientPattern.values[_wave % AmbientPattern.values.length];
    final envelope = math.min(
      1.0,
      math.min(_age / .36, (_period - _age) / .62),
    );
    final width = (size.shortestSide * .155).clamp(48.0, 112.0);
    final radius = Offset(
      math.max(_origin.dx, size.width - _origin.dx),
      math.max(_origin.dy, size.height - _origin.dy),
    ).distance;
    final ripple = mode == AmbientPattern.ripple;
    final front = (_age / _period) * (radius + (ripple ? 2.3 : .8) * width);
    final normals = mode == AmbientPattern.triangle
        ? [
            for (int i = 0; i < 3; i++)
              Offset.fromDirection(_angle + i * math.pi * 2 / 3),
          ]
        : null;
    // Inflate once per obstacle, not once per obstacle for every dot.
    final protected = [
      for (final r in obstacles)
        if (!r.isEmpty) r.inflate(AppDesignContract.canvasDotSafeZone + _halo),
    ];
    final paint = Paint();
    final touch = (1 - (_time - _lastPoint) / .85).clamp(0.0, 1.0);
    final scale = (size.width / 600).clamp(1.0, 1.4);
    final dt = (_time - _paintedAt).clamp(0.0, .08);
    _paintedAt = _time;
    for (final dot in _dots) {
      final delta = dot.position - _origin;
      var distance = delta.distance;
      var normalAngle = delta.direction;
      if (normals != null) {
        distance = 0;
        for (final normal in normals) {
          final projected = normal.dx * delta.dx + normal.dy * delta.dy;
          if (projected > distance) {
            distance = projected;
            normalAngle = normal.direction;
          }
        }
      }
      final z = normals != null
          ? (.76 * front - distance) / (.56 * width)
          : (front - distance) / width;
      final pass = ripple
          ? math.exp(-5 * z * z) -
                .73 * math.exp(-5 * (z - 1.34) * (z - 1.34)) +
                .44 * math.exp(-5 * (z - 2.68) * (z - 2.68))
          : math.exp(-z * z);
      final crest = envelope * pass * (distance / 22).clamp(0.0, 1.0);
      final heat = touch > 0
          ? touch *
                (1 - (_pointer - dot.position).distance / 104).clamp(0.0, 1.0)
          : 0.0;
      final phase = dot.phase + _time * .78;
      if (dt > 0) {
        final bend = ripple
            ? .1
            : normals == null
            ? math.pi / 2 + z * 1.5
            : .62 * math.cos(z * 1.35);
        final flow = Offset.fromDirection(normalAngle + bend, crest * 27);
        _move(dot, flow, heat, dt);
      }
      final point = dot.position;
      if (protected.any((zone) => zone.contains(point))) continue;
      final strength =
          (.36 + .18 * math.sin(phase) + .76 * crest.abs() + dot.heat).clamp(
            0.0,
            1.0,
          );
      if (sample != null) {
        sample(point, strength, dot.spectrum);
        continue;
      }
      final r = (.45 + .50 * strength) * scale;
      final hueIndex = dot.spectrum * _spectrum.length;
      final band = hueIndex.floor();
      final tone = Color.lerp(
        _spectrum[band],
        _spectrum[(band + 1) % _spectrum.length],
        hueIndex - band,
      )!;
      final ink = Color.lerp(
        tone,
        dot.phase < .45 ? connection : tint,
        dot.phase < .45 ? .72 : .14,
      )!;
      final glow = strength > .64;
      if (glow) {
        paint.color = ink.withValues(alpha: (strength - .64) * .26);
        canvas.drawCircle(point, _halo, paint);
      }
      paint.color = ink.withValues(alpha: math.min(1, .28 + .96 * strength));
      canvas.drawCircle(point, r, paint);
      debugDot?.call(mode, point, r, glow ? _halo : r);
    }
  }
}
