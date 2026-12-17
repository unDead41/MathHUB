part of 'main.dart';

const ice = Color(0xffafe9ff), mint = Color(0xff60efce);

class ChapterBanner extends StatelessWidget {
  const ChapterBanner({super.key});
  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    return LayoutBuilder(
      builder: (c, b) {
        final wide = b.maxWidth >= 680 * c.scale;
        final tight = b.maxWidth < 840;
        final narrow = b.maxWidth < 335 * c.scale;
        final pad = tight
            ? 20.0
            : wide
            ? 40.0
            : 28.0;
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!narrow)
                  const MotionIcon(
                    Icons.school_outlined,
                    size: 19,
                    color: mint,
                  ),
                Text(
                  c.t('MATEMATIK TINGKATAN 2', 'FORM 2 MATHEMATICS'),
                  style: style(
                    12,
                    weight: 650,
                    spacing: narrow ? .25 : 1.05,
                    color: ice,
                  ),
                ),
                const MotionIcon(
                  Icons.chevron_right_rounded,
                  size: 15,
                  color: ice,
                ),
                Text(
                  c.t('BAB 13', 'CHAPTER 13'),
                  style: style(
                    12,
                    weight: 650,
                    spacing: narrow ? .25 : 1.05,
                    color: ice,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              c.t('Kebarangkalian Mudah', 'Simple Probability'),
              style: style(
                wide
                    ? (b.maxWidth * .037).clamp(29, 45)
                    : tight
                    ? 28
                    : 36,
                weight: 765,
                color: Colors.white,
                height: 1.12,
              ),
            ),
            gap12,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                c.t(
                  'Teroka ruang sampel, uji kebarangkalian dan bandingkan hasil eksperimen dengan teori.',
                  'Explore sample spaces, run experiments and compare your observations with theoretical probability.',
                ),
                style: style(
                  tight ? 14.5 : 16,
                  weight: 450,
                  height: 1.55,
                  color: const Color(0xffdbe6ff),
                ),
              ),
            ),
            gap24,
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  key: const Key('start'),
                  onPressed: () => c.lesson(a.nextUnit),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: tight ? 15 : 20),
                    foregroundColor: navy,
                    backgroundColor: mint,
                    minimumSize: const Size(48, 48),
                  ),
                  label: Text(
                    a.count == 4
                        ? c.t('Ulang kaji', 'Review')
                        : a.lastUnit != null || a.count > 0
                        ? c.t('Sambung belajar', 'Continue')
                        : c.t('Mula belajar', 'Start learning'),
                  ),
                  icon: const MotionIcon(
                    Icons.play_circle_fill_rounded,
                    size: 21,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => showNotes(c),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: tight ? 12 : 18),
                    backgroundColor: Colors.white.withValues(alpha: .09),
                    minimumSize: const Size(48, 48),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xff6484ad)),
                  ),
                  icon: const MotionIcon(Icons.description_outlined, size: 18),
                  label: Text(c.t('Nota ringkas', 'Quick notes')),
                ),
              ],
            ),
          ],
        );
        return _ChapterSurface(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              pad,
              wide ? 22 : 24,
              wide && !tight ? 30 : pad,
              wide ? 22 : 20,
            ),
            child: wide
                ? Row(
                    children: [
                      Expanded(
                        flex: 48,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: title,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(flex: 52, child: ProbabilityWheel()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, gap24, const ProbabilityWheel()],
                  ),
          ),
        );
      },
    );
  }
}

class _ChapterSurface extends StatelessWidget {
  const _ChapterSurface({required this.child, this.mobile = false});
  final Widget child;
  final bool mobile;
  @override
  Widget build(BuildContext c) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(mobile ? 22 : 25),
      boxShadow: _depth(c, lifted: true),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: c.state.palette.banner,
        stops: const [0, .62, 1],
      ),
    ),
    child: CustomPaint(
      painter: _OrbitField(mobile, c.state.palette),
      child: child,
    ),
  );
}

