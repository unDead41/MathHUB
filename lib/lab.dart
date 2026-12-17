part of 'main.dart';

class Experiment {
  Experiment(this.sides, {math.Random? random})
    : random = random ?? math.Random(),
      counts = List.filled(sides, 0);
  final int sides;
  final math.Random random;
  final List<int> counts;
  final List<double> ratios = [];
  int hits = 0;
  int? last;
  int get n => ratios.length;
  void run(int trials) {
    for (int i = 0; i < trials && n < 100000; i++) {
      final index = random.nextInt(sides);
      last = index;
      counts[index]++;
      if (sides == 2 ? index == 0 : index.isOdd) hits++;
      ratios.add(hits / (n + 1));
    }
  }
}

class Lab extends StatefulWidget {
  const Lab({super.key, this.embedded = false, this.onReady});
  final bool embedded;
  final ValueChanged<bool>? onReady;
  @override
  State<Lab> createState() => _LabState();
}

class _LabState extends State<Lab> {
  final experiments = [Experiment(2), Experiment(6)];
  int selected = 0;
  double yaw = 0, pitch = 0;
  bool get coin => selected == 0;
  Experiment get ex => experiments[selected];
  void update(VoidCallback action) {
    setState(() {
      yaw = pitch = 0;
      action();
    });
    widget.onReady?.call(ex.n >= 25);
  }

