part of 'main.dart';

void _answerFeedback(BuildContext c, bool correct, {bool react = true}) {
  if (react) EmberlynAnswer(correct).dispatch(c);
  if (c.state.sounds) playChime(success: correct);
}

class AnswerPanel extends StatelessWidget {
  const AnswerPanel({
    required this.question,
    required this.selected,
    required this.onPick,
    this.visual,
    this.hintIndex,
    this.twoColumns = false,
    this.showSolution = true,
    this.emberlynReacts = true,
    super.key,
  });
  final Question question;
  final Widget? visual;
  final int? hintIndex;
  final bool twoColumns, showSolution;
  // In a duel, the chime follows the learner but the opponent reacts to her own answer.
  final bool emberlynReacts;
  final int? selected;
  final ValueChanged<int> onPick;
  @override
  Widget build(BuildContext c) {
    final good = selected == question.correct;
    var submitted = selected != null;
    Widget option(int i) {
      final right = selected != null && question.correct == i;
      final mark = i == selected || right;
      final ink = right
          ? (c.night ? const Color(0xff64ddbb) : const Color(0xff047755))
          : mark
          ? c.p.error
          : c.p.onSurface;
      return AppInteractiveMotion(
        entrance: null,
        key: ValueKey((question, i)),
        enabled: selected == null,
        selected: mark,
        incorrect: mark && !right,
        accent: ink,
        radius: 15,
        hoverOffset: const Offset(.008, -.022),
        hoverScale: 1.006,
        pressScale: .976,
        child: _SurfaceMotion(
          enabled: selected == null,
          radius: 15,
          child: Material(
            color: mark ? ink.withValues(alpha: .08) : c.p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(
                color: mark ? ink : c.p.outline,
                width: mark ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('choice-$i'),
              onTap: selected != null
                  ? null
                  : () {
                      if (submitted) return;
                      submitted = true;
                      _answerFeedback(
                        c,
                        i == question.correct,
                        react: emberlynReacts,
                      );
                      onPick(i);
                    },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.duration(
                        c,
                        const Duration(milliseconds: 160),
                      ),
                      width: 36 * c.scale,
                      height: 36 * c.scale,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: mark
                            ? ink.withValues(alpha: .12)
                            : c.p.primaryContainer,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        'ABCD'[i],
                        style: style(
                          14,
                          weight: 720,
                          color: mark ? ink : c.p.primary,
                        ),
                      ),
                    ),
                    space12,
                    Expanded(
                      child: MathCopy(
                        question.choice(i, c.en),
                        style: style(16, color: ink, weight: 530),
                      ),
                    ),
                    if (mark)
                      _Reveal(
                        distance: 4,
                        child: MotionIcon(
                          right
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          color: ink,
                          size: 21,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MathCopy(
          c.tr(question.prompt),
          style: style(19, weight: 620, height: 1.45),
        ),
        if (visual != null) ...[gap16, visual!],
        if (selected == null) ...[
          gap8,
          _Hint(question.hint, index: hintIndex, key: ObjectKey(question)),
          gap8,
        ] else
          gap24,
        if (twoColumns)
          LayoutBuilder(
            builder: (c, box) {
              final paired = box.maxWidth >= 304 * math.max(1, c.scale);
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (int i = 0; i < 4; i++)
                    SizedBox(
                      width: paired ? (box.maxWidth - 12) / 2 : box.maxWidth,
                      child: option(i),
                    ),
                ],
              );
            },
          )
        else
          for (int i = 0; i < 4; i++) ...[option(i), gap12],
        if (selected != null && showSolution) ...[
          if (twoColumns) gap16 else gap8,
          WorkedSolution(
            steps: question.steps,
            answer: question.choice(question.correct, c.en),
            good: good,
          ),
        ],
      ],
    );
  }
}

class WorkedSolution extends StatefulWidget {
  const WorkedSolution({
    required this.steps,
    required this.answer,
    required this.good,
    this.review = false,
    super.key,
  });

  final List<WorkStep> steps;
  final String answer;
  // A solution shown alongside a history of attempts has no single grade.
  final bool? good;
  final bool review;

