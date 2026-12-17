import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'icon_motion.dart';

/// Emberlyn's outline mark, drawn in its original 24 × 24 coordinate space.
/// Labels and tap targets belong to the surrounding destination or shortcut.
class EmberlynIcon extends StatelessWidget {
  const EmberlynIcon({super.key, this.size = 23, this.active = false});

  static const accent = Color(0xffff8a88);
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final contrast = MediaQuery.highContrastOf(context);
    final ink = contrast
        ? (dark ? const Color(0xffffb4b2) : const Color(0xff991b1b))
        : (dark ? accent : const Color(0xffca4047));
    return IconMotion.draw(
      move: IconMove.nod,
      identity: EmberlynIcon,
      active: active,
      draw: (phase) => CustomPaint(
        size: Size.square(size),
        painter: _EmberlynOutline(ink, phase),
      ),
    );
  }
}

class _EmberlynOutline extends CustomPainter {
  const _EmberlynOutline(this.ink, this.phase);
  final Color ink;
  final double phase;

  static final _bun = Path()
    ..moveTo(15.1, 4.25)
    ..arcToPoint(
      const Offset(19.54, 7.92),
      radius: const Radius.circular(3.37),
      largeArc: true,
    );

  static final _mark = Path()
    ..moveTo(2.85, 11.55)
    ..cubicTo(3.32, 6.63, 6.95, 3.7, 12, 3.7)
    ..cubicTo(17.05, 3.7, 20.75, 6.75, 21.15, 11.8)
    ..cubicTo(21.4, 14.7, 23.35, 16.85, 21.8, 19.6)
    ..cubicTo(20.55, 21.72, 17.97, 22.15, 15.65, 21.1)
    ..moveTo(2.85, 11.55)
    ..cubicTo(2.55, 14.65, 0.65, 16.85, 2.2, 19.6)
    ..cubicTo(3.45, 21.72, 6.03, 22.15, 8.35, 21.1)
    ..moveTo(6.2, 13.3)
    ..quadraticBezierTo(8.62, 12.38, 9.65, 9.65)
    ..quadraticBezierTo(11.31, 12.39, 13.95, 12.9)
    ..quadraticBezierTo(14.45, 11.58, 14.4, 9.7)
    ..quadraticBezierTo(15.66, 12.3, 17.8, 13.3)
    ..cubicTo(17.8, 20.9, 6.2, 20.9, 6.2, 13.3)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 24);
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_mark, stroke);
    // Follow the head a moment later, pivoting at the hairline.
    final t = ((phase - .15) / .85).clamp(0.0, 1.0);
    if (t > 0 && t < 1) {
      final flick = math.sin(3 * math.pi * t) * (1 - t);
      canvas.translate(17, 6);
      canvas.rotate(.56 * flick);
      canvas.scale(1 + .27 * flick);
      canvas.translate(-17, -6);
    }
    canvas.drawPath(_bun, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EmberlynOutline oldDelegate) =>
      oldDelegate.ink != ink || oldDelegate.phase != phase;
}
