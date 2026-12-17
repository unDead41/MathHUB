part of 'main.dart';

const navy = Color(0xff112348), blue = Color(0xff2456e6);
const gap8 = SizedBox(height: 8),
    gap12 = SizedBox(height: 12),
    gap16 = SizedBox(height: 16),
    gap24 = SizedBox(height: 24);
const space8 = SizedBox(width: 8), space12 = SizedBox(width: 12);

TextStyle style(
  double size, {
  int weight = 500,
  Color? color,
  double? spacing,
  double height = 1.35,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  color: color,
  fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
  fontVariations: [FontVariation('wght', weight.toDouble())],
  letterSpacing:
      spacing ??
      (size >= 24
          ? -size * .042
          : size >= 16
          ? -size * .019
          : -.09),
  height: height,
);

extension Labels on BuildContext {
  LearningStore get state => StoreScope.of(this);
  ColorScheme get p => Theme.of(this).colorScheme;
  bool get en => Localizations.localeOf(this).languageCode == 'en';
  bool get night => Theme.of(this).brightness == Brightness.dark;
  String t(String ms, String enText) => en ? enText : ms;
  String tr(Copy copy) => copy.inLanguage(en);
  double get scale => MediaQuery.textScalerOf(this).scale(16) / 16;
  void lesson(int i) {
    state.visit(i);
    go('/lesson/${i + 1}');
  }
}

ThemeData workspaceTheme(
  bool dark, {
  bool contrast = false,
  HubPalette palette = HubPalette.ocean,
}) {
  final ink = dark ? const Color(0xffedf3ff) : navy;
  final surface = dark ? const Color(0xff151f37) : Colors.white;
  final primary = palette.accent(dark);
  final line = contrast
      ? ink
      : (dark ? const Color(0xff354359) : const Color(0xffdfe6f3));
  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.accent(false),
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: primary,
        onPrimary: dark ? navy : Colors.white,
        surface: surface,
        onSurface: ink,
        outline: line,
        outlineVariant: line,
        onSurfaceVariant: contrast
            ? ink
            : (dark ? const Color(0xffbfcbdf) : const Color(0xff566681)),
        primaryContainer: Color.lerp(surface, primary, dark ? .19 : .10),
        surfaceContainerLow: dark
            ? const Color(0xff0f192c)
            : const Color(0xfff5f8fc),
      );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: scheme,
    textTheme: TextTheme(
      headlineSmall: style(24, weight: 740, color: ink),
      titleLarge: style(21, weight: 700, color: ink),
      titleMedium: style(16, weight: 620, color: ink),
      bodyLarge: style(16, weight: 450, height: 1.5, color: ink),
      bodyMedium: style(14, weight: 450, height: 1.5, color: ink),
      labelLarge: style(14, weight: 630, color: ink),
      labelMedium: style(12, weight: 590, color: ink),
    ),
    iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 21),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: scheme.onSurfaceVariant,
        hoverColor: primary.withValues(alpha: .10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    scaffoldBackgroundColor: Color.lerp(
      dark ? const Color(0xff0a1123) : Colors.white,
      primary,
      dark ? .018 : .045,
    ),
    dividerColor: line,
    hoverColor: primary.withValues(alpha: .046),
    focusColor: primary.withValues(alpha: .13),
    dividerTheme: DividerThemeData(color: line, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x44122a59),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: line),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected) ? primary : line,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
      selectedColor: scheme.primaryContainer,
      backgroundColor: surface,
      checkmarkColor: primary,
      labelStyle: style(14, weight: 580, color: ink),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 500),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: primary, width: 1.7),
      ),
      labelStyle: style(15, color: scheme.onSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundBuilder: iconButtonLayer,
        visualDensity: VisualDensity.standard,
        elevation: 2,
        shadowColor: primary.withValues(alpha: .22),
        backgroundBuilder: _filledMotion,
        textStyle: style(15, weight: 640),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundBuilder: iconButtonLayer,
        visualDensity: VisualDensity.standard,
        backgroundBuilder: _buttonMotion,
        foregroundColor: ink,
        backgroundColor: surface,
        textStyle: style(15, weight: 610),
        minimumSize: const Size(48, 48),
        side: BorderSide(color: line),
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundBuilder: iconButtonLayer,
        backgroundBuilder: AppMotion.controlMotion,
        textStyle: style(14, weight: 620),
        minimumSize: const Size(44, 46),
      ),
    ),
  );
}

