import 'package:flutter/widgets.dart';

import '../../core/design/app_responsive.dart';

export '../../core/design/app_responsive.dart'
    show AppResponsiveTextScaler, AppResponsiveTypography;

/// Compact app typography with a modest additional reduction on small screens.
class AppResponsiveText extends StatelessWidget {
  const AppResponsiveText({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final inherited = media.textScaler;
    // Nested workspaces must not scale text twice.
    if (inherited is AppResponsiveTextScaler) return child;
    return MediaQuery(
      data: media.copyWith(
        textScaler: AppResponsiveTextScaler(
          systemScaler: inherited,
          preferredScale: 1,
          viewportWidth: media.size.width,
        ),
      ),
      child: child,
    );
  }
}
