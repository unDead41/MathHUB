part of 'main.dart';

bool _highContrast(BuildContext c) =>
    MediaQuery.highContrastOf(c) || c.state.highContrast;

// A visible browser window can lose keyboard focus to another window, the
// address bar or a platform view. Stop only when the page is actually hidden.
bool _pageVisible(AppLifecycleState state) =>
    state == AppLifecycleState.resumed ||
    (kIsWeb && state == AppLifecycleState.inactive);

/// Keep the moving layer independent of page builds and the WebGL models.
class _UniverseShell extends StatelessWidget {
  const _UniverseShell({required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext c) {
    final lesson = location.startsWith('/lesson/')
        ? int.tryParse(location.split('/').last)
        : null;
    final tint = lesson != null && lesson > 0 && lesson <= units.length
        ? _unitAccent(c, lesson - 1)
        : c.p.primary;
    return ColoredBox(
      color: Theme.of(c).scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_highContrast(c))
            IgnorePointer(child: RepaintBoundary(child: _MathSky(tint))),
          child,
        ],
      ),
    );
  }
}

class _MathSky extends StatefulWidget {
  const _MathSky(this.tint);
  final Color tint;
  @override
  State<_MathSky> createState() => _MathSkyState();
}

class _MathSkyState extends State<_MathSky> with WidgetsBindingObserver {
  final phase = ValueNotifier<double>(0);
  Timer? timer;
  bool motion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    motion =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    didChangeAppLifecycleState(
      WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!motion || !_pageVisible(state)) {
      timer?.cancel();
      timer = null;
      return;
    }
    // The grid moves only a few pixels per second.
    timer ??= Timer.periodic(const Duration(milliseconds: 65), (_) {
      phase.value = (phase.value + .0025) % 1;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => CustomPaint(
    painter: _SkyPainter(widget.tint, c.night, phase),
    isComplex: true,
    willChange: motion,
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.tint, this.dark, this.phase) : super(repaint: phase);
  final Color tint;
  final bool dark;
  final ValueNotifier<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = 40.0;
    final t = phase.value * math.pi * 2;
    final pen = Paint()
      ..color = tint.withValues(alpha: dark ? .05 : .042)
      ..strokeWidth = 1;
    for (double x = (phase.value - 1) * pitch; x < size.width; x += pitch) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
    }
    for (double y = -12 + 6 * math.sin(t); y < size.height; y += pitch) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    final count = (size.width / 26).clamp(15, 70).round();
    for (var i = 0; i < count; i++) {
      final angle = t + i * 2.4;
      final pt = Offset(
        (i * .618 + .05) % 1 * size.width + 9 * math.cos(angle),
        (i * .381 + i * i * .117) % 1 * size.height + 13 * math.sin(angle),
      );
      pen.color = tint.withValues(alpha: .19 + .09 * math.cos(angle));
      if (i % 5 == 0) {
        const dx = Offset(3.5, 0), dy = Offset(0, 3.5);
        canvas.drawLine(pt - dx, pt + dx, pen);
        canvas.drawLine(pt - dy, pt + dy, pen);
      } else {
        canvas.drawCircle(pt, 1.3 + .4 * math.sin(angle), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      tint != old.tint || dark != old.dark || phase != old.phase;
}

class _Frost extends StatelessWidget {
  const _Frost({required this.child, this.radius = 0});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext c) => _highContrast(c)
      ? child
      : ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: child,
          ),
        );
}

class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.child, this.bottom = false});
  final Widget child;
  final bool bottom;

  @override
  Widget build(BuildContext c) {
    final line = BorderSide(color: c.p.outline);
    return _Frost(
      child: Material(
        color: _highContrast(c)
            ? c.p.surface
            : c.p.surface.withValues(alpha: .78),
        shape: bottom ? Border(top: line) : Border(bottom: line),
        child: child,
      ),
    );
  }
}

class _ModuleTheme extends StatelessWidget {
  const _ModuleTheme({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext c) {
    final accent = _unitAccent(c, index);
    final scheme = c.p.copyWith(
      primary: accent,
      primaryContainer: Color.lerp(c.p.surface, accent, c.night ? .18 : .10),
    );
    return Theme(
      data: Theme.of(c).copyWith(colorScheme: scheme),
      child: child,
    );
  }
}

class _ModuleHeading extends StatelessWidget {
  const _ModuleHeading({
    required this.index,
    required this.subtitle,
    this.reference,
  });
  final int index;
  final String subtitle;
  final String? reference;

