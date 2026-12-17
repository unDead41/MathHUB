part of 'main.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    final small = MediaQuery.sizeOf(c).width < 650 * c.scale;
    return PageBody(
      width: 1180,
      children: [
        const _Greeting(),
        if (small) const _MobileIntro() else const ChapterBanner(),
        gap16,
        const _RoyaleInvite(),
        SizedBox(height: small ? 26 : 36),
        Row(
          children: [
            Expanded(
              child: Text(
                c.t('Modul pembelajaran', 'Study modules'),
                style: style(small ? 20 : 25, weight: 730),
              ),
            ),
            space8,
            if (!small) ...[
              const SizedBox(width: 110, child: _ModuleMeter()),
              space12,
            ],
            Text(
              '${a.count}/4 ${c.t("selesai", "complete")}',
              style: style(14, weight: 550, color: c.p.onSurfaceVariant),
            ),
          ],
        ),
        if (small) ...[gap12, const _ModuleMeter()],
        SizedBox(height: small ? 14 : 20),
        LayoutBuilder(
          builder: (c, b) {
            final cols = b.maxWidth >= 936 * c.scale
                ? 4
                : b.maxWidth >= 510 * c.scale
                ? 2
                : 1;
            if (cols == 1) {
              return Column(
                spacing: 11,
                children: [
                  for (int i = 0; i < 4; i++) UnitCard(i, compact: true),
                ],
              );
            }
            return Column(
              spacing: 20,
              children: [
                for (int first = 0; first < 4; first += cols)
                  IntrinsicHeight(
                    child: Row(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = first; i < first + cols; i++)
                          Expanded(child: UnitCard(i)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        if (!small) const SizedBox(height: 28),
        if (!small)
          LayoutBuilder(
            builder: (c, b) {
              final entries = [
                _Shortcut(
                  1,
                  c.t('Simulasi', 'Simulation'),
                  c.t('Lambung syiling atau dadu', 'Toss a coin or roll a die'),
                  '/lab',
                  const Color(0xff146ad8),
                ),
                _Shortcut(
                  2,
                  c.t('Lawan AI', 'AI Duel'),
                  c.t(
                    'Pilih 3, 5 atau 10 soalan',
                    'Choose 3, 5 or 10 questions',
                  ),
                  '/duel',
                  EmberlynIcon.accent,
                ),
                _Shortcut(
                  3,
                  c.t('Bank soalan', 'Question bank'),
                  c.t('24 soalan mengikut aras', '24 questions by level'),
                  '/bank',
                  const Color(0xff008471),
                ),
              ];
              if (b.maxWidth < 880 * c.scale) {
                return Column(spacing: 12, children: entries);
              }
              return IntrinsicHeight(
                child: Row(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final w in entries) Expanded(child: w)],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ModuleMeter extends StatelessWidget {
  const _ModuleMeter();
  @override
  Widget build(BuildContext c) => Row(
    spacing: 4,
    children: [
      for (int i = 0; i < units.length; i++)
        Expanded(
          child: meter(
            c,
            c.state.activity.finished(i) ? 1 : 0,
            color: _unitAccent(c, i),
          ),
        ),
    ],
  );
}

class UnitCard extends StatefulWidget {
  const UnitCard(this.index, {super.key, this.compact = false});
  final int index;
  final bool compact;
  @override
  State<UnitCard> createState() => _UnitCardState();
}

class _UnitCardState extends State<UnitCard> {
  bool hover = false;
  @override
  Widget build(BuildContext c) {
    final i = widget.index;
    final done = c.state.activity.finished(i);
    final small = widget.compact;
    final unit = units[i];
    final accent = _unitAccent(c, i);
    final badge = Container(
      decoration: BoxDecoration(
        color: c.p.surface.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text('13.${i + 1}', style: style(13, weight: 730, color: accent)),
    );
    final picture = _UnitArt(index: i, compact: small, hover: hover);
    final title = Text(
      c.tr(unit.title),
      style: style(small ? 16 : 18.5, weight: 695, spacing: -.48, height: 1.32),
    );
    final meta = Row(
      children: [
        MotionIcon(
          done ? Icons.check_circle_rounded : Icons.schedule_rounded,
          size: 16,
          color: done ? c.p.primary : c.p.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            done ? c.t('Selesai', 'Completed') : '${unit.minutes} min',
            style: style(
              13.5,
              weight: 540,
              color: done ? c.p.primary : c.p.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
    final arrow = AnimatedSlide(
      offset: Offset(hover ? .11 : 0, 0),
      duration: AppMotion.duration(c, const Duration(milliseconds: 185)),
      curve: Curves.easeOutCubic,
      child: MotionIcon(
        Icons.arrow_forward_rounded,
        size: 20,
        color: hover ? c.p.onPrimary : c.p.primary,
      ),
    );
    final affordance = AnimatedContainer(
      duration: AppMotion.duration(c, const Duration(milliseconds: 180)),
      width: small ? 29 : 34,
      height: small ? 29 : 34,
      decoration: BoxDecoration(
        color: hover ? c.p.primary : c.p.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: arrow,
    );
    final body = small
        ? Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: MediaQuery.sizeOf(c).width < 370 ? 74 : 98,
                    height: 77,
                    child: picture,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '13.${i + 1}',
                        style: style(13, weight: 670, color: accent),
                      ),
                      const SizedBox(height: 4),
                      title,
                      gap8,
                      meta,
                    ],
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.all(10), child: affordance),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1.89,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    picture,
                    Positioned(top: 13, left: 13, child: badge),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(19, 18, 17, 0),
                child: title,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(19, 20, 18, 18),
                child: Row(
                  children: [
                    Expanded(child: meta),
                    affordance,
                  ],
                ),
              ),
            ],
          );
    return AppInteractiveMotion(
      entrance: null,
      hoverOffset: const Offset(0, -.025),
      pressScale: .966,
      child: _SurfaceMotion(
        child: AnimatedContainer(
          duration: AppMotion.duration(c, const Duration(milliseconds: 160)),
          decoration: BoxDecoration(
            color: c.p.surface,
            borderRadius: BorderRadius.circular(small ? 18 : 21),
            border: Border.all(color: hover ? c.p.primary : c.p.outline),
            boxShadow: _depth(c, lifted: hover),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              body,
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: Key('unit-$i'),
                    onTap: () => c.lesson(i),
                    onHover: (v) => setState(() => hover = v),
                    hoverColor: Colors.transparent,
                    child: Semantics(
                      label: '13.${i + 1} ${c.tr(unit.title)}',
                      button: true,
                    ),
                  ),
                ),
              ),
            ],
          ).withIconMotion(),
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.icon, this.label, this.body, this.path, this.color);
  final int icon;
  final String label, body, path;
  final Color color;
  @override
  Widget build(BuildContext c) => AppInteractiveMotion(
    entrance: null,
    hoverOffset: const Offset(0, -.047),
    child: _SurfaceMotion(
      child: Material(
        color: c.p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.p.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => c.go(path),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: color.withValues(
                      alpha: color == EmberlynIcon.accent
                          ? (c.night ? .12 : .16)
                          : (c.night ? .25 : .09),
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _HubIcon(
                    icon,
                    c.night ? Color.lerp(color, Colors.white, .6)! : color,
                    active: true,
                    size: 23,
                  ),
                ),
                space12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(label, style: style(16, weight: 660)),
                      const SizedBox(height: 3),
                      Text(
                        body,
                        style: style(
                          13.5,
                          color: c.p.onSurfaceVariant,
                          weight: 460,
                        ),
                      ),
                    ],
                  ),
                ),
                MotionIcon(
                  Icons.chevron_right_rounded,
                  color: c.p.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ).withIconMotion(),
      ),
    ),
  );
}

void showNotes(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(
        c.t('Nota ringkas', 'Quick notes'),
        style: style(23, weight: 720),
      ),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, u) in units.indexed) ...[
                Text(
                  '13.${i + 1}   ${c.tr(u.title)}',
                  style: style(17, weight: 660, color: c.p.primary),
                ),
                gap8,
                MathCopy(
                  c.tr(u.idea),
                  style: style(15, height: 1.5, weight: 440),
                ),
                gap8,
                Formula(i),
                gap24,
              ],
              Text(
                c.t(
                  'Rujukan • Matematik Tingkatan 2 KSSM, ms. 276–293 dan DSKP, ms. 81–84.',
                  'References • Mathematics Form 2 KSSM, pp. 276–293 and DSKP, pp. 81–84.',
                ),
                style: style(13, color: c.p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.t('Tutup', 'Close')),
        ),
      ],
    ),
  );
}

class _MobileIntro extends StatelessWidget {
  const _MobileIntro();
  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.play_arrow_rounded,
        a.count == 4
            ? c.t('Ulang', 'Review')
            : a.lastUnit != null || a.count > 0
            ? c.t('Sambung', 'Continue')
            : c.t('Mula', 'Start'),
        () => c.lesson(a.nextUnit),
      ),
      (Icons.article_outlined, c.t('Nota', 'Notes'), () => showNotes(c)),
      (
        Icons.auto_stories_outlined,
        c.t('Latihan', 'Practice'),
        () => c.go('/bank'),
      ),
      (
        Icons.view_in_ar_outlined,
        c.t('Simulasi', 'Simulate'),
        () => c.go('/lab'),
      ),
    ];
    final accents = [
      c.p.primary,
      const Color(0xff8049d8),
      const Color(0xff067e70),
      const Color(0xff2260d8),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChapterSurface(
          mobile: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 19, 12, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      const MotionIcon(
                        Icons.school_outlined,
                        size: 17,
                        color: mint,
                      ),
                      space8,
                      Expanded(
                        child: Text(
                          c.t(
                            'TINGKATAN 2   /   BAB 13',
                            'FORM 2   /   CHAPTER 13',
                          ),
                          style: style(
                            11.5,
                            weight: 700,
                            spacing: .9,
                            color: ice,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                gap8,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    c.t('Kebarangkalian Mudah', 'Simple Probability'),
                    style: style(
                      26,
                      weight: 755,
                      height: 1.14,
                      color: Colors.white,
                    ),
                  ),
                ),
                gap12,
                const ProbabilityWheel(),
              ],
            ),
          ),
        ),
        gap16,
        LayoutBuilder(
          builder: (c, b) {
            final perRow = b.maxWidth < 263 * c.scale ? 2 : 4;
            return Wrap(
              runSpacing: 12,
              children: [
                for (final (i, action) in actions.indexed)
                  SizedBox(
                    width: b.maxWidth / perRow,
                    child: AppInteractiveMotion(
                      entrance: null,
                      pressScale: .945,
                      hoverScale: 1.035,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          key: i == 0 ? const Key('start') : null,
                          onTap: action.$3,
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  color: i == 0
                                      ? c.p.primary
                                      : accents[i].withValues(
                                          alpha: c.night ? .24 : .105,
                                        ),
                                  border: Border.all(
                                    color: accents[i].withValues(alpha: .14),
                                  ),
                                ),
                                child: MotionIcon(
                                  action.$1,
                                  color: i == 0
                                      ? c.p.onPrimary
                                      : c.night
                                      ? Color.lerp(
                                          accents[i],
                                          Colors.white,
                                          .58,
                                        )
                                      : accents[i],
                                  size: i == 0 ? 27 : 23,
                                ),
                              ),
                              gap8,
                              Text(
                                action.$2,
                                style: style(12.5, weight: 600),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ).withIconMotion(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