  @override
  State<WorkedSolution> createState() => _WorkedSolutionState();
}

class _WorkedSolutionState extends State<WorkedSolution> {
  @override
  void initState() {
    super.initState();
    if (widget.review) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scroll = Scrollable.maybeOf(context);
      if (scroll == null) return;
      // Long solutions should open at step one, even on a small phone.
      final fits = context.size!.height < scroll.position.viewportDimension;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: fits
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.explicit,
        duration: AppMotion.duration(
          context,
          const Duration(milliseconds: 250),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext c) {
    final status = widget.good == true
        ? (c.night ? const Color(0xff71e0af) : const Color(0xff087451))
        : c.p.error;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.p.primary.withValues(alpha: .045),
        border: Border.all(color: c.p.primary.withValues(alpha: .17)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                c.t('Jalan kerja', 'Worked solution'),
                style: style(17, weight: 700),
              ),
              if (widget.good case final good?)
                Semantics(
                  liveRegion: !widget.review,
                  child: Text(
                    good
                        ? c.t('Betul', 'Correct')
                        : c.t('Kurang tepat', 'Not quite'),
                    style: style(14, weight: 650, color: status),
                  ),
                ),
            ],
          ),
          for (final (i, step) in widget.steps.indexed) ...[
            gap16,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 25 * c.scale,
                  height: 25 * c.scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.p.primaryContainer,
                  ),
                  child: Text(
                    '${i + 1}',
                    semanticsLabel: c.t('Langkah ${i + 1}', 'Step ${i + 1}'),
                    style: style(
                      13,
                      weight: 700,
                      color: c.p.onPrimaryContainer,
                    ),
                  ),
                ),
                space12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (i == 0 &&
                          step.tex != null &&
                          step.calculation != null)
                        Text(
                          c.t('Formula asal', 'Original formula'),
                          style: style(15, weight: 680, color: c.p.primary),
                        ),
                      MathCopy(
                        c.t(step.ms, step.en),
                        style: style(15, weight: 480, height: 1.55),
                      ),
                      if (step.calculation case final calculation?) ...[
                        const SizedBox(height: 4),
                        if (step.tex case final tex?)
                          Tex(
                            i == 0 ? '\\boldsymbol{$tex}' : tex,
                            calculation,
                            size: i == 0 ? 19 : 18,
                          )
                        else
                          MathCopy(
                            calculation,
                            style: style(17, weight: 600, height: 1.5),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 28),
          MathCopy(
            '${c.t("Jawapan", "Answer")}  •  ${widget.answer}',
            style: style(16, weight: 700),
          ),
        ],
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<int>? result;
  int? selected;
  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    final done = result;
    if (done != null) {
      return PageBody(
        scrollKey: 'result',
        children: [
          _PracticeHeader(
            'result',
            c.t('Keputusan kuiz', 'Quiz results'),
            '${score(done)} / ${quiz.length}',
            level: score(done),
          ),
          gap16,
          Paper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score(done) == quiz.length
                      ? c.t('Semua jawapan betul.', 'All answers are correct.')
                      : c.t(
                          'Semak jalan kerja di bawah dan cuba semula soalan yang mencabar.',
                          'Review the solutions below and revisit difficult questions.',
                        ),
                  style: style(16),
                ),
                gap24,
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    nextButton(
                      c.t('Cuba lagi', 'Try again'),
                      () => setState(() {
                        result = null;
                        selected = null;
                      }),
                      icon: Icons.replay_rounded,
                    ),
                    OutlinedButton(
                      onPressed: () => c.go('/progress'),
                      child: Text(c.t('Lihat kemajuan', 'View progress')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          gap24,
          for (final (i, q) in quiz.indexed) ...[Review(i, q, done[i]), gap12],
        ],
      );
    }
    final n = a.draft.length;
    return PageBody(
      scrollKey: n,
      children: [
        const PracticeSwitch(bank: false),
        gap24,
        _PracticeHeader(
          'quiz',
          c.t('Kuiz Bab 13', 'Chapter 13 quiz'),
          c.t(
            'Jawab lapan soalan. Setiap jawapan disertakan dengan jalan kerja.',
            'Answer eight questions. Each answer includes a worked solution.',
          ),
        ),
        gap24,
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.t('Soalan ${n + 1} daripada 8', 'Question ${n + 1} of 8'),
                style: style(14, color: c.p.primary, weight: 660),
              ),
              gap12,
              meter(c, (n + 1) / 8),
              gap24,
              AnswerPanel(
                question: quiz[n],
                selected: selected,
                onPick: (i) {
                  if (selected == null) setState(() => selected = i);
                },
              ),
              gap12,
              Align(
                alignment: Alignment.centerRight,
                child: nextButton(
                  n == 7
                      ? c.t('Lihat keputusan', 'View results')
                      : c.t('Soalan seterusnya', 'Next question'),
                  selected == null
                      ? null
                      : () {
                          if (selected == null) return;
                          final recorded = c.state.answerQuiz(n, selected!);
                          setState(() {
                            selected = null;
                            result = recorded;
                          });
                        },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class Review extends StatelessWidget {
  const Review(this.index, this.item, this.answer, {super.key});
  final int index, answer;
  final Question item;
  @override
  Widget build(BuildContext c) => Paper(
    padding: 18,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MathCopy(
          '${index + 1}. ${c.tr(item.prompt)}',
          style: style(15, weight: 630),
        ),
        gap12,
        MathCopy(
          '${c.t("Jawapan anda", "Your answer")} • ${item.choice(answer, c.en)}',
          style: style(14),
        ),
        gap12,
        WorkedSolution(
          steps: item.steps,
          answer: item.choice(item.correct, c.en),
          good: answer == item.correct,
          review: true,
        ),
      ],
    ),
  );
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.state, a = s.activity;
    final duelFirst =
        GoRouterState.of(c).uri.queryParameters['section'] == 'duel';
    return PageBody(
      children: [
        _PracticeHeader(
          'progress',
          c.t('Kemajuan saya', 'My progress'),
          c.t(
            '${a.count} daripada 4 modul selesai',
            '${a.count} of 4 modules complete',
          ),
          level: a.count,
        ),
        if (duelFirst) ...[gap16, const _DuelProgress()],
        gap16,
        const _StudentCard(),
        gap16,
        const _LearningAnalytics(),
        gap16,
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.t('Kebarangkalian Mudah', 'Simple Probability'),
                style: style(20, weight: 705),
              ),
              gap16,
              const _ModuleMeter(),
              gap12,
              for (final (i, u) in units.indexed)
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    onTap: () => c.lesson(i),
                    leading: _SymbolBadge(
                      a.finished(i)
                          ? Icons.check_circle_rounded
                          : _unitIcons[i],
                      color: _unitAccent(c, i),
                    ),
                    title: Text(
                      '13.${i + 1}   ${c.tr(u.title)}',
                      style: style(15, weight: 560),
                    ),
                    trailing: const MotionIcon(Icons.chevron_right_rounded),
                  ).withIconMotion(),
                ),
            ],
          ),
        ),
        gap16,
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.t('Rekod kuiz', 'Quiz record'),
                style: style(19, weight: 660),
              ),
              gap12,
              Text(
                a.attempts.isEmpty
                    ? c.t(
                        'Belum ada kuiz yang diselesaikan.',
                        'No completed quizzes yet.',
                      )
                    : c.t(
                        'Terbaik   ${a.best}/8     •     ${a.attempts.length} cubaan',
                        'Best   ${a.best}/8     •     ${a.attempts.length} attempts',
                      ),
                style: style(16),
              ),
              if (a.attempts.isNotEmpty) ...[
                gap12,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final trial in a.attempts.toList().reversed.take(10))
                      ActionChip(
                        label: Text('${score(trial)}/8'),
                        onPressed: () => showDialog<void>(
                          context: c,
                          builder: (d) => AlertDialog(
                            title: Text(d.t('Semakan kuiz', 'Quiz review')),
                            content: SizedBox(
                              width: 620,
                              child: ListView(
                                shrinkWrap: true,
                                children: [
                                  for (final (j, q) in quiz.indexed) ...[
                                    Review(j, q, trial[j]),
                                    gap8,
                                  ],
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(d),
                                child: Text(d.t('Tutup', 'Close')),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              gap16,
              nextButton(
                a.draft.isEmpty
                    ? c.t('Mula kuiz', 'Start quiz')
                    : c.t('Sambung kuiz', 'Resume quiz'),
                () => c.go('/quiz'),
              ),
            ],
          ),
        ),
        if (!duelFirst) ...[gap16, const _DuelProgress()],
        gap16,
        SyncStatus(),
      ],
    );
  }
}

class _DuelProgress extends StatelessWidget {
  const _DuelProgress();

  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.t('Lawan AI', 'AI Duel'), style: style(19, weight: 660)),
          gap12,
          Text(
            c.t(
              '${a.games} perlawanan    •    ${a.wins} kemenangan',
              '${a.games} matches    •    ${a.wins} wins',
            ),
            style: style(16),
          ),
          gap12,
          const _DuelHistory(),
          gap16,
          OutlinedButton(
            onPressed: () => c.go('/duel'),
            child: Text(c.t('Mula perlawanan', 'Start a match')),
          ),
        ],
      ),
    );
  }
}
