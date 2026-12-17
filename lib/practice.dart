part of 'main.dart';

const _levels = [
  ('Asas', 'Basic'),
  ('Sederhana', 'Intermediate'),
  ('Lanjutan', 'Advanced'),
];
const _skills = [
  ('Bilang kesudahan', 'Count outcomes'),
  ('Gunakan pelengkap', 'Use complements'),
  ('Gabungkan syarat', 'Combine conditions'),
];
const _practiceSkills = [
  ('Konsep asas', 'Core concepts'),
  ('Aplikasi konsep', 'Apply concepts'),
  ('Penaakulan', 'Reasoning'),
];

class _Levels extends StatelessWidget {
  const _Levels({
    required this.selected,
    required this.onSelect,
    this.duel = false,
  });
  final int selected;
  final ValueChanged<int> onSelect;
  final bool duel;

  static double _barScale(double phase, int index) {
    final t = ((phase - index * .12) / .76).clamp(0.0, 1.0);
    if (t == 0 || t == 1) return 1;
    return 1 - .43 * math.sin(2 * math.pi * t);
  }

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final compact = b.maxWidth < 725 * c.scale;
      Widget card(int i) {
        final active = selected == i;
        final tint = [
          const Color(0xff0b8a73),
          blue,
          const Color(0xff794dd3),
        ][i];
        final shade = c.night ? Color.lerp(tint, Colors.white, .48)! : tint;
        return AppInteractiveMotion(
          entrance: null,
          selected: active,
          accent: shade,
          radius: 16,
          hoverOffset: const Offset(0, -.033),
          child: _SurfaceMotion(
            child: Semantics(
              selected: active,
              button: true,
              child: Material(
                color: active
                    ? Color.alphaBlend(
                        shade.withValues(alpha: .08),
                        c.p.surface,
                      )
                    : c.p.surface,
                animationDuration: AppMotion.duration(
                  c,
                  const Duration(milliseconds: 180),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: active ? shade : c.p.outline,
                    width: active ? 1.6 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key('level-$i'),
                  onTap: () => onSelect(i),
                  highlightColor: shade.withValues(alpha: .07),
                  splashColor: shade.withValues(alpha: .12),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 18,
                      vertical: compact ? 12 : 17,
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: AppMotion.duration(
                            c,
                            const Duration(milliseconds: 200),
                          ),
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active
                                ? shade
                                : shade.withValues(alpha: .11),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IconMotion.draw(
                            move: IconMove.chart,
                            identity: i,
                            active: active,
                            draw: (phase) => Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              spacing: 2.5,
                              children: [
                                for (int k = 0; k < 3; k++)
                                  Transform.scale(
                                    alignment: Alignment.bottomCenter,
                                    scaleY: _barScale(phase, k),
                                    child: Container(
                                      width: 4,
                                      height: 8 + k * 5,
                                      decoration: BoxDecoration(
                                        color: (active ? c.p.surface : shade)
                                            .withValues(alpha: k <= i ? 1 : .28),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        space12,
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.tr(_levels[i]),
                                style: style(16, weight: 670),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                c.tr((duel ? _skills : _practiceSkills)[i]),
                                style: style(
                                  13,
                                  weight: 480,
                                  color: c.p.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        space8,
                        AnimatedSwitcher(
                          duration: AppMotion.duration(
                            c,
                            const Duration(milliseconds: 170),
                          ),
                          transitionBuilder: (w, a) =>
                              ScaleTransition(scale: a, child: w),
                          child: MotionIcon(
                            active
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            key: ValueKey(active),
                            size: 22,
                            color: active ? shade : c.p.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).withIconMotion(),
              ),
            ),
          ),
        );
      }

      if (compact) {
        return Column(
          spacing: 9,
          children: [for (int i = 0; i < 3; i++) card(i)],
        );
      }
      return IntrinsicHeight(
        child: Row(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (int i = 0; i < 3; i++) Expanded(child: card(i))],
        ),
      );
    },
  );
}

class _PracticeHeader extends StatelessWidget {
  const _PracticeHeader(
    this.kind,
    this.title,
    this.summary, {
    this.level = 1,
    this.total,
  });
  final String kind, title, summary;
  final int level;
  final int? total;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final compact = b.maxWidth < 570 * c.scale;
      final small = b.maxWidth < 336 * c.scale;
      final heading = Text(
        title,
        style: style(
          compact ? 26 : 34,
          weight: 755,
          color: Colors.white,
          height: 1.16,
        ),
      );
      final subtitle = Text(
        summary,
        style: style(
          kind == 'result'
              ? 26
              : compact
              ? 14
              : 16,
          color: const Color(0xffd9e7fc),
          height: 1.5,
          weight: kind == 'result' ? 750 : 460,
        ),
      );
      final art = hasModels
          ? SizedBox(
              width: compact
                  ? small
                        ? 76
                        : 104
                  : 208,
              height: compact ? 78 : 136,
              child: _Tilt(
                builder: (yaw) => TweenAnimationBuilder<double>(
                  tween: Tween(end: level.toDouble()),
                  duration: AppMotion.duration(
                    c,
                    const Duration(milliseconds: 480),
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (_, t, _) =>
                      modelView('["emblem","$kind",$t,$yaw,$total]'),
                ),
              ),
            )
          : const SizedBox.shrink();
      return _ChapterSurface(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 18 : 32,
            vertical: compact ? 14 : 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.t(
                            'TINGKATAN 2   /   BAB 13',
                            'FORM 2   /   CHAPTER 13',
                          ),
                          style: style(
                            11.5,
                            weight: 660,
                            color: ice,
                            spacing: .76,
                          ),
                        ),
                        gap8,
                        heading,
                        if (!compact) ...[gap8, subtitle],
                      ],
                    ),
                  ),
                  space8,
                  art,
                ],
              ),
              if (compact) ...[gap8, subtitle],
            ],
          ),
        ),
      );
    },
  );
}