// Draw the same navigation glyphs at both breakpoints and in shortcuts.
class _HubIcon extends StatelessWidget {
  const _HubIcon(this.index, this.color, {this.size = 22, this.active = false});
  final int index;
  final Color color;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: index == 2
        ? EmberlynIcon(size: size, active: active)
        : IconMotion.draw(
            move: switch (index) {
              0 => IconMove.book,
              1 => IconMove.flask,
              4 => IconMove.chart,
              _ => IconMove.lift,
            },
            identity: index,
            active: active,
            draw: (phase) => CustomPaint(
              size: Size.square(size),
              painter: _HubGlyph(index, color, active, phase),
            ),
          ),
  );
}

class _HubGlyph extends CustomPainter {
  const _HubGlyph(this.index, this.color, this.active, this.phase);
  final double phase;
  final int index;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = active ? 2.1 : 1.85;
    final wash = Paint()..color = color.withValues(alpha: active ? .20 : .08);
    void shape(Path p) {
      canvas.drawPath(p, wash);
      canvas.drawPath(p, stroke);
    }

    void line(double x, double y, double u, double v) =>
        canvas.drawLine(Offset(x, y), Offset(u, v), stroke);
    void dot(double x, double y) =>
        canvas.drawCircle(Offset(x, y), 1.2, Paint()..color = color);
    // Settle back to the original path, with no movement while idle.
    final lift = phase == 1 ? 0.0 : math.sin(math.pi * phase);
    switch (index) {
      case 0:
        shape(
          Path()
            ..moveTo(2, 5)
            ..quadraticBezierTo(7, 3 - lift * 2, 12, 6)
            ..quadraticBezierTo(17, 3 - lift * 2, 22, 5)
            ..lineTo(22, 19)
            ..quadraticBezierTo(17, 17, 12, 20)
            ..quadraticBezierTo(7, 17, 2, 19)
            ..close(),
        );
        line(12, 6, 12, 20);
        line(5.5, 9, 8.4, 9.5);
        line(5.5, 12.5, 8.4, 13);
        if (lift > 0) {
          // A single leaf passes over the spine, right to left.
          final edge = 12 + 9 * math.cos(math.pi * phase);
          final page = Path()
            ..moveTo(12, 6)
            ..quadraticBezierTo((edge + 12) / 2, 3 - 4 * lift, edge, 5 - 4 * lift)
            ..lineTo(edge, 18 - 3 * lift)
            ..quadraticBezierTo((edge + 12) / 2, 16 - 2 * lift, 12, 20);
          canvas.drawPath(page, Paint()..color = color.withValues(alpha: .25 * lift));
          canvas.drawPath(page, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = color.withValues(alpha: lift));
        }
      case 1:
        shape(
          Path()
            ..moveTo(9, 3)
            ..lineTo(9, 9)
            ..lineTo(3.5, 18)
            ..quadraticBezierTo(2, 21, 5.5, 21)
            ..lineTo(18.5, 21)
            ..quadraticBezierTo(22, 21, 20.5, 18)
            ..lineTo(15, 9)
            ..lineTo(15, 3)
            ..close(),
        );
        line(7.5, 3, 16.5, 3);
        canvas.drawPath(
          Path()
            ..moveTo(6.5, 13.5)
            ..cubicTo(11, 11 - 3 * lift, 13, 16 + 2 * lift, 17.5, 13.5),
          stroke,
        );
        dot(11, 17 - 4 * lift);
        if (lift > 0) {
          canvas.drawCircle(
            Offset(13, 14 - 9 * phase),
            1.5 * lift,
            Paint()..color = color,
          );
        }
      case 3:
        shape(
          Path()..addRRect(
            RRect.fromLTRBR(4, 3, 20, 21, const Radius.circular(3.5)),
          ),
        );
        canvas.drawPath(
          Path()
            ..moveTo(9, 9)
            ..cubicTo(9, 5, 16, 5, 15, 9.5)
            ..cubicTo(14.7, 11, 12, 11, 12, 13.2),
          stroke,
        );
        canvas.drawCircle(
          Offset(12, 17 + 1.45 * math.sin(phase * 3 * math.pi) * lift),
          1.2 + .8 * lift,
          Paint()..color = color,
        );
      case 4:
        for (final (i, h) in [9.0, 17.0, 13.0].indexed) {
          final x = 2.5 + i * 7;
          final beat = ((phase - i * .115) / .74).clamp(0.0, 1.0);
          final rise = beat == 1 ? 0.0
              : math.sin(math.pi * beat) * -math.cos(2 * math.pi * beat);
          shape(
            Path()..addRRect(
              RRect.fromLTRBR(
                x,
                20.5 - h - (i == 1 ? 3 : 6.5) * rise,
                x + 5,
                20.5,
                const Radius.circular(1.8),
              ),
            ),
          );
        }
    }
  }

  @override
  bool shouldRepaint(_HubGlyph old) =>
      old.phase != phase ||
      old.index != index || old.color != color || old.active != active;
}