  @override
  Widget build(BuildContext c) {
    final event = coin
        ? c.t('gambar', 'heads')
        : c.t('nombor genap', 'even number');
    String label(int i) => coin
        ? (i == 0 ? c.t('Gambar', 'Heads') : c.t('Angka', 'Tails'))
        : '${i + 1}';
    final ratio = ex.n == 0 ? '—' : ex.ratios.last.toStringAsFixed(4);
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            for (final (i, name) in [
              c.t('Syiling', 'Coin'),
              c.t('Dadu', 'Die'),
            ].indexed)
              ChoiceChip(
                label: Text(name),
                showCheckmark: false,
                avatar: MotionIcon(
                  i == 0 ? Icons.toll_rounded : Icons.casino_outlined,
                  active: selected == i,
                  size: 19,
                ),
                selected: selected == i,
                onSelected: (_) => update(() => selected = i),
              ).withIconMotion(),
          ],
        ),
        gap12,
        SizedBox(
          height: 178,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.08,
                    colors: [c.p.surface, c.p.primaryContainer],
                  ),
                  border: Border.all(color: c.p.outline),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              if (!hasModels)
                Center(
                  child: Text(
                    label(ex.last ?? (coin ? 0 : 4)),
                    style: style(28, weight: 700, color: c.p.primary),
                  ),
                ),
              if (hasModels)
                Semantics(
                  label: c.t(
                    'Model 3D, seret untuk putar',
                    '3D model, drag to rotate',
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: (details) => setState(() {
                      yaw += details.delta.dx * .015;
                      pitch -= details.delta.dy * .015;
                    }),
                    child: modelView(
                      '[${ex.sides},${ex.last ?? (coin ? 0 : 4)},${ex.n},$yaw,$pitch,${MediaQuery.disableAnimationsOf(c)}]',
                    ),
                  ),
                ),
              if (hasModels)
                Positioned(
                  right: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: c.t('Sudut asal', 'Reset view'),
                    icon: const MotionIcon(Icons.threed_rotation_rounded, size: 20),
                    onPressed: () => setState(() => yaw = pitch = 0),
                  ).withIconMotion(),
                ),
              if (hasModels)
                Positioned(
                  left: 12,
                  bottom: 8,
                  child: IgnorePointer(
                    child: Text(
                      c.t('Seret untuk putar', 'Drag to rotate'),
                      style: style(11, color: c.p.onSurfaceVariant),
                    ),
                  ),
                ),
            ],
          ),
        ),
        gap16,
        MathCopy(
          c.t(
            'Peristiwa A ialah mendapat $event. Jalankan sekurang-kurangnya 25 cubaan dan bandingkan nisbah dengan 1/2.',
            'Event A is getting ${coin ? "heads" : "an even number"}. Run at least 25 trials and compare your ratio with 1/2.',
          ),
          style: style(15, weight: 460, height: 1.55),
        ),
        gap16,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in [1, 25, 100, 1000])
              FilledButton(
                onPressed: ex.n + n > 100000
                    ? null
                    : () => update(() => ex.run(n)),
                key: Key('run-$n'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  minimumSize: const Size(48, 46),
                ),
                child: Text('+$n'),
              ),
            IconButton(
              tooltip: c.t('Set semula', 'Reset'),
              onPressed: ex.n == 0
                  ? null
                  : () => update(
                      () => experiments[selected] = Experiment(ex.sides),
                    ),
              icon: const MotionIcon(Icons.refresh_rounded),
            ).withIconMotion(),
          ],
        ),
        gap16,
        Text(
          '${c.t("Hasil terakhir", "Last outcome")}   ${ex.last == null ? "—" : label(ex.last!)}',
          style: style(14, color: c.p.onSurfaceVariant),
        ),
        gap12,
        Row(
          children: [
            for (int i = 0; i < ex.sides; i++)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 2,
                  ),
                  decoration: BoxDecoration(
                    color: ex.last == i
                        ? c.p.primaryContainer
                        : c.p.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        label(i),
                        style: style(
                          13,
                          weight: 500,
                          color: c.p.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        child: Text(
                          '${ex.counts[i]}',
                          style: style(16, weight: 660),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    final chart = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.t('Kebarangkalian eksperimen', 'Experimental probability'),
          style: style(16, weight: 650),
        ),
        gap8,
        Semantics(
          liveRegion: true,
          child: ex.n == 0
              ? Text(
                  c.t('Belum ada cubaan', 'No trials yet'),
                  style: style(18, weight: 650, color: c.p.primary),
                )
              : Tex(
                  '\\frac{${ex.hits}}{${ex.n}} = $ratio',
                  '${ex.hits} / ${ex.n} = $ratio',
                ),
        ),
        gap16,
        Row(
          children: [
            SizedBox(
              height: 188,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final n in ['1', '0.5', '0'])
                    Text(n, style: style(11, color: c.p.onSurfaceVariant)),
                ],
              ),
            ),
            space8,
            Expanded(
              child: SizedBox(
                height: 174,
                child: TweenAnimationBuilder<double>(
                  key: ObjectKey(ex),
                  duration: AppMotion.duration(
                    c,
                    const Duration(milliseconds: 420),
                  ),
                  tween: Tween(begin: 0, end: ex.n.toDouble()),
                  curve: Curves.easeOutCubic,
                  builder: (_, n, _) => CustomPaint(
                    painter: _Graph(
                      ex.ratios,
                      c.p.primary,
                      c.p.outline,
                      n.ceil(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            c.t('${ex.n} cubaan', '${ex.n} trials'),
            style: style(12, color: c.p.onSurfaceVariant),
          ),
        ),
        gap8,
        Wrap(
          spacing: 20,
          runSpacing: 6,
          children: [
            for (final (color, name) in [
              (c.p.primary, c.t('Eksperimen', 'Experiment')),
              (const Color(0xffed9043), c.t('Teori (0.5)', 'Theory (0.5)')),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(height: 3, width: 16, color: color),
                  space8,
                  Text(name, style: style(13)),
                ],
              ),
          ],
        ),
        gap24,
        Note(
          ex.n < 25
              ? c.t(
                  'Setiap cubaan adalah bebas. Tambah cubaan untuk melihat perubahan graf.',
                  'Each trial is independent. Add trials to see how the graph changes.',
                )
              : c.t(
                  'Beza mutlak daripada 0.5 ialah ${(ex.ratios.last - .5).abs().toStringAsFixed(4)}. Apabila cubaan bertambah, nisbah cenderung menghampiri 0.5 walaupun graf boleh turun naik.',
                  'The absolute difference from 0.5 is ${(ex.ratios.last - .5).abs().toStringAsFixed(4)}. As trials increase, the ratio tends to approach 0.5, even though the graph may fluctuate.',
                ),
        ),
      ],
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (c, b) => b.maxWidth > 720 * c.scale
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: controls),
                    const SizedBox(width: 44),
                    Expanded(child: chart),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [controls, gap24, const Divider(), gap24, chart],
                ),
        ),
        if (ex.n == 100000) ...[
          gap8,
          Text(
            c.t(
              'Had 100 000 cubaan dicapai. Set semula untuk bermula kembali.',
              '100,000 trials reached. Reset to start over.',
            ),
          ),
        ],
      ],
    );
    if (widget.embedded) return body;
    return PageBody(
      width: 1020,
      children: [
        _PracticeHeader(
          'lab',
          c.t('Simulasi kebarangkalian', 'Probability simulation'),
          c.t(
            'Bandingkan keputusan rawak dengan kebarangkalian teori bagi syiling dan dadu adil.',
            'Compare random outcomes with theoretical probability for a fair coin and die.',
          ),
        ),
        gap16,
        Paper(child: body),
        gap16,
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => c.lesson(0),
            icon: const MotionIcon(Icons.menu_book_rounded),
            label: Text(c.t('Buka modul 13.1', 'Open module 13.1')),
          ),
        ),
      ],
    );
  }
}

class _Graph extends CustomPainter {
  _Graph(this.data, this.ink, this.grid, this.count);
  final List<double> data;
  final Color ink, grid;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    pen
      ..color = const Color(0xffed9043)
      ..strokeWidth = 2;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(x + 5, size.height / 2),
        pen,
      );
    }
    if (count == 0) return;
    final path = Path();
    final stride = math.max(1, count ~/ 800);
    for (int i = 0; i < count; i += stride) {
      final x = size.width * i / math.max(1, data.length - 1);
      final y = (1 - data[i]) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final end = Offset(
      size.width * (count - 1) / math.max(1, data.length - 1),
      (1 - data[count - 1]) * size.height,
    );
    path.lineTo(end.dx, end.dy);
    canvas.drawPath(
      path,
      pen
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(end, 4, pen..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_Graph old) =>
      old.count != count ||
      old.ink != ink ||
      old.grid != grid ||
      old.data != data;
}