class _Tilt extends StatefulWidget {
  const _Tilt({required this.builder});
  final Widget Function(double yaw) builder;
  @override
  State<_Tilt> createState() => _TiltState();
}

class _TiltState extends State<_Tilt> {
  double yaw = 0;
  void reset() => setState(() => yaw = 0);
  @override
  Widget build(BuildContext c) => MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (e) =>
          setState(() => yaw = (yaw + e.delta.dx * .012).clamp(-.3, .62)),
      onHorizontalDragEnd: (_) => reset(),
      onHorizontalDragCancel: reset,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: yaw),
        curve: Curves.easeOutCubic,
        duration: AppMotion.duration(
          c,
          Duration(milliseconds: yaw == 0 ? 330 : 60),
        ),
        builder: (_, angle, _) => widget.builder(angle),
      ),
    ),
  );
}

class OutcomeSet {
  const OutcomeSet(this.kind, this.labels, this.colors);
  final String kind;
  final List<String> labels;
  final List<int> colors;

  factory OutcomeSet.numbers(int n) => OutcomeSet('cards', [
    for (int i = 1; i <= n; i++) '$i',
  ], List.filled(n, 0));

  Widget view(BuildContext c, {List<int> hits = const []}) => Container(
    height: labels.length <= 8 ? 93 : 138,
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      color: c.p.surfaceContainerLow,
    ),
    child: _Tilt(
      builder: (angle) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: hits.isEmpty ? 0 : 1),
        curve: Curves.easeOutCubic,
        duration: AppMotion.duration(c, const Duration(milliseconds: 290)),
        builder: (_, focus, _) => modelView(
          jsonEncode([
            'tokens',
            kind,
            labels,
            colors,
            hits,
            angle,
            focus,
            MediaQuery.disableAnimationsOf(c),
          ]),
        ),
      ),
    ),
  );
}
