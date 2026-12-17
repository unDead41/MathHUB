import 'package:flutter/material.dart';

abstract final class AppColors {
  static Color fieldSurfaceFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF101318)
      : const Color(0xFFF8F9FB);
  static Color subtleBorderFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF282D36)
      : const Color(0xFFDCE1E8);
  static Color mutedInkFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF9AA6B8)
      : const Color(0xFF59697D);

  static const Color primary = Color(0xFF2458E6);
  static const Color primaryDark = Color(0xFF173FAF);
  static const Color primarySoft = Color(0xFFE3ECFF);

  static Color boardAction(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFABC3E7)
      : const Color(0xFF2459A4);
  static Color onBoardAction(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF17212F) : Colors.white;

  static Color focusRingFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFF2F4F7)
      : const Color(0xFF273C52);

  static Color purpleForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFC5B4DC)
      : const Color(0xFF60457F);

  static Color draftForegroundFor(Brightness brightness) =>
      neutralForegroundFor(brightness);

  static Color lockedForegroundFor(Brightness brightness) =>
      purpleForegroundFor(brightness);

  static Color menuFocusInkFor(Brightness brightness) =>
      purpleForegroundFor(brightness);

  static Color menuFocusFillFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF33323C)
      : const Color(0xFFF5F2F9);

  static Color stepActiveFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFC5B4DC)
      : const Color(0xFF765691);

  static Color onStepActiveFor(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF1C2025) : Colors.white;

  static double scrimAlphaFor(Brightness brightness) =>
      brightness == Brightness.dark ? 0.56 : 0.36;

  static double gridAlphaFor(Brightness brightness) =>
      brightness == Brightness.dark ? 0.55 : 0.36;

  static Color menuEdge(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFF5F596C)
      : const Color(0xFFC8BED4);

  static const Color secondary = Color(0xFF5A55C9);

  static const Color background = Color(0xFFEDF3FC);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFEFF4FB);
  static const Color surfaceMuted = Color(0xFFF6F8FD);

  static const Color textPrimary = Color(0xFF142448);
  static const Color textSecondary = Color(0xFF536582);

  static const Color border = Color(0xFFC0CFE5);

  static const Color success = Color(0xFF0A865D);
  static const Color successSoft = Color(0xFFE5F5ED);

  static const Color warning = Color(0xFFE67F14);
  static const Color warningAccent = Color(0xFFF5A000);
  static const Color warningSoft = Color(0xFFFFF1DE);

  static const Color danger = Color(0xFFD43F50);
  static const Color dangerSoft = Color(0xFFFFE9ED);

  static const Color info = primary;
  static const Color infoSoft = Color(0xFFE3ECFF);

  static const Color _neutralTextLight = Color(0xFF526174);
  static const Color _neutralTextDark = Color(0xFFA8B2BF);
  static const Color _successTextLight = Color(0xFF126B46);
  static const Color _successTextDark = Color(0xFF8DD9A5);
  static const Color _warningTextLight = Color(0xFF855018);
  static const Color _warningTextDark = warningAccent;
  static const Color _dangerTextLight = Color(0xFFA92E43);
  static const Color _dangerTextDark = Color(0xFFDDA0A8);
  static const Color _infoTextDark = Color(0xFFB1C2E4);

  static Color neutralForegroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? _neutralTextDark : _neutralTextLight;
  }

  static Color infoForegroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? _infoTextDark : primaryDark;
  }

  static Color successForegroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? _successTextDark : _successTextLight;
  }

  static Color warningForegroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? _warningTextDark : _warningTextLight;
  }

  static Color dangerForegroundFor(Brightness brightness) {
    return brightness == Brightness.dark ? _dangerTextDark : _dangerTextLight;
  }
}
