part of 'main.dart';

class Lesson extends StatefulWidget {
  const Lesson({required this.index, super.key});
  final int index;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  int step = 0;
  int attempt = 0;
  bool ready = false;
  int? answer;
  final picked = <int>{};
  bool checked = false;
  void change(int page) => setState(() {
    if (page == 1) {
      ready = false;
      checked = false;
      picked.clear();
    }
    if (page == 2) {
      if (answer != null) attempt++;
      answer = null;
    }
    step = page;
  });
  @override
  Widget build(BuildContext c) {
    final i = widget.index;
    final unit = units[i];
    final check = lessonCheck(i, attempt);
    final steps = [
      c.t('Konsep', 'Concept'),
      c.t('Aktiviti', 'Activity'),
      c.t('Semakan', 'Check'),
    ];
    final correct = answer == check.correct;
    final completed = c.state.activity.finished(i);
    return PageBody(
      scrollKey: (i, step, attempt),
      width: 910,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => c.go('/'),
            icon: const MotionIcon(Icons.arrow_back_rounded, size: 18),
            label: Text(c.t('Semua modul', 'All modules')),
          ),
        ),
        gap12,
        _ModuleHeading(
          index: i,
          subtitle: '${c.t("SP", "LS")} ${unit.standard}',
          reference: '${c.t("Buku teks, ms.", "Textbook, pp.")} ${unit.pages}',
        ),
        LayoutBuilder(
          builder: (c, box) {
            final wide = box.maxWidth >= 450 * c.scale;
            return Row(
              spacing: wide ? 14 : 8,
              children: [
                for (final (j, name) in steps.indexed)
                  Expanded(
                    child: Semantics(
                      selected: j == step,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (wide) ...[
                                AnimatedContainer(
                                  width: 27,
                                  height: 27,
                                  duration: AppMotion.duration(
                                    c,
                                    const Duration(milliseconds: 190),
                                  ),
                                  decoration: BoxDecoration(
                                    color: j <= step
                                        ? c.p.primary
                                        : c.p.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: j < step
                                      ? MotionIcon(
                                          Icons.check_rounded,
                                          size: 17,
                                          color: c.p.onPrimary,
                                        )
                                      : Text(
                                          '${j + 1}',
                                          style: style(
                                            13,
                                            weight: 690,
                                            color: j == step
                                                ? c.p.onPrimary
                                                : c.p.primary,
                                          ),
                                        ),
                                ),
                                space8,
                              ],
                              Expanded(
                                child: Text(
                                  wide ? name : '${j + 1}. $name',
                                  style: style(
                                    wide ? 15 : 13,
                                    weight: j == step ? 690 : 560,
                                    color: j == step
                                        ? c.p.primary
                                        : c.p.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          gap8,
                          meter(c, j <= step ? 1 : 0),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        gap24,
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step == 0) ...[
                MathCopy(
                  c.tr(unit.idea),
                  style: style(17, weight: 470, height: 1.65),
                ),
                gap24,
                Formula(i),
                gap24,
                _WorkedExample(i, key: ValueKey(i)),
              ] else if (step == 1) ...[
                if (i == 0)
                  Lab(
                    embedded: true,
                    onReady: (value) => setState(() => ready = value),
                  )
                else
                  selectionActivity(c, i),
              ] else ...[
                AnswerPanel(
                  question: check,
                  selected: answer,
                  onPick: (value) {
                    if (answer != null) return;
                    setState(() => answer = value);
                    c.state.complete(i, value, attempt: attempt);
                  },
                ),
                if (correct) ...[
                  gap16,
                  Text(
                    c.t(
                      'Modul 13.${i + 1} selesai.',
                      'Module 13.${i + 1} complete.',
                    ),
                    style: style(16, weight: 650, color: c.p.primary),
                  ),
                ] else if (answer != null) ...[
                  gap16,
                  Text(
                    c.t(
                      'Cuba gunakan langkah di atas untuk menjawab soalan baharu.',
                      'Try using the steps above to solve a new question.',
                    ),
                    style: style(15, color: c.p.onSurfaceVariant),
                  ),
                ],
              ],
              gap24,
              const Divider(),
              gap16,
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (step > 0)
                    TextButton.icon(
                      onPressed: () => change(step - 1),
                      label: Text(c.t('Kembali', 'Back')),
                      icon: const MotionIcon(Icons.chevron_left_rounded),
                    )
                  else
                    TextButton.icon(
                      onPressed: () => showNotes(c),
                      icon: const MotionIcon(Icons.description_outlined, size: 18),
                      label: Text(c.t('Nota ringkas', 'Quick notes')),
                    ),
                  if (step == 0)
                    nextButton(
                      c.t('Cuba aktiviti', 'Try activity'),
                      () => change(1),
                    )
                  else if (step == 1)
                    nextButton(
                      c.t('Uji kefahaman', 'Check understanding'),
                      ready ? () => change(2) : null,
                    )
                  else if (answer != null && completed)
                    OutlinedButton.icon(
                      onPressed: () => change(2),
                      icon: const MotionIcon(Icons.refresh_rounded),
                      label: Text(
                        correct
                            ? c.t('Soalan lain', 'Another question')
                            : c.t('Cuba lagi', 'Try again'),
                      ),
                    )
                  else if (answer != null)
                    nextButton(
                      c.t('Cuba lagi', 'Try again'),
                      () => change(2),
                      icon: Icons.refresh_rounded,
                    ),
                  if (step == 2 && completed)
                    nextButton(
                      i < 3
                          ? c.t('Modul seterusnya', 'Next module')
                          : c.t('Buka kuiz', 'Open quiz'),
                      () => i < 3 ? c.lesson(i + 1) : c.go('/quiz'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget selectionActivity(BuildContext c, int index) {
    final tree = index == 1;
    final complement = index == 2;
    final values = tree
        ? (c.en ? ['HH', 'HT', 'TH', 'TT'] : ['GG', 'GA', 'AG', 'AA'])
        : complement
        ? ['1', '2', '3', '4', '5', '6', '7', '8']
        : ['12', '24', '30', '36'];
    final keySet = tree
        ? {1, 2}
        : complement
        ? {0, 2, 4, 6}
        : {1};
    final prompt = tree
        ? c.t(
            'Syiling adil dilambung dua kali. Pilih semua kesudahan dengan tepat satu gambar.',
            'A fair coin is tossed twice. Select every outcome with exactly one head.',
          )
        : complement
        ? c.t(
            'Pilih satu kad secara rawak daripada 1 hingga 8. Peristiwa A ialah mendapat nombor genap. Pilih semua unsur dalam pelengkap peristiwa A (A′).',
            'Draw a card at random from 1 to 8. Event A means drawing an even number. Select every element in the complement of event A (A′).',
          )
        : c.t(
            'Sebuah kedai mempamerkan 60 buku. Kebarangkalian memilih buku fiksyen secara rawak ialah 3/5. Berapa buah buku bukan fiksyen di kedai itu?',
            'A shop displays 60 books. A randomly selected book has a 3/5 chance of being fiction. How many books are non-fiction?',
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MathCopy(prompt, style: style(17, weight: 580, height: 1.55)),
        if (!ready)
          _Hint(switch (index) {
            1 => (
              'Ikut setiap laluan daripada mula hingga hujung. Kira berapa kali gambar muncul pada setiap laluan.',
              'Follow each path from start to finish. Count how many heads occur on each path.',
            ),
            2 => (
              'Bandingkan unsur ruang sampel dengan unsur A satu demi satu. Ketepikan unsur yang sudah berada dalam A.',
              'Compare each sample point with A. Set aside the ones already in A.',
            ),
            _ => (
              'Cari bahagian buku bukan fiksyen menggunakan pelengkap. Kemudian fikirkan cara menukar bahagian itu kepada bilangan buku.',
              'Find the non-fiction proportion using the complement. Then think about how to convert a proportion into a book count.',
            ),
          }),
        gap16,
        if (tree) ...[
          Text(
            c.t('Gambar (G)    •    Angka (A)', 'Heads (H)    •    Tails (T)'),
            style: style(14, color: c.p.onSurfaceVariant),
          ),
          gap16,
          SizedBox(
            height: 205,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _Tree(c.p.outline, c.p.primary, picked.toSet()),
                ),
                for (final (level, items) in [
                  [c.t('Mula', 'Start')],
                  c.en ? ['H', 'T'] : ['G', 'A'],
                  values,
                ].indexed)
                  for (final (k, item) in items.indexed)
                    Align(
                      alignment: Alignment(
                        (level - 1) * .91,
                        (k + .5) * 2 / items.length - 1,
                      ),
                      child: Container(
                        width: 64,
                        height: 39,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: level == 2 && picked.contains(k)
                              ? c.p.primaryContainer
                              : c.p.surfaceContainerLow,
                          border: Border.all(color: c.p.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: FittedBox(
                          child: Text(item, style: style(15, weight: 650)),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          gap16,
        ],
        if (tree || complement) ...[
          MathCopy(
            '${c.t("Ruang sampel", "Sample space")} S = {${values.join(", ")}}',
            style: style(16, weight: 600),
          ),
          gap8,
          if (complement) ...[
            MathCopy('A = {2, 4, 6, 8}', style: style(16, weight: 600)),
            gap8,
          ],
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (k, v) in values.indexed)
              FilterChip(
                selected: picked.contains(k),
                label: Text(v),
                onSelected: ready
                    ? null
                    : (yes) => setState(() {
                        checked = false;
                        if (index == 3) picked.clear();
                        if (yes) {
                          picked.add(k);
                        } else {
                          picked.remove(k);
                        }
                      }),
              ).withIconMotion(),
          ],
        ),
        if (!ready) ...[
          gap16,
          OutlinedButton(
            onPressed: picked.isEmpty || checked
                ? null
                : () {
                    if (checked) return;
                    setState(() {
                      checked = true;
                      ready = setEquals(picked, keySet);
                    });
                    _answerFeedback(c, ready);
                  },
            child: Text(c.t('Semak jawapan', 'Check answer')),
          ),
        ],
        if (checked) ...[
          gap16,
          WorkedSolution(
            good: ready,
            answer: tree || complement
                ? '{${keySet.map((k) => values[k]).join(", ")}}'
                : c.t('24 buah buku', '24 books'),
            steps: switch (index) {
              1 => const [
                WorkStep.pairs,
                WorkStep(
                  'Setiap lambungan mempunyai 2 kemungkinan.',
                  'Each toss has 2 possible outcomes.',
                  'n(S) = 2 × 2',
                ),
                WorkStep(
                  'Ada 4 pasangan. Ikut cabang pokok untuk mendapat GG, GA, AG dan AA.',
                  'There are 4 pairs. Follow the tree branches to get HH, HT, TH and TT.',
                  'n(S) = 4',
                ),
                WorkStep(
                  'GG ada dua gambar dan AA tiada gambar. Ketepikan kedua-duanya.',
                  'HH has two heads and TT has none. Set both aside.',
                ),
                WorkStep(
                  'Pilih pasangan yang ada tepat satu gambar.',
                  'Select the pairs that have exactly one head.',
                ),
              ],
              2 => const [
                WorkStep.remaining,
                WorkStep(
                  'Senaraikan semua kad.',
                  'List all the cards.',
                  'S = {1, 2, 3, 4, 5, 6, 7, 8}',
                ),
                WorkStep(
                  'Potong semua nombor genap dalam A.',
                  'Cross out the even numbers in A.',
                  'A = {2, 4, 6, 8}',
                ),
                WorkStep(
                  'Ambil nombor yang tinggal.',
                  'Keep the remaining numbers.',
                  'A′ = {1, 3, 5, 7}',
                ),
              ],
              _ => const [
                WorkStep.complement,
                WorkStep(
                  'A ialah peristiwa memilih buku fiksyen. Masukkan kebarangkalian ini.',
                  'A means choosing fiction. Substitute its probability.',
                  'P(A′) = 1 − 3/5',
                ),
                WorkStep(
                  'Tulis 1 sebagai 5/5 dan tolak.',
                  'Write 1 as 5/5 and subtract.',
                  '5/5 − 3/5 = 2/5',
                ),
                WorkStep(
                  'Bilangan buku bukan fiksyen ditulis n(A′). Darabkan kebarangkalian memilih buku bukan fiksyen dengan jumlah buku dalam ruang sampel (S), iaitu n(S).',
                  'The number of non-fiction books is written n(A′). Multiply the probability of selecting non-fiction by the total number of books in the sample space (S), written n(S).',
                  'n(A′) = P(A′) × n(S)',
                ),
                WorkStep(
                  'Masukkan kebarangkalian bukan fiksyen dan jumlah buku.',
                  'Substitute the probability of non-fiction and the total books.',
                  'n(A′) = 2/5 × 60',
                ),
                WorkStep(
                  'Bahagikan 60 buku kepada 5 bahagian sama besar.',
                  'Divide 60 books into 5 equal parts.',
                  '60 ÷ 5 = 12',
                ),
                WorkStep(
                  'Ambil 2 bahagian untuk buku bukan fiksyen.',
                  'Take 2 parts for non-fiction books.',
                  '2 × 12 = 24',
                ),
              ],
            },
          ),
        ],
      ],
    );
  }
}

class _Tree extends CustomPainter {
  const _Tree(this.line, this.accent, this.selection);
  final Color line, accent;
  final Set<int> selection;
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, w = size.width;
    for (int i = 0; i < 4; i++) {
      final middle = Offset(w * .5, 19.5 + (h - 39) * (i < 2 ? .25 : .75));
      final pen = Paint()
        ..color = selection.contains(i) ? accent : line
        ..strokeWidth = 2;
      canvas.drawLine(
        middle,
        Offset(w * .955 - 28, 19.5 + (h - 39) * (i + .5) / 4),
        pen,
      );
      if (i.isEven) {
        if (selection.contains(i + 1)) pen.color = accent;
        canvas.drawLine(Offset(w * .045 + 28, h * .5), middle, pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Tree old) =>
      !setEquals(old.selection, selection) || accent != old.accent;
}

/// The mathematical set and the raised pieces in Three.js share a single
/// selection. The text and fraction also work without a GPU.
class _WorkedExample extends StatefulWidget {
  const _WorkedExample(this.index, {super.key});
  final int index;

  @override
  State<_WorkedExample> createState() => _WorkedExampleState();
}

class _WorkedExampleState extends State<_WorkedExample> {
  bool alternate = false;
  double yaw = 0;
  @override
  Widget build(BuildContext c) {
    final i = widget.index;
    final labels = [
      [c.t('Gambar', 'Heads'), c.t('Angka', 'Tails')],
      [c.t('Genap', 'Even'), c.t('Ganjil', 'Odd')],
      ['A′', 'A'],
      [c.t('60 tiket', '60 tickets'), c.t('100 tiket', '100 tickets')],
    ][i];
    final total = [25, 6, 5, alternate ? 100 : 60][i];
    final selected = [
      for (int n = 0; n < total; n++)
        if (switch (i) {
          0 => (n < 14) != alternate,
          1 => n.isOdd != alternate,
          2 => (n >= 2) != alternate,
          _ => n < total ~/ 4,
        })
          n,
    ];
    final focus = i == 3
        ? c.t('Tiket menang', 'Winning tickets')
        : labels[alternate ? 1 : 0];
    final count = selected.length;
    final description = '$focus  ·  $count / $total';
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.t('Contoh', 'Example'), style: style(19, weight: 700)),
        gap8,
        MathCopy(
          c.tr(units[i].example),
          style: style(16, weight: 450, height: 1.65),
        ),
        gap12,
        Tex(equations[i].last, c.tr(units[i].example)),
      ],
    );
    final illustration = Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 9),
      decoration: BoxDecoration(
        color: c.p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.p.outline),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final (j, label) in labels.indexed)
                ChoiceChip(
                  key: Key('sample-$j'),
                  selected: alternate == (j == 1),
                  onSelected: (_) => setState(() => alternate = j == 1),
                  showCheckmark: false,
                  label: Text(label, style: style(13, weight: 620)),
                  visualDensity: VisualDensity.compact,
                ).withIconMotion(),
            ],
          ),
          if (hasModels)
            SizedBox(
              height: 150,
              width: double.infinity,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (event) => setState(() {
                    yaw = (yaw + event.delta.dx * .009).clamp(-.22, .67);
                  }),
                  onHorizontalDragEnd: (_) => setState(() => yaw = 0),
                  onHorizontalDragCancel: () => setState(() => yaw = 0),
                  child: TweenAnimationBuilder<double>(
                    duration: AppMotion.duration(
                      c,
                      Duration(milliseconds: yaw == 0 ? 320 : 70),
                    ),
                    curve: Curves.easeOutCubic,
                    tween: Tween(end: yaw),
                    builder: (_, angle, _) => modelView(
                      '["example",$i,${c.en},$total,$selected,$angle,0,${MediaQuery.disableAnimationsOf(c)}]',
                    ),
                  ),
                ),
              ),
            )
          else if (i == 1 || i == 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                '{${selected.map((n) => n + 1).join(", ")}}',
                style: style(17, weight: 650),
              ),
            ),
          Semantics(
            label: description,
            liveRegion: true,
            excludeSemantics: true,
            child: _Reveal(
              key: ValueKey(alternate),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Text(focus, style: style(14, weight: 610)),
                  Tex('\\frac{$count}{$total}', description, size: 17),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (c, b) {
        if (b.maxWidth < 665 * c.scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [copy, gap16, illustration],
          );
        }
        return Row(
          children: [
            Expanded(flex: 61, child: copy),
            const SizedBox(width: 24),
            Expanded(flex: 39, child: illustration),
          ],
        );
      },
    );
  }
}
