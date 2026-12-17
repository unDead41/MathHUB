import 'package:flutter/material.dart';

import 'app_responsive.dart';
import 'app_field_outline.dart';

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  static const double tightGap = 4;
  static const double chipGap = 8;
  static const double cardGap = 12;
  static const double componentGap = 14;
  static const double controlGap = 10;
  static const double compactGap = 6;
  static const double sectionGap = 16;

  static const double pageHorizontal = 20;
  static const double pageHorizontalDesktop = 32;

  static const double cardPadding = 12;
  static const double formGap = 18;

  static const double headerTopPadding = 10;
  static const double headerBottomPadding = 8;
  static const double headerSyncGap = 2;
  static const double modulePageTop = 12;
  static const double modulePageBottom = 24;
  static const double bottomBarClearance = 96;
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double input = 9;
  static const double button = 9;
  static const double control = 9;
  static const double icon = 14;
  static const double card = 12;
  static const double largeCard = 24;
  static const double hero = 24;
  static const double dialog = 20;
  static const double sheet = 20;
  static const double pill = 999;
  static const double badge = 999;
}

/// Shared visual sizing for compact, non-interactive status pills.
abstract final class AppPillSizing {
  static const compactPadding = EdgeInsets.symmetric(
    horizontal: 4.5,
    vertical: .9,
  );
  static const double compactFontSize = 9.5;
  static const double lineHeight = 1.2;
  static const double iconSize = compactFontSize * lineHeight;
}

abstract final class AppBorderWidth {
  static const double hairline = 1;
  static const double strong = 1.5;
  static const double focus = 2;
}

/// Keep the scope mounted across role changes to preserve the navigator.
class AppReadingScope extends InheritedWidget {
  const AppReadingScope({
    super.key,
    required this.enabled,
    required super.child,
  });
  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppReadingScope>()?.enabled ??
      false;

