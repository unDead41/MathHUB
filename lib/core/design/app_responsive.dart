import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Viewport tiers shared by component geometry and list density. A desktop
/// card keeps its desktop tier even when placed in a narrow sidebar.
enum AppViewportDensity {
  phone(.6),
  tablet(.8),
  desktop(1);

  const AppViewportDensity(this._factor);
  final double _factor;

  static AppViewportDensity forWidth(double width) {
    if (width < 600) return phone;
    if (width < 1200) return tablet;
    return desktop;
  }

  /// Scale visual dimensions and whitespace. Text and input targets have
  /// their own accessibility-aware sizing rules.
  double visualSize(double desktopSize) =>
      (desktopSize * _factor).roundToDouble();
}

/// Single app-wide typography density control, shared by every role and theme.
/// Layout continues to use available logical space rather than a scaled canvas.
abstract final class AppResponsiveTypography {
  /// Change this one value to tune normal app text across all modules.
  static const double appFontScale = .82;

  static double viewportFactor(double width) {
    return appFontScale - .06 * (1 - ((width - 480) / 720).clamp(0.0, 1.0));
  }
}

/// Composes viewport typography with the OS's potentially nonlinear text scaler.
/// The app preference can reduce normal text, while OS large text remains a
/// minimum. Narrow screens cannot reduce enlarged accessibility text.
class AppResponsiveTextScaler extends TextScaler {
  final TextScaler systemScaler;
  final double preferredScale;
  final double viewportWidth;
  final double designScale;

  const AppResponsiveTextScaler({
    required this.systemScaler,
    required this.preferredScale,
    required this.viewportWidth,
    this.designScale = 1,
  });

  @override
  double scale(double fontSize) {
    final nominal = fontSize * designScale;
    // TT density adjusts the normal baseline only. OS enlargement is already
    // relative to the original size, including for nonlinear font scaling.
    final system = systemScaler.scale(fontSize);
    // The slider is relative to the text shown at 100% on this viewport.
    // Keep the device's enlarged size as a minimum for each individual font.
    final normal = fontSize < 12
        ? nominal
        : math.max(
            math.min(nominal, 11.0),
            nominal * AppResponsiveTypography.viewportFactor(viewportWidth),
          );
    final selected = normal * preferredScale;
    return system > fontSize ? math.max(system, selected) : selected;
  }

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is AppResponsiveTextScaler &&
      other.systemScaler == systemScaler &&
      other.preferredScale == preferredScale &&
      other.viewportWidth == viewportWidth &&
      other.designScale == designScale;

  @override
  int get hashCode =>
      Object.hash(systemScaler, preferredScale, viewportWidth, designScale);
}
