part of 'main.dart';

class _QuestionBreakdown extends StatefulWidget {
  const _QuestionBreakdown({
    required this.item,
    required this.onBack,
    required this.onRetry,
  });
  final QuestionStats item;
  final VoidCallback onBack, onRetry;
  @override
  State<_QuestionBreakdown> createState() => _QuestionBreakdownState();
}

class _QuestionBreakdownState extends State<_QuestionBreakdown> {
  bool retry = false;
  int? picked;
  @override
  Widget build(BuildContext c) {
    final item = widget.item;
    final question = item.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('back-to-skills'),
            icon: const MotionIcon(Icons.arrow_back_rounded, size: 18),
            label: Text(c.t('Kembali ke graf', 'Back to graph')),
            onPressed: widget.onBack,
          ),
        ),
        Text(
          '${_itemLabel(c, item)}  ·  ${c.tr(item.skill.label)}',
          style: style(17, weight: 700, color: c.p.primary),
        ),
        gap12,
        if (retry) ...[
          Text(
            item.isQuiz
                ? c.t(
                    'Latihan ini tidak mengubah markah kuiz.',
                    'This retry does not change your quiz score.',
                  )
                : c.t(
                    'Jawapan ini dikira sebagai cubaan latihan baharu.',
                    'This answer counts as a new practice attempt.',
                  ),
            style: style(14, color: c.p.onSurfaceVariant),
          ),
          gap16,
          AnswerPanel(
            question: question,
            selected: picked,
            hintIndex: item.isQuiz ? null : item.index,
            onPick: (choice) {
              if (picked != null) return;
              setState(() => picked = choice);
              if (!item.isQuiz) c.state.recordPractice(item.index, choice);
            },
          ),
          if (picked != null) ...[
            gap16,
            FilledButton(
              onPressed: widget.onBack,
              child: Text(c.t('Lihat graf', 'View graph')),
            ),
          ],
        ] else ...[
          MathCopy(
            c.tr(question.prompt),
            style: style(17, weight: 590, height: 1.5),
          ),
          gap16,
          Text(
            c.t('Pilihan jawapan anda', 'Your answer history'),
            style: style(16, weight: 700),
          ),
          const SizedBox(height: 4),
          Text(
            _errorSummary(c, item),
            style: style(14, color: c.p.onSurfaceVariant),
          ),
          for (int i = 0; i < 4; i++) ...[
            gap16,
            Row(
              children: [
                Text('ABCD'[i], style: style(14, weight: 700)),
                space12,
                Expanded(
                  child: MathCopy(question.choice(i, c.en), style: style(15)),
                ),
                space8,
                if (i == question.correct) ...[
                  MotionIcon(
                    Icons.check_circle_outline,
                    color: c.night ? mint : const Color(0xff00765c),
                    size: 18,
                    semanticLabel: c.t('Jawapan betul', 'Correct answer'),
                  ),
                  space8,
                ],
                Text(
                  c.t(
                    '${item.picks[i]} kali',
                    '${item.picks[i]} ${item.picks[i] == 1 ? "time" : "times"}',
                  ),
                  style: style(14, weight: 660),
                ),
              ],
            ),
            gap8,
            _DataBar(
              value: item.picks[i] / item.total,
              color: i == question.correct
                  ? (c.night ? mint : const Color(0xff00765c))
                  : c.p.error,
            ),
          ],
          gap24,
          Text(
            c.t(
              'Jawapan betul · ${"ABCD"[question.correct]}',
              'Correct answer · ${"ABCD"[question.correct]}',
            ),
            style: style(15, weight: 700),
          ),
          gap12,
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                c.t('Semak jalan kerja', 'Review solution'),
                style: style(15, weight: 650),
              ),
              children: [
                WorkedSolution(
                  steps: question.steps,
                  answer: question.choice(question.correct, c.en),
                  good: null,
                  review: true,
                ),
              ],
            ),
          ),
          gap12,
          FilledButton.icon(
            key: const Key('retry-mistake'),
            icon: const MotionIcon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => retry = true);
              widget.onRetry();
            },
            label: Text(c.t('Cuba soalan ini lagi', 'Try this question again')),
          ),
        ],
      ],
    );
  }
}

