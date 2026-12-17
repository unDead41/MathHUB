import 'package:flutter/material.dart';

import '../../core/design/app_design.dart';

/// Shared header action density; preserves icon size and caller colours.
class AppHeaderActions extends StatelessWidget {
  const AppHeaderActions({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppHeaderControlScope(
      child: Theme(
        data: theme.copyWith(
          iconButtonTheme: IconButtonThemeData(
            style: (theme.iconButtonTheme.style ?? const ButtonStyle()).merge(
              AppButtonStyle.compactFor(context),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: (theme.outlinedButtonTheme.style ?? const ButtonStyle())
                .merge(AppButtonStyle.compactFor(context)),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: (theme.filledButtonTheme.style ?? const ButtonStyle()).merge(
              AppButtonStyle.compactFor(context),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: (theme.textButtonTheme.style ?? const ButtonStyle()).merge(
              AppButtonStyle.compactFor(context),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Shared geometry for every button variant; feature widgets supply colours.
abstract final class AppButtonStyle {
  /// Action rows allocate natural widths first. A constrained toolbar must
  /// never split a word or push its icon down onto a second line.
  static Text label(String value, {TextAlign align = TextAlign.center}) => Text(
    value,
    textAlign: align,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
  );

  /// Solid CTAs share one ink for their label, image glyphs and font icons.
  /// A light module button can sit on a dark page (and vice versa).
  static Color foregroundOn(
    BuildContext context,
    Color fill, {
    Color? preferred,
  }) {
    final surface = Color.alphaBlend(
      fill,
      Theme.of(context).colorScheme.surface,
    );
    final background = surface.computeLuminance() + .05;
    if (preferred != null && !MediaQuery.highContrastOf(context)) {
      final ink = Color.alphaBlend(preferred, surface).computeLuminance() + .05;
      if (ink / background >= 4.5 || background / ink >= 4.5) return preferred;
    }
    return background / .05 > 1.05 / background ? Colors.black : Colors.white;
  }

  // Fix only the height. Keep natural widths for action rows and recompute
  // the shared height when the viewport or accessibility text scale changes.
  static ButtonStyle compactFor(BuildContext context) {
    final height = AppControlSizing.heightFor(context);
    return compact.copyWith(
      minimumSize: WidgetStatePropertyAll(
        Size(AppControlSizing.minimumWidth, height),
      ),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
    );
  }

  /// Secondary save/delete icons keep their full target without a resting frame.
  static bool isSaveOrDelete(IconData? icon) => switch (icon) {
    Icons.save_outlined ||
    Icons.delete_outline ||
    Icons.delete_outline_rounded => true,
    _ => false,
  };

  static ButtonStyle iconOnlyFor(
    BuildContext context, {
    bool frameless = false,
  }) => compactFor(context).copyWith(
    backgroundColor: frameless
        ? const WidgetStatePropertyAll(Colors.transparent)
        : null,
    side: frameless ? const WidgetStatePropertyAll(BorderSide.none) : null,
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    iconSize: WidgetStatePropertyAll(
      AppControlSizing.standaloneIconFor(context),
    ),
  );

  /// Same visible geometry as peer controls; retains the larger touch target.
  static ButtonStyle touchFor(BuildContext context) =>
      compactFor(context).copyWith(tapTargetSize: MaterialTapTargetSize.padded);

  static final header = compact.copyWith(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppControlSizing.minimumWidth, AppControlSizing.headerHeight),
    ),
    padding: const WidgetStatePropertyAll(AppControlSizing.headerPadding),
  );
  static final compact = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppControlSizing.minimumWidth, AppControlSizing.compactHeight),
    ),
    padding: const WidgetStatePropertyAll(AppControlSizing.padding),
    visualDensity: VisualDensity.standard,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    ),
    textStyle: const WidgetStatePropertyAll(AppTypography.compactAction),
    iconSize: const WidgetStatePropertyAll(AppControlSizing.icon),
  );

  static final small = compact.copyWith(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppControlSizing.minimumWidth, AppControlSizing.smallHeight),
    ),
    padding: const WidgetStatePropertyAll(AppControlSizing.smallPadding),
    textStyle: const WidgetStatePropertyAll(AppTypography.buttonSmall),
  );

  static final touch = compact.copyWith(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    ),
    tapTargetSize: MaterialTapTargetSize.padded,
    textStyle: const WidgetStatePropertyAll(AppTypography.button),
  );
}
