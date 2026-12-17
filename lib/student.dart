part of 'main.dart';

const _avatars = [
  (Icons.view_in_ar_rounded, 0xff2558cb, 0xff13347e, ('Kiub', 'Cube')),
  (
    Icons.change_history_rounded,
    0xff078985,
    0xff064d5d,
    ('Segi tiga', 'Triangle'),
  ),
  (Icons.hub_outlined, 0xff835de7, 0xff44289e, ('Rangkaian', 'Network')),
  (Icons.donut_large_rounded, 0xffd95b30, 0xff98342b, ('Gelang', 'Ring')),
  (Icons.auto_graph_rounded, 0xff2479ad, 0xff0b435c, ('Graf', 'Graph')),
  (Icons.hexagon_outlined, 0xffae4681, 0xff702f73, ('Heksagon', 'Hexagon')),
];

class StudentAvatar extends StatelessWidget {
  const StudentAvatar({super.key, required this.avatar, this.size = 52});
  final int avatar;
  final double size;
  @override
  Widget build(BuildContext c) {
    final item = _avatars[avatar];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(item.$2), Color(item.$3)],
        ),
        borderRadius: BorderRadius.circular(size * .32),
      ),
      alignment: Alignment.center,
      child: MotionIcon(item.$1, size: size * .57, color: Colors.white),
    );
  }
}

