import 'package:flutter/material.dart';

/// Use InputDecorator's own border tween, so the focus pulse follows the
/// actual field edge and excludes labels, validation messages and counters.
class AppFieldOutline extends OutlineInputBorder {
  AppFieldOutline(OutlineInputBorder base, this.focus)
    : super(
        borderSide: base.borderSide,
        borderRadius: base.borderRadius,
        gapPadding: base.gapPadding,
      );

  final double focus;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    final border = super.lerpFrom(a, t);
    if (a is! AppFieldOutline || border is! OutlineInputBorder) return border;
    return AppFieldOutline(border, a.focus + (focus - a.focus) * t);
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    if (focus > 0 && gapExtent == 0 && borderSide.style != BorderStyle.none) {
      final pulse = 4 * focus * (1 - focus);
      final spread = 2 * focus + 2 * pulse;
      canvas.drawRRect(
        borderRadius.toRRect(rect).inflate(spread / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = spread
          ..color = borderSide.color.withValues(
            alpha: .10 * focus + .16 * pulse,
          ),
      );
    }
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }
}