class _OrbitField extends CustomPainter {
  const _OrbitField(this.mobile, this.palette);
  final bool mobile;
  final HubPalette palette;
  @override
  void paint(Canvas g, Size s) {
    final area = Offset.zero & s;
    final center = Offset(
      s.width * (mobile ? .32 : .70),
      s.height * (mobile ? .65 : .5),
    );
    final radius = math.min(s.width * .51, s.height * 1.42);
    void glow(Offset at, double r, Color tint) {
      g.drawRect(
        area,
        Paint()
          ..shader = RadialGradient(colors: [tint, tint.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: at, radius: r)),
      );
    }

    glow(
      center,
      radius,
      Color.lerp(
        palette.accent(false),
        palette.accent(true),
        .22,
      )!.withValues(alpha: .6),
    );
    glow(Offset(s.width, 0), radius * .77, const Color(0x5522d2dc));
    glow(Offset(0, s.height), radius * .84, const Color(0x443751cf));
    g.save();
    g.translate(center.dx, center.dy);
    g.rotate(-.37);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final (i, k) in [.51, .76, 1.13, 1.2].indexed) {
      final r = radius * k;
      p.color = i == 2 ? const Color(0x4279d4ff) : const Color(0x2079baff);
      g.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * .92),
        p,
      );
    }
    g.restore();
    final stars = math.Random(13);
    for (int i = 0; i < 72; i++) {
      final x =
          s.width *
          (mobile ? stars.nextDouble() : .44 + .56 * stars.nextDouble());
      final y = s.height * stars.nextDouble();
      // Keep the interactive controls and text free of bright points.
      if (mobile && (y < s.height * .39 || x > s.width * .61)) continue;
      if (!mobile &&
          (x < s.width * .58 || y > s.height * .64 && s.height < 230)) {
        continue;
      }
      if (s.height > 235 && !mobile && x > s.width * .82) continue;
      final star = Paint()
        ..color = i % 9 == 0
            ? const Color(0xa5a8eeff)
            : const Color(0x62bee8ff);
      if (i % 9 == 0) {
        g.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 1.8, height: 9),
          star,
        );
        g.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 9, height: 1.8),
          star,
        );
      } else {
        g.drawCircle(Offset(x, y), stars.nextDouble() * 1.25 + .35, star);
      }
    }
  }

  @override
  bool shouldRepaint(_OrbitField old) =>
      mobile != old.mobile || palette != old.palette;
}

class ProbabilityWheel extends StatefulWidget {
  const ProbabilityWheel({super.key});
  @override
  State<ProbabilityWheel> createState() => _WheelState();
}

class _WheelState extends State<ProbabilityWheel>
    with SingleTickerProviderStateMixin {
  late final spin = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
    duration: const Duration(milliseconds: 1300),
  );
  final random = math.Random();
  int rule = 0;
  int? result;
  double from = 0, to = 0;
  static const sets = [
    {2, 4, 6, 8},
    {6, 7, 8},
    {1, 2},
  ];
  void roll() {
    if (spin.isAnimating) return;
    if (context.state.sounds) playChime();
    final selected = 1 + random.nextInt(8);
    setState(() {
      from = to % 1;
      to = from + 3 + ((1 - selected) / 8 - from) % 1;
      result = null;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      spin.value = 1;
      setState(() => result = selected);
    } else {
      spin.forward(from: 0).then((_) {
        if (mounted) setState(() => result = selected);
      });
    }
  }

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final options = [c.t('Genap', 'Even'), '> 5', '< 3'];
    final outcomes = sets[rule];
    return LayoutBuilder(
      builder: (c, b) {
        final vertical = b.maxWidth < 236 * c.scale;
        final roomy = b.maxWidth >= 446 * c.scale;
        final width = vertical
            ? math.min(252.0, b.maxWidth)
            : math.min(388.0, b.maxWidth - (roomy ? 166 : 122) * c.scale);
        final diameter = width / 1.27;
        final wheel = Semantics(
          label: c.t(
            'Roda lapan sektor sama besar. Putar roda.',
            'Wheel of eight equal sectors. Spin the wheel.',
          ),
          button: true,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: roll,
            child: SizedBox(
              width: width,
              height: diameter,
              child: AnimatedBuilder(
                animation: spin,
                builder: (c, _) {
                  final turns =
                      from +
                      (to - from) * Curves.easeOutCubic.transform(spin.value);
                  if (hasModels) {
                    return modelView(
                      '["wheel",${outcomes.toList()},$turns,$result]',
                    );
                  }
                  return CustomPaint(
                    painter: _WheelDrawing(outcomes, turns),
                    child: Center(
                      child: MotionIcon(
                        Icons.refresh_rounded,
                        color: navy,
                        size: diameter * .102,
                      ),
                    ),
                  );
                },
              ),
            ),
          ).withIconMotion(),
        );
        final settings = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              c.t('Peristiwa A', 'Event A'),
              style: style(13, weight: 650, color: ice),
            ),
            const SizedBox(height: 6),
            PopupMenuButton<int>(
              key: const Key('rule'),
              tooltip: c.t('Tukar peristiwa', 'Change event'),
              initialValue: rule,
              onSelected: (i) => setState(() => rule = i),
              itemBuilder: (_) => [
                for (final (i, o) in options.indexed)
                  PopupMenuItem(value: i, child: Text(o)),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x26132055),
                  border: Border.all(color: const Color(0x66afcaff)),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: mint,
                      ),
                    ),
                    space8,
                    Flexible(
                      child: Text(
                        options[rule],
                        style: style(14, weight: 630, color: Colors.white),
                      ),
                    ),
                    space8,
                    const MotionIcon(
                      Icons.expand_more_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ).withIconMotion(),
            gap8,
            _Reveal(
              key: ValueKey(rule),
              child: Tex(
                'P(A) = \\frac{${outcomes.length}}{8}',
                'P(A) = ${outcomes.length}/8',
                color: Colors.white,
                size: diameter < 190 ? 17 : 21,
              ),
            ),
            gap8,
            TextButton.icon(
              key: const Key('spin'),
              onPressed: roll,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xff2456da),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0x668bcaff)),
                ),
                padding: EdgeInsets.symmetric(horizontal: roomy ? 14 : 6),
                minimumSize: const Size(48, 41),
              ),
              icon: const MotionIcon(Icons.rotate_right_rounded, size: 18),
              label: Text(c.t('Putar roda', 'Spin wheel')),
            ),
            AnimatedSize(
              duration: AppMotion.duration(
                c,
                const Duration(milliseconds: 190),
              ),
              alignment: Alignment.topLeft,
              curve: Curves.easeOutCubic,
              child: result == null
                  ? const SizedBox.shrink()
                  : _Reveal(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          '$result ${outcomes.contains(result) ? '∈' : '∉'} A',
                          style: style(16, weight: 710, color: mint),
                        ),
                      ),
                    ),
            ),
          ],
        );
        final panel = roomy
            ? _Frost(
                radius: 21,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x65112156),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: const Color(0x558ec6ff)),
                  ),
                  child: settings,
                ),
              )
            : settings;
        if (vertical) return Column(children: [wheel, gap12, panel]);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            wheel,
            SizedBox(width: roomy ? 12 : 6),
            Flexible(child: panel),
          ],
        );
      },
    );
  }
}