String _itemLabel(BuildContext c, QuestionStats item) {
  final n = item.index + 1;
  return item.isQuiz
      ? c.t('Kuiz $n', 'Quiz $n')
      : c.t('Latihan $n', 'Practice $n');
}

String _errorSummary(BuildContext c, Accuracy data) => c.t(
  '${data.errors} salah daripada ${data.total} cubaan',
  '${data.errors} incorrect out of ${data.total} ${data.total == 1 ? "attempt" : "attempts"}',
);

class _MistakeExplorer extends StatefulWidget {
  const _MistakeExplorer({super.key, required this.report});
  final StudyReport report;
  @override
  State<_MistakeExplorer> createState() => _MistakeExplorerState();
}

class _MistakeExplorerState extends State<_MistakeExplorer> {
  bool byRate = false, expanded = false;
  StudySkill? selected;
  QuestionStats? detail;
  final focusKey = GlobalKey();

  void reveal(BuildContext? Function() target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor = target();
      if (anchor == null) return;
      Scrollable.ensureVisible(
        anchor,
        alignment: .06,
        duration: AppMotion.duration(
          context,
          const Duration(milliseconds: 260),
        ),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void open(QuestionStats? item) {
    setState(() => detail = item);
    reveal(() => context);
  }

  @override
  Widget build(BuildContext c) {
    if (detail case final item?) {
      return _QuestionBreakdown(
        item: item,
        onBack: () => open(null),
        onRetry: () => reveal(() => context),
      );
    }
    final rows = widget.report.mistakes(byRate: byRate);
    final visible = expanded ? rows : rows.take(4);
    final active = visible.firstWhere(
      (s) => s.skill == selected,
      orElse: () => rows.first,
    );
    final wide = MediaQuery.sizeOf(c).width >= 820 * c.scale;
    final chart = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in visible)
          _ErrorBar(
            key: Key('skill-${row.skill.name}'),
            row: row,
            fraction: byRate ? row.errorRate! : row.errors / rows.first.errors,
            byRate: byRate,
            active: row == active,
            onTap: () {
              setState(() => selected = row.skill);
              if (!wide) reveal(() => focusKey.currentContext);
            },
          ),
        if (rows.length > 4)
          TextButton.icon(
            onPressed: () => setState(() {
              expanded = !expanded;
              if (!expanded && !rows.take(4).contains(active)) selected = null;
            }),
            icon: MotionIcon(expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(
              expanded
                  ? c.t('Tunjukkan kurang', 'Show less')
                  : c.t(
                      'Semua kemahiran (${rows.length})',
                      'All skills (${rows.length})',
                    ),
            ),
          ),
      ],
    );
    final focus = _SkillFocus(key: focusKey, stats: active, onOpen: open);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          spacing: 12,
          children: [
            Text(
              c.t('Kesilapan mengikut kemahiran', 'Mistakes by skill'),
              style: style(18, weight: 720),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final rate in [false, true])
                  ChoiceChip(
                    key: Key(rate ? 'order-rate' : 'order-count'),
                    label: Text(
                      rate
                          ? c.t('Kadar salah', 'Error rate')
                          : c.t('Bilangan salah', 'Error count'),
                    ),
                    selected: rate == byRate,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      byRate = rate;
                      selected = null;
                    }),
                  ).withIconMotion(),
              ],
            ),
          ],
        ),
        gap8,
        Text(
          byRate
              ? c.t(
                  'Kadar salah ialah peratus jawapan salah bagi setiap kemahiran. Pilih bar untuk semak soalan.',
                  'Error rate is the percentage of incorrect answers for each skill. Select a bar to review questions.',
                )
              : c.t(
                  'Bar terpanjang menunjukkan kesilapan terbanyak. Pilih bar untuk semak soalan.',
                  'The longest bar shows the most mistakes. Select a bar to review questions.',
                ),
          style: style(14, color: c.p.onSurfaceVariant, height: 1.45),
        ),
        gap16,
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: chart),
              const SizedBox(width: 20),
              Expanded(child: focus),
            ],
          )
        else ...[
          chart,
          gap16,
          focus,
        ],
      ],
    );
  }
}