const Copy _languageCodes = ('BM', 'BI');

class _LanguageLabel extends StatelessWidget {
  const _LanguageLabel({required this.english});
  final bool english;

  @override
  Widget build(BuildContext c) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 28 * math.max(1.0, c.scale),
        child: Text(
          _languageCodes.inLanguage(english),
          style: style(14, weight: 750, color: c.p.primary),
        ),
      ),
      space8,
      Flexible(
        child: Text(
          english
              ? c.t('Bahasa Inggeris', 'English')
              : c.t('Bahasa Melayu', 'Malay'),
        ),
      ),
    ],
  );
}

class Workspace extends StatelessWidget {
  const Workspace({required this.child, required this.location, super.key});
  final Widget child;
  final String location;
  @override
  Widget build(BuildContext c) {
    final width = MediaQuery.sizeOf(c).width;
    // The top bar stops growing at 1180 px even on a wider display.
    final compact = c.scale > 1.4 || width < 1140 * math.max(1, c.scale);
    final tiny = width < 450 * math.max(1, c.scale);
    final settings = location == '/settings';
    final inset = width >= 1100
        ? 48.0
        : width >= 650
        ? 32.0
        : 16.0;
    final labels = [
      c.t('Belajar', 'Learn'),
      c.t('Simulasi', 'Simulation'),
      c.t('Lawan AI', 'AI Duel'),
      c.t('Kuiz', 'Quiz'),
      c.t('Kemajuan', 'Progress'),
    ];
    const paths = ['/', '/lab', '/duel', '/quiz', '/progress'];
    final index = location.startsWith('/lesson')
        ? 0
        : location == '/bank'
        ? 3
        : paths.indexOf(location);
    final s = c.state;
    Widget constrain(Widget child) => Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: child,
        ),
      ),
    );
    Widget nav(int i) {
      final active = index == i;
      final color = active ? c.p.primary : c.p.onSurfaceVariant;
      final text = Text(
        labels[i],
        style: style(
          compact ? 11.5 : 15,
          // Keep each tab's width stable as selection changes.
          weight: 610,
          color: color,
        ),
        textAlign: TextAlign.center,
      );
      final icon = _HubIcon(
        i,
        color,
        size: compact ? 22 : 20,
        active: active,
      );
      return Semantics(
        selected: active,
        button: true,
        child: InkWell(
          onTap: () => c.go(paths[i]),
          highlightColor: c.p.primary.withValues(alpha: .08),
          splashColor: c.p.primary.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: AppMotion.duration(c, const Duration(milliseconds: 200)),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : 11,
              vertical: compact ? 8 : 11,
            ),
            decoration: BoxDecoration(
              color: active && !compact
                  ? c.p.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: compact
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: AppMotion.duration(
                          c,
                          const Duration(milliseconds: 390),
                        ),
                        curve: const Cubic(.22, 1.48, .42, 1),
                        width: active ? 52 : 32,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: active
                              ? c.p.primaryContainer
                              : Colors.transparent,
                        ),
                        child: icon,
                      ),
                      const SizedBox(height: 3),
                      text,
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [icon, space8, text],
                  ),
          ),
        ).withIconMotion(selected: !compact && active),
      );
    }

    bool showWordmark(bool docked) => width >= (docked ? 380 : 330);
    Widget layout(bool docked) => Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(compact ? 64 : 76),
        child: _GlassBar(
          child: SafeArea(
            bottom: false,
            child: constrain(
              Row(
                children: [
                  if (docked) const SizedBox(width: 52),
                  Flexible(
                    flex: compact ? 1 : 0,
                    fit: FlexFit.tight,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => c.go('/'),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconMotion(
                                move: IconMove.book,
                                child: Image.asset(
                                  'assets/art/logo.png',
                                  semanticLabel: showWordmark(docked)
                                      ? null
                                      : 'MathHUB',
                                  width: tiny ? 29 : 37,
                                  height: 38,
                                ),
                              ),
                              if (showWordmark(docked)) ...[
                                SizedBox(width: tiny ? 5 : 9),
                                Text.rich(
                                  TextSpan(
                                    text: 'Math',
                                    children: [
                                      TextSpan(
                                        text: 'HUB',
                                        style: TextStyle(color: c.p.primary),
                                      ),
                                    ],
                                  ),
                                  style: style(
                                    tiny ? 21 : 25,
                                    weight: 780,
                                    spacing: -1.15,
                                  ),
                                  textScaler: TextScaler.noScaling,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ).withIconMotion(),
                    ),
                  ),
                  if (docked) space8,
                  if (!compact) ...[
                    const Spacer(),
                    for (int i = 0; i < 5; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: nav(i),
                      ),
                    const Spacer(),
                  ],
                  _ChatShortcut(location),
                  if (width >= 310)
                    PopupMenuButton<bool>(
                      tooltip: c.t('Bahasa', 'Language'),
                      initialValue: c.en,
                      onSelected: s.toggleEnglish,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: false,
                          child: _LanguageLabel(english: false),
                        ),
                        PopupMenuItem(
                          value: true,
                          child: _LanguageLabel(english: true),
                        ),
                      ],
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 48,
                          minWidth: 48,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!tiny) ...[
                              const MotionIcon(Icons.language_rounded, size: 19),
                              space8,
                            ],
                            Text(
                              c.tr(_languageCodes),
                              style: style(14, weight: 620),
                              textScaler: TextScaler.noScaling,
                            ),
                            const MotionIcon(Icons.expand_more_rounded, size: 18),
                          ],
                        ),
                      ),
                    ).withIconMotion(),
                  if (!tiny) const SizedBox(width: 8),
                  if (width >= 360)
                    IconButton(
                      tooltip: c.night
                          ? c.t('Mod cerah', 'Light mode')
                          : c.t('Mod gelap', 'Dark mode'),
                      onPressed: s.toggleDark,
                      icon: AnimatedSwitcher(
                        duration: AppMotion.duration(
                          c,
                          const Duration(milliseconds: 260),
                        ),
                        transitionBuilder: (child, animation) =>
                            RotationTransition(
                              turns: Tween<double>(
                                begin: -.16,
                                end: 0,
                              ).animate(animation),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: MotionIcon(
                          c.night
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          key: ValueKey(c.night),
                          size: 21,
                        ),
                      ),
                    ).withIconMotion(),
                  IconButton(
                    tooltip: c.t('Tetapan', 'Settings'),
                    isSelected: settings,
                    onPressed: () => c.go('/settings'),
                    style: IconButton.styleFrom(
                      backgroundColor: settings ? c.p.primaryContainer : null,
                      foregroundColor: settings ? c.p.primary : null,
                      hoverColor: c.p.primary.withValues(alpha: .10),
                      focusColor: c.p.primary.withValues(alpha: .16),
                    ),
                    icon: const MotionIcon(Icons.settings_outlined, size: 22),
                    selectedIcon: const MotionIcon(Icons.settings_rounded, size: 22),
                  ).withIconMotion(),
                  if (!tiny)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 13),
                      child: SizedBox(
                        height: 24,
                        child: VerticalDivider(width: 1),
                      ),
                    ),
                  IconButton(
                    onPressed: () => c.go('/account'),
                    tooltip: c.t('Akaun', 'Account'),
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: c.p.primaryContainer,
                      child: MotionIcon(
                        s.owner == null
                            ? Icons.person_outline_rounded
                            : Icons.person_rounded,
                        color: c.p.primary,
                        size: 22,
                      ),
                    ),
                  ).withIconMotion(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: compact
          ? _GlassBar(
              bottom: true,
              child: SafeArea(
                top: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < 5; i++) Expanded(child: nav(i)),
                  ],
                ),
              ),
            )
          : null,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (s.localError)
              Container(
                color: c.p.errorContainer,
                padding: const EdgeInsets.all(10),
                child: Text(
                  c.t(
                    'Simpanan pelayar tidak tersedia. Kemajuan mungkin hilang apabila halaman dimuat semula.',
                    'Browser storage is unavailable. Progress may be lost on reload.',
                  ),
                ),
              ),
            Expanded(
              child: KeyedSubtree(key: ValueKey(s.owner), child: child),
            ),
          ],
        ),
      ),
    );
    final shell = _UniverseShell(
      location: location,
      child: _EmberlynLayer(
        location: location,
        dockLeft: compact ? math.max(inset, (width - 1180) / 2) - 6 : null,
        layout: layout,
      ),
    );
    if (!kIsWeb) return shell;
    return Stack(
      fit: StackFit.expand,
      children: [
        _PrepareNavigation(home: location == '/'),
        shell,
      ],
    );
  }
}