class _WheelDrawing extends CustomPainter {
  const _WheelDrawing(this.selected, this.turns);
  final Set<int> selected;
  final double turns;
  @override
  void paint(Canvas g, Size size) {
    const pi = math.pi;
    final radius = size.shortestSide * .405;
    g.translate(size.width / 2, size.height / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x8899cefa);
    final flat = Paint();
    g.drawCircle(Offset.zero, radius * 1.13, line);
    for (int i = 0; i < 80; i++) {
      final phi = pi * i / 40;
      g.drawLine(
        Offset.fromDirection(phi, radius * 1.05),
        Offset.fromDirection(phi, radius * (i % 5 == 0 ? 1.13 : 1.08)),
        line,
      );
    }
    final disk = Rect.fromCircle(center: Offset.zero, radius: radius);
    for (int i = 0; i < 8; i++) {
      final theta = -pi / 2 + pi / 4 * i + 2 * pi * turns;
      final yes = selected.contains(i + 1);
      g.drawArc(
        disk,
        theta - pi / 8 + .009,
        pi / 4 - .018,
        true,
        flat..color = yes ? mint : const Color(0xff326aed),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: style(
            radius * .174,
            weight: 680,
            color: yes ? navy : Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = Offset.fromDirection(theta, radius * .685);
      tp.paint(g, p - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }
    g.drawCircle(
      Offset.zero,
      radius * .265,
      flat..color = const Color(0xff112d59),
    );
    g.drawCircle(Offset.zero, radius * .222, flat..color = Colors.white);
    g.drawPath(
      Path()
        ..moveTo(0, -radius * .87)
        ..lineTo(-.102 * radius, -radius * 1.16)
        ..lineTo(.102 * radius, -radius * 1.16)
        ..close(),
      flat..color = const Color(0xffffc354),
    );
  }

  @override
  bool shouldRepaint(_WheelDrawing old) =>
      old.turns != turns || old.selected != selected;
}

// These four illustrations use the same sample spaces as the lessons.
class _Diagram extends CustomPainter {
  const _Diagram(this.index, this.compact, this.en, this.dark);
  final int index;
  final bool compact, en, dark;
  @override
  void paint(Canvas g, Size size) {
    final colors = [
      const Color(0xff2a61dc),
      const Color(0xff008877),
      const Color(0xff7540d5),
      const Color(0xffce590d),
    ];
    final color = colors[index];
    final base = [
      const Color(0xffe5efff),
      const Color(0xffd9f6ef),
      const Color(0xffefe9ff),
      const Color(0xffffefda),
    ][index];
    final small = size.width < 150;
    final tint = dark && hasModels ? Color.lerp(base, navy, .82)! : base;
    final area = Offset.zero & size;
    g.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(
          radius: 1.02,
          colors: [
            Color.lerp(tint, Colors.white, dark ? .08 : .52)!,
            Color.lerp(tint, color, .11)!,
          ],
        ).createShader(area),
    );
    final shade = Paint()
      ..color = color.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    g.save();
    g.clipRect(area);
    final center = size.center(Offset.zero);
    for (final r in [.56, .69, .94]) {
      g.drawCircle(center, size.height * r, shade);
    }
    g.restore();
    if (hasModels) return;
    g.save();
    g.translate(size.width * (compact ? .5 : .55), size.height * .52);
    final factor = math.min(
      size.width / (compact ? 172 : 226),
      size.height / 125,
    );
    g.scale(factor);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.65
      ..color = color;
    final fill = Paint()..color = color;
    void label(String text, Offset point, {Color? ink, double height = 12}) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: style(
            small ? height + 2 : height,
            weight: 650,
            color: ink ?? color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(g, point - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }

    void dash(Offset a, Offset b) {
      final line = Paint()
        ..color = color.withValues(alpha: .52)
        ..strokeWidth = 1.3;
      for (double t = 0; t < 1; t += .07) {
        g.drawLine(Offset.lerp(a, b, t)!, Offset.lerp(a, b, t + .032)!, line);
      }
    }

    switch (index) {
      case 0:
        const origin = Offset(-64, 38);
        g.drawLine(origin, const Offset(66, 38), stroke);
        g.drawLine(origin, const Offset(-64, -33), stroke);
        dash(const Offset(-64, 0), const Offset(66, 0));
        final path = Path()..moveTo(-64, 30);
        const points = [
          Offset(-53, -21),
          Offset(-42, 10),
          Offset(-29, -12),
          Offset(-15, 7),
          Offset(2, -5),
          Offset(16, 4),
          Offset(28, -4),
          Offset(42, 2),
          Offset(53, -2),
          Offset(64, 0),
        ];
        for (final p in points) {
          path.lineTo(p.dx, p.dy);
        }
        g.drawPath(
          Path.from(path)
            ..lineTo(64, 38)
            ..lineTo(-64, 38)
            ..close(),
          shade,
        );
        g.drawPath(path, stroke..strokeWidth = 2.4);
        for (final p in points) {
          g.drawCircle(p, 3.2, fill);
          g.drawCircle(p, 1.35, Paint()..color = Colors.white);
        }
        label('0.5', const Offset(53, -14));
      case 1:
        const root = Offset(-62, 0);
        void node(Offset at, String text, bool active) {
          g.drawCircle(
            at,
            10.4,
            Paint()..color = active ? color : const Color(0xfff7fffc),
          );
          g.drawCircle(at, 10.4, stroke);
          label(text, at, ink: active ? Colors.white : color, height: 10.5);
        }
        for (int i = 0; i < 4; i++) {
          final mid = Offset(-6, i < 2 ? -24 : 24);
          final end = Offset(54, (i - 1.5) * 25);
          g.drawLine(root, mid, stroke);
          g.drawLine(mid, end, stroke);
          node(
            end,
            (en ? ['HH', 'HT', 'TH', 'TT'] : ['GG', 'GA', 'AG', 'AA'])[i],
            i == 1 || i == 2,
          );
        }
        node(root, 'S', true);
        node(const Offset(-6, -24), en ? 'H' : 'G', false);
        node(const Offset(-6, 24), en ? 'T' : 'A', false);
      case 2:
        final sample = RRect.fromRectAndRadius(
          const Rect.fromLTRB(-66, -38, 66, 38),
          const Radius.circular(8),
        );
        g.drawRRect(sample, shade);
        g.drawRRect(sample, stroke);
        g.drawCircle(
          const Offset(-15, 0),
          29,
          Paint()..color = const Color(0xfffaf8ff),
        );
        g.drawCircle(const Offset(-15, 0), 29, stroke);
        label('A', const Offset(-15, 0), height: 17);
        label('A′', const Offset(37, 0), height: 17);
        label('S', const Offset(-55, -26));
        for (final p in [
          const Offset(26, -20),
          const Offset(52, 19),
          const Offset(24, 22),
          const Offset(50, -15),
        ]) {
          g.drawCircle(p, 2.8, fill);
        }
      case 3:
        const values = [3, 5, 7, 9];
        for (int i = 0; i < 4; i++) {
          final x = -53.0 + 35 * i;
          final y = 32.0 - values[i] * 6;
          g.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(x - 11, y, x + 11, 32),
              const Radius.circular(3),
            ),
            Paint()..color = color.withValues(alpha: .34 + .21 * i),
          );
          label('${values[i]}', Offset(x, y - 11));
        }
        g.drawLine(const Offset(-72, 33), const Offset(72, 33), stroke);
    }
    g.restore();
  }

  @override
  bool shouldRepaint(_Diagram old) =>
      old.dark != dark ||
      old.index != index ||
      old.compact != compact ||
      old.en != en;
}