class _ErrorBar extends StatelessWidget {
  const _ErrorBar({
    super.key,
    required this.row,
    required this.fraction,
    required this.byRate,
    required this.active,
    required this.onTap,
  });
  final SkillStats row;
  final double fraction;
  final bool byRate, active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext c) {
    final label = c.tr(row.skill.label);
    final percent =
        '${(row.errorRate! * 100).toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')}%';
    final color = active ? c.p.primary : c.p.onSurfaceVariant;
    final radius = BorderRadius.circular(13);
    return Semantics(
      button: true,
      selected: active,
      excludeSemantics: true,
      onTap: onTap,
      label: '$label, ${_errorSummary(c, row)}, $percent',
      child: Material(
        color: active ? c.p.primaryContainer : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: style(14, weight: active ? 700 : 590),
                      ),
                    ),
                    space8,
                    Text(
                      byRate ? percent : '${row.errors}',
                      style: style(15, weight: 740, color: color),
                    ),
                    const SizedBox(width: 4),
                    MotionIcon(Icons.chevron_right_rounded, size: 17, color: color),
                  ],
                ),
                gap8,
                _DataBar(value: fraction, color: color),
              ],
            ),
          ),
        ).withIconMotion(),
      ),
    );
  }
}

class _DataBar extends StatelessWidget {
  const _DataBar({required this.value, required this.color});
  final double value;
  final Color color;
  @override
  Widget build(BuildContext c) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: AppMotion.duration(c, const Duration(milliseconds: 380)),
    curve: Curves.easeOutCubic,
    builder: (c, v, _) => LinearProgressIndicator(
      value: v,
      minHeight: 9,
      borderRadius: BorderRadius.circular(8),
      color: color,
      backgroundColor: c.p.onSurface.withValues(alpha: .09),
      stopIndicatorRadius: 0,
      trackGap: 0,
    ),
  );
}

class _SkillFocus extends StatelessWidget {
  const _SkillFocus({super.key, required this.stats, required this.onOpen});
  final SkillStats stats;
  final ValueChanged<QuestionStats> onOpen;
  @override
  Widget build(BuildContext c) {
    final skill = stats.skill;
    final module = '13.${skill.unit + 1}';
    final wrong = stats.questions.where((q) => q.errors > 0).toList()
      ..sort((a, b) {
        final count = b.errors.compareTo(a.errors);
        if (count != 0) return count;
        if (a.isQuiz != b.isQuiz) return a.isQuiz ? 1 : -1;
        return a.index.compareTo(b.index);
      });
    return Material(
      color: c.p.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.p.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                MotionIcon(
                  Icons.tips_and_updates_outlined,
                  color: c.p.primary,
                  size: 19,
                ),
                space8,
                Expanded(
                  child: Text(
                    c.t('Fokus ulang kaji · $module', 'Review focus · $module'),
                    style: style(13, weight: 700, color: c.p.primary),
                  ),
                ),
              ],
            ),
            gap8,
            Text(c.tr(skill.label), style: style(17, weight: 720)),
            const SizedBox(height: 4),
            Text(_errorSummary(c, stats), style: style(14, weight: 610)),
            gap8,
            Text(
              c.tr(skill.tip),
              style: style(14, height: 1.5, color: c.p.onSurfaceVariant),
            ),
            if (stats.total == 1) ...[
              gap8,
              Text(
                c.t(
                  'Baru satu cubaan. Cuba lagi untuk menilai kemahiran ini.',
                  'Only one attempt so far. Try again to check this skill.',
                ),
                style: style(13, color: c.p.onSurfaceVariant),
              ),
            ],
            gap12,
            for (final item in wrong) ...[
              const Divider(),
              InkWell(
                key: Key(
                  'inspect-${item.isQuiz ? "quiz" : "practice"}-${item.index}',
                ),
                onTap: () => onOpen(item),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_itemLabel(c, item)}  ·  ${c.t("${item.errors} salah", "${item.errors} incorrect")}',
                              style: style(13, weight: 700, color: c.p.primary),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              c.tr(item.question.prompt),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: style(14),
                            ),
                          ],
                        ),
                      ),
                      const MotionIcon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ).withIconMotion(),
            ],
            gap8,
            FilledButton.tonalIcon(
              key: const Key('review-suggestion'),
              onPressed: () => c.lesson(skill.unit),
              icon: const MotionIcon(Icons.menu_book_outlined, size: 18),
              label: Text(c.t('Ulang kaji $module', 'Review $module')),
            ),
          ],
        ),
      ),
    );
  }
}