/// A first WebGL draw compiles programs for gradients, clipped shadows and
/// paths. Paint a small sample behind the opaque workspace during splash fade.
/// Offstage would only lay out controls and leave shader work on the first tap.
/// Do not mount routes, platform views or stateful account/simulation screens.
class _PrepareNavigation extends StatefulWidget {
  const _PrepareNavigation({required this.home});
  final bool home;
  @override
  State<_PrepareNavigation> createState() => _PrepareNavigationState();
}

class _PrepareNavigationState extends State<_PrepareNavigation> {
  int _step = 0;

  @override
  void initState() {
    super.initState();
    if (widget.home) _advance();
  }

  @override
  void didUpdateWidget(_PrepareNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.home) _step = 3;
  }

  void _advance() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.home || _step >= 3) return;
      setState(() => _step++);
      if (_step < 3) _advance();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.home || _step == 0 || _step >= 3) {
      return const SizedBox.shrink();
    }
    final sample = _step == 1
        ? const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ChapterSurface(child: SizedBox(width: 300, height: 124)),
              ChoiceChip(label: Text('1'), selected: true),
              FilledButton(onPressed: null, child: Text('+1')),
              SwitchListTile(value: false, onChanged: null),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomPaint(
                size: Size(160, 120),
                painter: _StudyIllustration(),
              ),
              const DefaultTabController(
                length: 1,
                child: TabBar(tabs: [Tab(text: '1')]),
              ),
              TextFormField(enabled: false, readOnly: true),
            ],
          );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ExcludeFocus(
          child: TickerMode(
            enabled: false,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 300,
              maxWidth: 300,
              minHeight: 0,
              maxHeight: double.infinity,
              child: Opacity(
                opacity: .62,
                child: Material(type: MaterialType.transparency, child: sample),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.width = 868,
    this.bottomPadding = 48,
    this.scrollKey,
  });
  final List<Widget> children;
  final double width;
  final double bottomPadding;
  final Object? scrollKey;
  @override
  Widget build(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return _PageArrival(
      key: ValueKey(scrollKey),
      child: _ReadingScroll(
        padding: EdgeInsets.fromLTRB(
          w >= 1100
              ? 48
              : w >= 650
              ? 32
              : 16,
          w < 650 ? 20 : 34,
          w >= 1100
              ? 48
              : w >= 650
              ? 32
              : 16,
          bottomPadding,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// One entrance for the entire page. Keep the initial frame paintable so web
/// platform views mount together, even when the device is slow to build them.
class _PageArrival extends StatefulWidget {
  const _PageArrival({required this.child, super.key});
  final Widget child;
  @override
  State<_PageArrival> createState() => _PageArrivalState();
}

class _PageArrivalState extends State<_PageArrival>
    with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    // MediaQuery below already applies the user's choice. Otherwise Flutter
    // also shortens this to 5% when full motion overrides a system reduction.
    animationBehavior: AnimationBehavior.preserve,
    duration: const Duration(milliseconds: 210),
  );

  @override
  void initState() {
    super.initState();
    // Exclude the destination's first layout from the animation clock.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_enter.isCompleted) _enter.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && !_enter.isCompleted) {
      _enter.value = 1;
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _enter,
    child: RepaintBoundary(child: widget.child),
    builder: (_, page) {
      final t = Curves.easeOutQuad.transform(_enter.value);
      return Transform.translate(
        offset: Offset(0, 7 * (1 - t)),
        child: Opacity(opacity: .62 + .38 * t, child: page),
      );
    },
  );
}

/// Track only the vertical page, never the horizontal formula or tab strips.
class _ReadingScroll extends StatefulWidget {
  const _ReadingScroll({required this.child, required this.padding});
  final Widget child;
  final EdgeInsets padding;
  @override
  State<_ReadingScroll> createState() => _ReadingScrollState();
}

class _ReadingScrollState extends State<_ReadingScroll> {
  final progress = ValueNotifier<double>(0);
  void update(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return;
    final length = metrics.maxScrollExtent;
    progress.value = length > 0 ? (metrics.pixels / length).clamp(0, 1) : 0;
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Stack(
    fit: StackFit.expand,
    children: [
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          if (n.depth == 0) update(n.metrics);
          return false;
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.depth == 0) update(n.metrics);
            return false;
          },
          child: SingleChildScrollView(
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
      Positioned(
        top: 0,
        right: 0,
        left: 0,
        child: IgnorePointer(
          child: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, _) => AnimatedOpacity(
              opacity: value == 0 ? 0 : 1,
              duration: AppMotion.duration(
                c,
                const Duration(milliseconds: 160),
              ),
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: .16),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: AnimatedFractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  duration: AppMotion.duration(
                    c,
                    const Duration(milliseconds: 108),
                  ),
                  curve: Curves.easeOutCubic,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [c.p.primary, const Color(0xff18b899)],
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Paint a keyboard focus ring without changing layout or adding tab stops.
class _SurfaceMotion extends StatefulWidget {
  const _SurfaceMotion({
    required this.child,
    this.radius = 16,
    this.enabled = true,
  });
  final Widget child;
  final bool enabled;
  final double radius;
  @override
  State<_SurfaceMotion> createState() => _SurfaceMotionState();
}

class _SurfaceMotionState extends State<_SurfaceMotion> {
  bool focused = false;
  @override
  Widget build(BuildContext c) {
    final ring = widget.enabled && focused;
    final radius = BorderRadius.circular(widget.radius);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) {
        final show =
            value &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional;
        if (mounted && show != focused) setState(() => focused = show);
      },
      child: AnimatedContainer(
        duration: AppMotion.duration(c, const Duration(milliseconds: 175)),
        curve: Curves.easeOutCubic,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: ring ? c.p.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: AppSpotlightSurface(
          color: c.p.primary,
          maxAlpha: .13,
          borderRadius: widget.radius,
          enabled: widget.enabled,
          child: widget.child,
        ),
      ),
    );
  }
}

List<BoxShadow> _depth(BuildContext c, {bool lifted = false}) => [
  BoxShadow(
    color: (c.night ? Colors.black : const Color(0xff1a3d85)).withValues(
      alpha: c.night
          ? .18
          : lifted
          ? .12
          : .055,
    ),
    offset: Offset(0, lifted ? 10 : 5),
    blurRadius: lifted ? 26 : 17,
    spreadRadius: -3,
  ),
];

const _unitIcons = [
  Icons.show_chart_rounded,
  Icons.account_tree_outlined,
  Icons.donut_large_rounded,
  Icons.bar_chart_rounded,
];

Color _unitAccent(BuildContext c, int index) {
  const colors = [
    Color(0xff2356d6),
    Color(0xff007568),
    Color(0xff7137c3),
    Color(0xffa34d05),
  ];
  return c.night
      ? Color.lerp(colors[index], Colors.white, .56)!
      : colors[index];
}

class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge(this.icon, {this.color});
  final IconData icon;
  final Color? color;
  @override
  Widget build(BuildContext c) {
    final ink = color ?? c.p.primary;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: MotionIcon(icon, color: ink, size: 22),
    );
  }
}

class Paper extends StatelessWidget {
  const Paper({super.key, required this.child, this.padding, this.color});
  final Widget child;
  final double? padding;
  final Color? color;
  @override
  Widget build(BuildContext c) => Container(
    padding: EdgeInsets.all(
      padding ?? (MediaQuery.sizeOf(c).width < 600 ? 18 : 28),
    ),
    decoration: BoxDecoration(
      color: color ?? c.p.surface,
      boxShadow: _depth(c),
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: c.p.outline),
    ),
    child: child,
  );
}

class Heading extends StatelessWidget {
  const Heading(this.title, {this.subtitle, this.icon, this.accent, super.key});
  final IconData? icon;
  final Color? accent;
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          if (icon != null && MediaQuery.sizeOf(c).width >= 520 * c.scale) ...[
            _SymbolBadge(icon!, color: accent),
            space12,
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: style(
                  MediaQuery.sizeOf(c).width < 600 ? 25 : 32,
                  weight: 750,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
      if (subtitle != null) ...[
        gap8,
        Text(
          subtitle!,
          style: style(16, color: c.p.onSurfaceVariant, height: 1.5),
        ),
      ],
      gap24,
    ],
  );
}

class Note extends StatelessWidget {
  const Note(this.message, {super.key, this.good, this.icon});
  final String message;
  final bool? good;
  final IconData? icon;
  @override
  Widget build(BuildContext c) {
    final color = good == null
        ? c.p.primary
        : good!
        ? (c.night ? const Color(0xff71e0af) : const Color(0xff087451))
        : c.p.error;
    return Semantics(
      liveRegion: true,
      child: _Reveal(
        key: ValueKey(message),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .075),
            border: Border.all(color: color.withValues(alpha: .18)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MotionIcon(
                icon ??
                    (good == true
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded),
                size: 21,
                color: color,
              ),
              space12,
              Expanded(
                child: MathCopy(
                  message,
                  style: style(15, weight: 520, height: 1.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget nextButton(
  String label,
  VoidCallback? onTap, {
  IconData icon = Icons.arrow_forward_rounded,
}) => FilledButton.icon(
  iconAlignment: IconAlignment.end,
  onPressed: onTap,
  label: Text(label),
  icon: MotionIcon(icon, size: 19),
);
Widget meter(BuildContext c, double value, {Color? color}) =>
    TweenAnimationBuilder<double>(
      duration: AppMotion.duration(c, const Duration(milliseconds: 430)),
      tween: Tween(begin: 0, end: value),
      curve: Curves.easeOutCubic,
      builder: (_, progress, _) => LinearProgressIndicator(
        value: progress,
        minHeight: 7,
        borderRadius: BorderRadius.circular(4),
        backgroundColor: c.night ? c.p.outline : const Color(0xffe1e7f1),
        color: color ?? c.p.primary,
        stopIndicatorColor: Colors.transparent,
        trackGap: 0,
      ),
    );

Widget _filledMotion(BuildContext c, Set<WidgetState> states, Widget? child) {
  final face = _buttonMotion(c, states, child);
  if (states.contains(WidgetState.disabled)) return face;
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x18ffffff), Color(0x00ffffff), Color(0x14001b8e)],
      ),
      border: Border.all(color: const Color(0x24ffffff)),
    ),
    child: face,
  );
}

Widget _buttonMotion(BuildContext c, Set<WidgetState> states, Widget? child) {
  final focused =
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused);
  final face = AnimatedContainer(
    duration: AppMotion.duration(c, const Duration(milliseconds: 150)),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      border: Border.all(
        width: 2.5,
        color: states.contains(WidgetState.focused)
            ? (c.night ? Colors.white : const Color(0xff0b316b))
            : Colors.transparent,
      ),
    ),
    child: AppMotion.controlMotion(c, states, child),
  );
  if (MediaQuery.disableAnimationsOf(c)) return face;
  return TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 440),
    tween: Tween(end: focused ? 1.0 : 0.0),
    curve: Curves.easeInOutCubic,
    child: face,
    builder: (_, t, content) =>
        CustomPaint(painter: _LightPass(focused ? t : 0), child: content),
  );
}

class _LightPass extends CustomPainter {
  const _LightPass(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1 || size.isEmpty) return;
    final band = Rect.fromLTWH(
      (size.width + size.height * 2) * progress - size.height * 2,
      0,
      size.height * 2,
      size.height,
    );
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-.75, -1),
        end: Alignment(.75, 1),
        colors: [Color(0x00ffffff), Color(0x55ffffff), Color(0x00ffffff)],
      ).createShader(band);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_LightPass oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Short, finite entrances. Changing the key replays only the changed value.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.child, this.distance = 13, super.key});
  final Widget child;
  final double distance;
  @override
  Widget build(BuildContext c) {
    if (MediaQuery.disableAnimationsOf(c)) return child;
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 285),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, value, body) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * distance),
          transformHitTests: false,
          child: body,
        ),
      ),
    );
  }
}