  static TextStyle section(BuildContext context) => of(context)
      ? AppTypography.h3.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -.25,
        )
      : AppTypography.compactHeading;

  static double recordSize(BuildContext context) =>
      of(context) ? 16 : AppFontSizes.compactBody;

  @override
  bool updateShouldNotify(AppReadingScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Header-only density, inherited by shared buttons and selectors.
class AppHeaderControlScope extends InheritedWidget {
  const AppHeaderControlScope({super.key, required super.child});
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppHeaderControlScope>() !=
      null;

  /// Only header actions collapse. Body actions and filter labels stay visible.
  static bool isPhoneHeader(BuildContext context) =>
      of(context) && MediaQuery.sizeOf(context).width < AppBreakpoints.compact;

  @override
  bool updateShouldNotify(AppHeaderControlScope oldWidget) => false;
}

/// Canonical control geometry shared across modules.
/// Heights are minimums: translated/wrapped/enlarged text may grow naturally.
abstract final class AppControlSizing {
  static const double compactHeight = 32;
  static const double phoneFilterHeight = 26;
  static const double phoneFilterInset = 3;
  static const double phoneTabInset = 1;
  static const double tabletHeight = 32;
  static const double desktopHeight = 34;
  static const double smallHeight = 32;
  static const double headerHeight = 28;
  static const headerPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 4,
  );
  static const double minimumWidth = 44;
  static const double icon = 16;
  static const double standaloneIcon = 24;
  static double standaloneIconFor(BuildContext context) =>
      AppHeaderControlScope.of(context)
      ? AppViewportDensity.forWidth(MediaQuery.sizeOf(context).width)
            .visualSize(standaloneIcon)
      : standaloneIcon;
  static const double dialogIcon = 14;
  static const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 6);
  static const smallPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 6);
  static const fieldPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );
  static const double searchIconExtent = 38;
  static const double fieldHeight = 36;

  static BoxConstraints fieldConstraints(BuildContext context) =>
      BoxConstraints(
        minHeight: heightFor(context).clamp(fieldHeight, double.infinity),
      );

  /// Set a floor only. Extra lines for validation and accessibility can grow.
  static InputDecoration singleLine(
    BuildContext context,
    InputDecoration decoration,
  ) {
    final height = fieldConstraints(context).minHeight;
    final iconBox = BoxConstraints.tightFor(width: fieldHeight, height: height);
    final theme = InputDecorationTheme.of(context);
    final idle = decoration.enabledBorder ?? theme.enabledBorder;
    final focus = decoration.focusedBorder ?? theme.focusedBorder;
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.highContrastOf(context) &&
        idle.runtimeType == OutlineInputBorder &&
        focus.runtimeType == OutlineInputBorder;
    return decoration.copyWith(
      enabledBorder: animate
          ? AppFieldOutline(idle as OutlineInputBorder, 0)
          : null,
      focusedBorder: animate
          ? AppFieldOutline(focus as OutlineInputBorder, 1)
          : null,
      isDense: true,
      hintMaxLines: decoration.hintMaxLines ?? 1,
      contentPadding: decoration.contentPadding ?? padding,
      // InputDecorator includes helper/error space in its minimum height.
      // A zero-width strut keeps the painted outline itself at field height.
      suffixIcon: decoration.suffixIcon ?? SizedBox(width: 0, height: height),
      constraints: decoration.constraints ?? BoxConstraints(minHeight: height),
      suffixIconConstraints:
          decoration.suffixIconConstraints ??
          (decoration.suffixIcon == null
              ? BoxConstraints(minHeight: height)
              : iconBox),
      prefixIconConstraints: decoration.prefixIconConstraints ?? iconBox,
    );
  }

  static bool compactFilters(BuildContext context) =>
      AppViewportDensity.forWidth(MediaQuery.sizeOf(context).width) ==
      AppViewportDensity.phone;

  /// Single-line tabs and filters share the same text scaling as adjacent
  /// controls, removing only the extra space above and below on phones.
  static double filterHeightFor(BuildContext context) =>
      heightFor(context) -
      (compactFilters(context) ? compactHeight - phoneFilterHeight : 0);

  // Material chips reserve 32dp internally even in a shorter parent.
  // Adjust the label baseline too, until enlarged text needs the full height.
  static VisualDensity filterDensity(double height) =>
      VisualDensity(vertical: (height - compactHeight).clamp(-8.0, 0.0) / 2);

  /// Standard controls: phone 32dp, tablet 32dp, desktop 34dp.
  /// Enlarged text grows the shared height instead of clipping labels.
  static double heightFor(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final minimum = width < AppBreakpoints.compact
        ? compactHeight
        : width < AppBreakpoints.desktop
        ? tabletHeight
        : desktopHeight;
    final painter = TextPainter(
      text: const TextSpan(text: 'Ag', style: AppTypography.compactAction),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = (painter.height + padding.vertical).clamp(
      minimum,
      double.infinity,
    );
    painter.dispose();
    return height;
  }
}

abstract final class AppDialogSizing {
  static const double compactWidth = 440;
  static const double recordWidth = 560;
  static const double compactRadius = 14;
  static const double actionStackWidth = 300;
  static const double enlargedActionText = 20;
  static const double accentBar = 4;
  static const double titleGap = 3;
  static const double recordTitleGap = 5;
  static const double plainPadding = 22;
  static const double plainIconBox = 60;
  static const double plainIcon = 30;
  static const contentPadding = EdgeInsets.all(AppSpacing.componentGap);
  static const footerPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.componentGap,
    vertical: AppSpacing.controlGap,
  );
  static const contextPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.controlGap,
  );
}

/// Shared account popover bounds; content can scroll on short screens.
abstract final class AppProfileMenuSizing {
  static const double maxWidth = 320;
}

/// Approved review-guard accents, shared by exit and missing-note flows.
abstract final class AppDecisionColors {
  static const warning = Color(0xFFFFB800);
  static const continueFill = Color(0xFFFFA000);
  static const onContinue = Color(0xFF17130A);
  static const danger = Color(0xFFF87171);
  static const dangerBorder = Color(0xFF71343B);
}