  @override
  Widget build(BuildContext c) {
    final color = _unitAccent(c, index);
    return LayoutBuilder(
      builder: (c, box) {
        final compact = box.maxWidth < 540 * c.scale;
        final picture = box.maxWidth >= 304 * c.scale;
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 24,
            vertical: compact ? 16 : 20,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _highContrast(c)
                  ? c.p.outline
                  : color.withValues(alpha: .2),
            ),
            gradient: LinearGradient(
              colors: [c.p.surface, Color.lerp(c.p.surface, color, .13)!],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        MotionIcon(_unitIcons[index], color: color, size: 18),
                        space8,
                        Flexible(
                          child: Text(
                            c.t(
                              'Modul 13.${index + 1}',
                              'Module 13.${index + 1}',
                            ),
                            style: style(14, weight: 720, color: color),
                          ),
                        ),
                      ],
                    ),
                    gap8,
                    Semantics(
                      header: true,
                      child: Text(
                        c.tr(units[index].title),
                        style: style(
                          compact ? 21 : 29,
                          weight: 745,
                          height: 1.16,
                        ),
                      ),
                    ),
                    gap8,
                    Text(
                      [subtitle, ?reference].join(compact ? '\n' : '   •   '),
                      style: style(
                        compact ? 13 : 15,
                        color: c.p.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (picture) ...[
                space12,
                SizedBox(
                  width: compact ? 86 : 180,
                  height: compact ? 74 : 108,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _UnitArt(index: index, compact: compact),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _UnitArt extends StatelessWidget {
  const _UnitArt({
    required this.index,
    required this.compact,
    this.hover = false,
  });
  final int index;
  final bool compact, hover;

  @override
  Widget build(BuildContext c) => CustomPaint(
    painter: _Diagram(index, compact, c.en, c.night),
    child: hasModels
        ? TweenAnimationBuilder<double>(
            tween: Tween(end: hover ? 1.0 : 0.0),
            duration: AppMotion.duration(c, const Duration(milliseconds: 260)),
            curve: Curves.easeOutCubic,
            builder: (_, t, _) =>
                modelView('["diagram",$index,${c.en},$t,$compact,${c.night}]'),
          )
        : null,
  );
}

/// Don't replace useful cached progress during a background sync.
class _ProgressContent extends StatelessWidget {
  const _ProgressContent();

  @override
  Widget build(BuildContext c) {
    final store = c.state;
    final a = store.activity;
    if (!store.syncing ||
        store.profile != null ||
        a.results.isNotEmpty ||
        a.practice.isNotEmpty ||
        a.draft.isNotEmpty ||
        a.games > 0) {
      return const ProgressPage();
    }
    return PageBody(
      children: [
        Heading(c.t('Kemajuan saya', 'My progress')),
        Semantics(
          label: c.t('Memuatkan kemajuan', 'Loading progress'),
          liveRegion: true,
          child: const _ProgressSkeleton(),
        ),
      ],
    );
  }
}

class _ProgressSkeleton extends StatefulWidget {
  const _ProgressSkeleton();

  @override
  State<_ProgressSkeleton> createState() => _ProgressSkeletonState();
}

class _ProgressSkeletonState extends State<_ProgressSkeleton>
    with SingleTickerProviderStateMixin {
  late final animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || _highContrast(context)) {
      animation.stop();
    } else if (!animation.isAnimating) {
      animation.repeat();
    }
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final base = c.p.outline;
    Widget line(double factor, double height) => FractionallySizedBox(
      widthFactor: factor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
    return Paper(
      child: AnimatedBuilder(
        animation: animation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(.54, 24),
            gap24,
            for (int i = 0; i < 4; i++) ...[
              line(.88 - .12 * (i % 3), 16),
              gap12,
              line(1, 7),
              if (i != 3) gap24,
            ],
          ],
        ),
        builder: (_, child) {
          if (!animation.isAnimating) return child!;
          final x = animation.value * 3 - 1.5;
          return ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment(x - .6, -.1),
              end: Alignment(x + .6, .1),
              colors: [base, c.p.surfaceContainerLow, base],
            ).createShader(rect),
            child: child,
          );
        },
      ),
    );
  }
}