Future<void> _editStudentProfile(BuildContext c) async {
  final store = c.state;
  final original = store.activity;
  final result = await showDialog<StudentProfile>(
    context: c,
    builder: (_) =>
        _ProfileEditor(value: store.profile, guest: store.owner == null),
  );
  if (result != null && c.mounted && store.activity == original) {
    store.saveProfile(result);
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard();
  @override
  Widget build(BuildContext c) {
    final store = c.state, value = store.profile;
    final guest = store.owner == null;
    final action = value == null
        ? c.t('Cipta profil', 'Create profile')
        : c.t('Edit profil', 'Edit profile');
    final status = guest
        ? c.t('Tetamu', 'Guest')
        : c.t('Akaun saya', 'My account');
    return Paper(
      padding: 0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('edit-profile'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => _editStudentProfile(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                StudentAvatar(avatar: value?.avatar ?? 0),
                space12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value?.displayName ??
                            c.t('Profil murid', 'Student profile'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: style(18, weight: 710),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        value == null
                            ? (guest
                                  ? c.t(
                                      'Tetamu di pelayar ini',
                                      'Guest in this browser',
                                    )
                                  : c.t(
                                      'Nama, tingkatan dan avatar',
                                      'Name, form and avatar',
                                    ))
                            : c.t(
                                'Tingkatan ${value.schoolForm}  ·  $status',
                                'Form ${value.schoolForm}  ·  $status',
                              ),
                        style: style(14, color: c.p.onSurfaceVariant),
                      ),
                      const _ProfileMilestones(),
                    ],
                  ),
                ),
                space8,
                Tooltip(
                  message: action,
                  child: MotionIcon(
                    value == null
                        ? Icons.person_add_alt_1_rounded
                        : Icons.edit_outlined,
                    color: c.p.primary,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ).withIconMotion(),
      ),
    );
  }
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({required this.value, required this.guest});
  final StudentProfile? value;
  final bool guest;
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  late final name = TextEditingController(text: widget.value?.displayName);
  late int form = widget.value?.schoolForm ?? 2,
      avatar = widget.value?.avatar ?? 0;
  bool invalid = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void save() {
    if (!StudentProfile.validName(name.text)) {
      setState(() => invalid = true);
      return;
    }
    Navigator.of(context).pop(
      StudentProfile(displayName: name.text, schoolForm: form, avatar: avatar),
    );
  }

  @override
  Widget build(BuildContext c) => Dialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    backgroundColor: c.p.surface,
    surfaceTintColor: Colors.transparent,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 434),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.t('Profil murid', 'Student profile'),
                    style: style(23, weight: 720),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(c),
                  icon: const MotionIcon(Icons.close_rounded),
                  tooltip: c.t('Batal', 'Cancel'),
                ).withIconMotion(),
              ],
            ),
            gap16,
            TextField(
              key: const Key('display-name'),
              controller: name,
              maxLength: 32,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              onChanged: (_) {
                if (invalid) setState(() => invalid = false);
              },
              decoration: InputDecoration(
                labelText: c.t('Nama paparan', 'Display name'),
                hintText: c.t('Gunakan nama panggilan', 'Use a nickname'),
                errorText: invalid
                    ? c.t('Masukkan nama yang sah.', 'Enter a valid name.')
                    : null,
              ),
            ),
            gap8,
            DropdownButtonFormField<int>(
              key: const Key('school-form'),
              icon: const MotionIcon(Icons.expand_more_rounded),
              initialValue: form,
              decoration: InputDecoration(
                labelText: c.t('Tingkatan', 'School form'),
              ),
              items: [
                for (int n = 1; n <= 5; n++)
                  DropdownMenuItem(
                    value: n,
                    child: Text(c.t('Tingkatan $n', 'Form $n')),
                  ),
              ],
              onChanged: (n) {
                if (n != null) setState(() => form = n);
              },
            ).withIconMotion(),
            if (form != 2) ...[
              gap8,
              Text(
                c.t(
                  'Modul tersedia untuk Tingkatan 2, Bab 13.',
                  'Lessons cover Form 2, Chapter 13.',
                ),
                style: style(14, color: c.p.onSurfaceVariant),
              ),
            ],
            gap16,
            Text(
              c.t('Pilih avatar', 'Choose an avatar'),
              style: style(15, weight: 660),
            ),
            gap8,
            LayoutBuilder(
              builder: (context, bounds) {
                final single = bounds.maxWidth >= 310;
                final size = single
                    ? math.min(46.0, (bounds.maxWidth - 22) / 6 - 10)
                    : 46.0;
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: single
                      ? 4
                      : math.max(4.0, (bounds.maxWidth - 170) / 2),
                  runSpacing: 8,
                  children: [
                    for (final (i, entry) in _avatars.indexed)
                      Semantics(
                        button: true,
                        selected: avatar == i,
                        label: c.tr(entry.$4),
                        child: Tooltip(
                          message: c.tr(entry.$4),
                          excludeFromSemantics: true,
                          child: InkWell(
                            key: Key('avatar-$i'),
                            onTap: () => setState(() => avatar = i),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: AppMotion.duration(
                                c,
                                const Duration(milliseconds: 180),
                              ),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  width: 2,
                                  color: avatar == i
                                      ? c.p.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  StudentAvatar(avatar: i, size: size),
                                  if (avatar == i)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: c.p.surface,
                                        ),
                                        child: MotionIcon(
                                          Icons.check_circle,
                                          size: 18,
                                          color: c.p.primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ).withIconMotion(selected: avatar == i),
                        ),
                      ),
                  ],
                );
              },
            ),
            gap16,
            Text(
              widget.guest
                  ? c.t(
                      'Profil tetamu disimpan dalam pelayar ini sahaja.',
                      'Your guest profile stays in this browser.',
                    )
                  : c.t(
                      'Profil ini hanya boleh dilihat oleh anda.',
                      'Only you can view this profile.',
                    ),
              style: style(14, color: c.p.onSurfaceVariant, height: 1.5),
            ),
            gap16,
            FilledButton(
              key: const Key('save-profile'),
              onPressed: save,
              child: Text(c.t('Simpan profil', 'Save profile')),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LearningAnalytics extends StatefulWidget {
  const _LearningAnalytics();
  @override
  State<_LearningAnalytics> createState() => _LearningAnalyticsState();
}

class _LearningAnalyticsState extends State<_LearningAnalytics> {
  AnswerSource source = AnswerSource.all;
  @override
  Widget build(BuildContext c) {
    final report = StudyReport(
      c.state.activity,
      c.state.questions ?? bank,
      source: source,
    );
    final accuracy = report.overall;
    final tried = report.questionsTried.length;
    final quizOnly = source == AnswerSource.quizOnly;
    final practiceOnly = source == AnswerSource.practiceOnly;
    final labels = [
      c.t('Semua', 'All'),
      c.t('Latihan', 'Practice'),
      c.t('Kuiz', 'Quiz'),
    ];
    const choices = [
      AnswerSource.all,
      AnswerSource.practiceOnly,
      AnswerSource.quizOnly,
    ];
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            c.t('Analisis pembelajaran', 'Learning analytics'),
            style: style(20, weight: 720),
          ),
          gap12,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, item) in choices.indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('source-${item.name}'),
                      label: Text(labels[i]),
                      selected: source == item,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => source = item),
                    ).withIconMotion(),
                  ),
              ],
            ),
          ),
          gap16,
          if (accuracy.total == 0) ...[
            Text(
              quizOnly
                  ? c.t(
                      'Selesaikan kuiz untuk melihat ketepatan mengikut topik.',
                      'Finish a quiz to see your accuracy by topic.',
                    )
                  : c.t(
                      'Jawab soalan latihan untuk melihat graf kesilapan, soalan yang kerap salah dan cadangan ulang kaji.',
                      'Practise to see a graph of your mistakes, questions you missed and what to review.',
                    ),
              style: style(15, height: 1.5, color: c.p.onSurfaceVariant),
            ),
            gap16,
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => c.go(quizOnly ? '/quiz' : '/bank'),
                icon: const MotionIcon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  quizOnly
                      ? c.t('Buka kuiz', 'Open quiz')
                      : c.t('Buka bank soalan', 'Open question bank'),
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                _AccuracyDial(accuracy: accuracy),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.t(
                          '${accuracy.correct} daripada ${accuracy.total} betul',
                          '${accuracy.correct} of ${accuracy.total} correct',
                        ),
                        key: const Key('analytics-total'),
                        style: style(18, weight: 710),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          c.t(
                            '${accuracy.errors} salah',
                            '${accuracy.errors} incorrect',
                          ),
                          if (!quizOnly)
                            c.t(
                              '$tried/24 soalan dicuba',
                              '$tried/24 practice questions tried',
                            ),
                          if (!practiceOnly)
                            c.t(
                              '${report.quizzes} kuiz lengkap',
                              report.quizzes == 1
                                  ? '1 completed quiz'
                                  : '${report.quizzes} completed quizzes',
                            ),
                        ].join('  ·  '),
                        style: style(
                          14,
                          height: 1.5,
                          color: c.p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (accuracy.errors > 0) ...[
              gap24,
              const Divider(),
              gap16,
              _MistakeExplorer(key: ValueKey(source), report: report),
              gap24,
              const Divider(),
            ],
            gap24,
            Text(
              c.t('Ketepatan mengikut topik', 'Accuracy by topic'),
              style: style(16, weight: 680),
            ),
            for (final (i, data) in report.byUnit.indexed) ...[
              gap16,
              _AccuracyBar(
                key: Key('topic-$i'),
                label: '13.${i + 1}  ${c.tr(units[i].title)}',
                data: data,
              ),
            ],
            if (practiceOnly) ...[
              gap24,
              Text(
                c.t('Mengikut aras latihan', 'By difficulty'),
                style: style(16, weight: 680),
              ),
              for (final (i, data) in report.byLevel.indexed) ...[
                gap12,
                _AccuracyBar(label: c.tr(_levels[i]), data: data),
              ],
            ],
            gap16,
            Text(
              quizOnly
                  ? c.t(
                      'Hanya kuiz lengkap dikira.',
                      'Only completed quizzes count.',
                    )
                  : practiceOnly
                  ? c.t(
                      'Setiap jawapan latihan dikira, termasuk cubaan semula.',
                      'Every practice answer counts, including retries.',
                    )
                  : c.t(
                      'Termasuk kuiz lengkap dan setiap cubaan latihan.',
                      'Includes completed quizzes and every practice attempt.',
                    ),
              style: style(13, color: c.p.onSurfaceVariant, height: 1.45),
            ),
            if (accuracy.errors == 0) ...[
              gap16,
              Note(
                c.t(
                  'Semua jawapan yang direkodkan untuk pilihan ini betul.',
                  'All recorded answers in this view are correct.',
                ),
                good: true,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _AccuracyDial extends StatelessWidget {
  const _AccuracyDial({required this.accuracy});
  final Accuracy accuracy;
  @override
  Widget build(BuildContext c) {
    final rate = accuracy.rate!;
    return Semantics(
      label: c.t(
        'Ketepatan ${(rate * 100).round()}%',
        'Accuracy ${(rate * 100).round()}%',
      ),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 78,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(5),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: rate),
                duration: AppMotion.duration(
                  c,
                  const Duration(milliseconds: 610),
                ),
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: c.p.primaryContainer,
                  color: c.p.primary,
                ),
              ),
            ),
            Center(
              child: FittedBox(
                child: Text(
                  '${(rate * 100).round()}%',
                  textScaler: TextScaler.noScaling,
                  style: style(19, weight: 740),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccuracyBar extends StatelessWidget {
  const _AccuracyBar({super.key, required this.label, required this.data});
  final String label;
  final Accuracy data;
  @override
  Widget build(BuildContext c) {
    final rate = data.rate;
    final text = rate == null
        ? c.t('Belum dicuba', 'Not attempted')
        : '${data.correct}/${data.total}  ·  ${(rate * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (_, bounds) {
            final title = Text(label, style: style(14, weight: 600));
            final value = Text(
              text,
              style: style(
                13,
                weight: 620,
                color: rate == null ? c.p.onSurfaceVariant : c.p.primary,
              ),
            );
            return bounds.maxWidth / c.scale < 360
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 3), value],
                  )
                : Row(
                    children: [
                      Expanded(child: title),
                      space8,
                      value,
                    ],
                  );
          },
        ),
        gap8,
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: ColoredBox(
            color: c.p.onSurface.withValues(alpha: .08),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: rate ?? 0),
              duration: AppMotion.duration(
                c,
                const Duration(milliseconds: 470),
              ),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: c.p.primary,
                      borderRadius: BorderRadius.circular(7),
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
}