abstract final class AppEmptyStateSizing {
  static const double phoneHeight = 140;
  static const double phonePadding = 8;
  static const double phoneIconBox = 32;
  static const double phoneIcon = 22;
  static const double compactVerticalPadding = 26;
  static const double verticalPadding = 42;
  static const double horizontalPadding = 22;
  static const double compactIconBox = AppSizes.minTouchTarget;
  static const double iconBox = 58;
  static const double icon = 28;
  static const double messageWidth = 380;
}

abstract final class AppListSizing {
  static const double phoneActionIcon = 14;
  static const double phoneSortWidth = 88;
  static const double searchWideBreakpoint = 760;
  static const double searchWideWidth = 270;
  static const double searchWidth = 220;
  static const double fieldColumnWidth = 170;
  static const double avatarRadius = 18;
  static const double actionWidth = 104;
  static const double dateWidth = AppControlSizing.minimumWidth;
  static const double caption = 11;
}

abstract final class AppSizes {
  static const double buttonHeight = AppControlSizing.compactHeight;
  static const double minTouchTarget = 48;
  static const double authMaxWidth = 480;
  static const double contentMaxWidth = 1150;

  static const double iconInline = 16;
  static const double iconMore = 18;
  static const double iconAction = 20;
  static const double iconNav = 24;

  static const double avatar = 52;
  static const double iconButton = 48;
  static const double actionIconCompact = 44;
  static const double iconBox = 46;
  static const double headerIconGlyph = 21;
  static const double listTileIcon = 22;
  static const double dropdownGlyph = 20;
  static const double dropdownCoin = 22;
  static const double moduleCardIcon = 32;
  static const double moduleCardBox = 44;

  static const double headerHeightStandard = 56;
  static const double headerHeightDashboard = headerHeightStandard;
  static const double statusDot = 6;
  static const double compactLegendMarker = 5;

  static const double notificationBadge = 20;
  static const double bottomNavigationHeight = 72;
}

abstract final class AppFontSizes {
  static const double dialogTitle = 15;
  static const double section = 18;
  static const double compactHeading = 14;
  static const double compactBody = 13;
  static const double secondary = 12;
  static const double caption = 10;
  static const double compactLegend = 9;
}

/// Centralized typography presets matching SMART-LM SOR UI v9.10 & v3.5 tokens.
abstract final class AppTypography {
  static const String fontFamily = 'SmartLmSans';

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
  );

  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.30,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const TextStyle dashboardGreeting = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.10,
  );

  static const TextStyle dashboardName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.10,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle secondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.40,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.20,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.20,
  );

  static const TextStyle compactAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSizes.compactBody,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static const TextStyle compactBody = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSizes.compactBody,
    height: 1.45,
  );
  static const TextStyle compactSecondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSizes.secondary,
    height: 1.4,
  );
  static const TextStyle compactHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSizes.compactHeading,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.20,
  );

  /// 20% smaller than the 10 sp base caption for the 3-line right header sync readout.
  static const TextStyle headerSyncCaption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 8,
    fontWeight: FontWeight.w500,
    height: 1.15,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle statusPill = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppPillSizing.compactFontSize,
    fontWeight: FontWeight.w700,
    height: AppPillSizing.lineHeight,
  );

  /// Compact supporting text in calendar cells and timed activity cards.
  static const TextStyle calendarCaption = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppPillSizing.compactFontSize,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle metricValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.20,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle metricLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.33,
  );
}

abstract final class AppBreakpoints {
  static const double smallPhone = 360;
  static const double compact = 600;
  static const double tablet = 700;
  static const double desktop = 900;
  static const double wide = 1150;
}

abstract final class AppResponsiveLayout {
  // Dashboard and Work cards share the same reading width after navigation.
  static double workspacePaddingFor(double width) {
    final column = width.clamp(0.0, 1140.0).toDouble();
    return (width - column) / 2 + pagePaddingFor(column);
  }

  static double pagePaddingFor(double width) {
    if (width < AppBreakpoints.compact) return 14;

    if (width < AppBreakpoints.desktop) {
      return AppSpacing.xl;
    }

    return AppSpacing.pageHorizontalDesktop;
  }
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 360);
  static const Duration tabSwitch = Duration(milliseconds: 300);
  static const Duration navigation = Duration(milliseconds: 300);
  static const Duration routeEnter = Duration(milliseconds: 360);
  static const Duration routeExit = Duration(milliseconds: 280);
  static const Duration dialog = Duration(milliseconds: 240);
  static const Duration staggerStep = Duration(milliseconds: 26);

  /// Slow ambient motion only.
  /// Used for loading shimmer rather than direct user interaction.
  static const Duration shimmer = Duration(milliseconds: 1350);
}

abstract final class AppCurves {
  static const Curve decelerate = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve spatial = Cubic(0.19, 1.0, 0.22, 1.0);
  static const Curve snappy = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve accelerate = Cubic(0.5, 0.0, 0.85, 0.15);
}

abstract final class AppShadows {
  static List<BoxShadow> get primaryGlow => [
    BoxShadow(
      color: const Color(0xFF3157F6).withValues(alpha: 0.16),
      blurRadius: 32,
      offset: const Offset(0, 14),
    ),
  ];

  static List<BoxShadow> get soft => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> surface(
    BuildContext context, {
    bool interactive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: interactive ? 0.48 : 0.34),
          blurRadius: interactive ? 26 : 18,
          spreadRadius: interactive ? 0.2 : -1,
          offset: Offset(0, interactive ? 9 : 6),
        ),
        if (interactive)
          BoxShadow(
            color: const Color(0xFF3157F6).withValues(alpha: 0.055),
            blurRadius: 20,
            spreadRadius: -3,
            offset: const Offset(0, 5),
          ),
      ];
    }

    return [
      BoxShadow(
        color: const Color(0xFF172554)
            .withValues(alpha: interactive ? 0.09 : 0.055),
        blurRadius: interactive ? 24 : 17,
        spreadRadius: -2,
        offset: Offset(0, interactive ? 8 : 5),
      ),
    ];
  }

  static List<BoxShadow> iconControl(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.075),
        blurRadius: 15,
        spreadRadius: -3,
        offset: const Offset(0, 5),
      ),
    ];
  }

  static List<BoxShadow> hero(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      BoxShadow(
        color: const Color(0xFF3157F6).withValues(alpha: isDark ? 0.24 : 0.18),
        blurRadius: 34,
        spreadRadius: -7,
        offset: const Offset(0, 15),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.05),
        blurRadius: 20,
        spreadRadius: -5,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> navigation(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.52 : 0.08),
        blurRadius: 26,
        spreadRadius: -6,
        offset: const Offset(0, -6),
      ),
    ];
  }
}

extension AppResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isSmallPhone => screenWidth < AppBreakpoints.smallPhone;

  bool get isLargePhone =>
      screenWidth >= AppBreakpoints.smallPhone &&
      screenWidth < AppBreakpoints.compact;

  bool get isCompact => screenWidth < AppBreakpoints.compact;

  bool get isTablet =>
      screenWidth >= AppBreakpoints.compact &&
      screenWidth < AppBreakpoints.desktop;

  bool get isDesktop => screenWidth >= AppBreakpoints.desktop;
}

/// Shared canvas and panel decoration geometry.
abstract final class AppDesignContract {
  /// Tier 1 safe zone around text and inline icons for ambient dot-matrix
  /// canvas backdrops (`AppAmbientDotCanvas` / `TraineeGridBackdrop`).
  static const double canvasDotSafeZone = 5.0;

  /// Tier 2 safe zone around text, inline icons, and badges/pills inside box
  /// pixel-matrix overlays (`AppPixelMatrixOverlay`, `AppAttachmentBundle`,
  /// `AppReviewCommentCard`, `AppAlert`, `Floating Toast`, `AppEmptyState`).
  static const double boxMatrixSafeZone = 3.0;

  /// Canonical dot-grid pitch (dp) for `AppAmbientDotCanvas`.
  static const double canvasDotPitch = 16.0;

  /// 50% beyond the doubled grid: three times the original snapped spacing.
  static const int canvasDotSpacingScale = 3;

  /// Animated highlight dot radius (dp) rendered by `TraineeGridBackdrop`.
  /// Added to [canvasDotSafeZone] so highlight edges stay strictly >= 5.0 dp
  /// clear of text, inline icons, and protected status indicators.
  static const double canvasDotHighlightRadius = 1.65;

  /// Connection highlights alternate between small dots and haloed cores.
  /// The entire halo participates in the canvas text/icon safe zone.
  static const double canvasDotHaloRadius = 4.1;
  static const double canvasDotHaloOpacity = 0.28;
  static const double canvasDotCoreOpacity = 0.9;
  static const double canvasDotSmallRadius = 1.2;
  static const double canvasDotSmallOpacity = 0.5;

  /// Unified square side length (dp) for ALL `AppPixelMatrixOverlay` variants
  /// (`banner`, `corner`, `ambient`). Matched to user reference V06
  /// (`nextgen-st-leave-back-guard-light.png`: 10 px square at 2× DPR = 5.0 dp).
  static const double boxMatrixCellSize = 5.0;

  /// Unified center-to-center grid pitch (dp) for ALL `AppPixelMatrixOverlay`
  /// variants (`banner`, `corner`, `ambient`). Matched to user reference V06
  /// (20 px repeat at 2× DPR = 10.0 dp; 5.0 dp nominal gap).
  static const double boxMatrixPitch = 10.0;

  /// Canonical SVG/custom-paint dashed border rhythm (`10 / 6`) for
  /// `AppAttachmentBundle` and `AppEmptyState`.
  static const double attachmentDashLength = 10.0;
  static const double attachmentDashGap = 6.0;

  /// Default auto-dismiss duration for floating feedback toasts (`AppSnackBar`).
  static const Duration toastAutoDismiss = Duration(seconds: 3);

  /// Inflates [rect] by the Tier 1 ambient canvas dot-matrix safe zone (5 dp).
  static Rect inflateCanvasSafeZone(Rect rect) =>
      rect.inflate(canvasDotSafeZone);

  /// Inflates [rect] by the Tier 2 box pixel-matrix safe zone (3 dp).
  static Rect inflateBoxMatrixSafeZone(Rect rect) =>
      rect.inflate(boxMatrixSafeZone);

  /// Returns `true` iff a circular dot at [center] with [dotRadius] stays
  /// strictly clear of every obstacle rect inflated by [safeZone].
  static bool isDotOutsideSafeZones(
    Offset center,
    Iterable<Rect> obstacles, {
    double safeZone = canvasDotSafeZone,
    double dotRadius = 0.0,
  }) {
    final expanded = safeZone + dotRadius;
    for (final obstacle in obstacles) {
      if (obstacle.isEmpty) continue;
      if (obstacle.inflate(expanded).contains(center)) {
        return false;
      }
    }
    return true;
  }

  /// Returns `true` iff a pixel-matrix square [pixelRect] stays strictly clear
  /// of every obstacle rect inflated by [safeZone].
  static bool isPixelSquareOutsideSafeZones(
    Rect pixelRect,
    Iterable<Rect> obstacles, {
    double safeZone = boxMatrixSafeZone,
  }) {
    for (final obstacle in obstacles) {
      if (obstacle.isEmpty) continue;
      if (pixelRect.overlaps(obstacle.inflate(safeZone))) {
        return false;
      }
    }
    return true;
  }
}
