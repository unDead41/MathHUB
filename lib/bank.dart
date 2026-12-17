part of 'main.dart';

class PracticeSwitch extends StatelessWidget {
  const PracticeSwitch({super.key, required this.bank});
  final bool bank;
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.centerLeft,
    child: _SlideArea(
      onStep: (delta) {
        if (delta > 0 && !bank) c.go('/bank');
        if (delta < 0 && bank) c.go('/quiz');
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 410),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: c.p.surface,
          border: Border.all(color: c.p.outline),
          boxShadow: _depth(c),
          borderRadius: BorderRadius.circular(15),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, label) in [
                c.t('Kuiz bab', 'Chapter quiz'),
                c.t('Bank soalan', 'Question bank'),
              ].indexed)
                Expanded(
                  child: Semantics(
                    selected: bank == (i == 1),
                    button: true,
                    child: Material(
                      color: bank == (i == 1)
                          ? c.p.primary
                          : Colors.transparent,
                      elevation: bank == (i == 1) ? 1 : 0,
                      shadowColor: navy.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => c.go(i == 1 ? '/bank' : '/quiz'),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 42),
                          alignment: Alignment.center,
                          child: Builder(
                            builder: (c) {
                              final active = bank == (i == 1);
                              final color = active
                                  ? c.p.onPrimary
                                  : c.p.onSurfaceVariant;
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (MediaQuery.sizeOf(c).width >=
                                      355 * c.scale) ...[
                                    _HubIcon(
                                      i == 0 ? 3 : 0,
                                      color,
                                      size: 18,
                                      active: active,
                                    ),
                                    space8,
                                  ],
                                  Flexible(
                                    child: Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: style(
                                        14,
                                        weight: active ? 680 : 560,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ).withIconMotion(selected: bank == (i == 1)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SlideArea extends StatefulWidget {
  const _SlideArea({required this.onStep, required this.child, super.key});
  final ValueChanged<int> onStep;
  final Widget child;
  @override
  State<_SlideArea> createState() => _SlideAreaState();
}

class _SlideAreaState extends State<_SlideArea> {
  double distance = 0;
  @override
  Widget build(BuildContext c) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: (_) => distance = 0,
    onHorizontalDragUpdate: (e) => distance += e.delta.dx,
    onHorizontalDragEnd: (e) {
      final velocity = e.primaryVelocity ?? 0;
      if (distance.abs() >= 42 || velocity.abs() > 320) {
        widget.onStep(
          (velocity.abs() > 320 ? velocity : distance) < 0 ? 1 : -1,
        );
      }
    },
    child: widget.child,
  );
}

class BankPage extends StatefulWidget {
  const BankPage({super.key});
  @override
  State<BankPage> createState() => _BankPageState();
}

class _BankPageState extends State<BankPage>
    with SingleTickerProviderStateMixin {
  late final tabs = TabController(
    length: 5,
    vsync: this,
    animationDuration: const Duration(milliseconds: 240),
  );
  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  int module = -1, level = -1;
  void slide(int delta) {
    final target = (module + delta).clamp(-1, 3);
    tabs.animateTo(
      target + 1,
      duration: AppMotion.duration(context, const Duration(milliseconds: 240)),
      curve: Curves.easeOutCubic,
    );
    setState(() => module = target);
  }

  final answers = <int, int>{};
  int? item;
  Activity? _learner;
  List<Question>? _activeBank;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.state;
    if (_learner == store.activity) return;
    _learner = store.activity;
    answers.clear();
    item = null;
    unawaited(store.loadBank(bank));
  }

  @override
  Widget build(BuildContext c) {
    final levels = _levels.map(c.tr).toList();
    final questions = c.state.questions ?? bank;
    final filtered = [
      for (int i = 0; i < questions.length; i++)
        if ((module < 0 || i ~/ 6 == module) &&
            (level < 0 || (i % 6) ~/ 2 == level))
          i,
    ];
    final index = item;
    if (index != null) {
      final position = filtered.indexOf(index);
      return PageBody(
        scrollKey: index,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => item = null),
              icon: const MotionIcon(Icons.arrow_back_rounded),
              label: Text(c.t('Bank soalan', 'Question bank')),
            ),
          ),
          gap12,
          _ModuleHeading(
            index: index ~/ 6,
            subtitle:
                '${levels[index % 6 ~/ 2]}   •   ${position + 1} / ${filtered.length}',
          ),
          Paper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnswerPanel(
                  question: (_activeBank ?? questions)[index],
                  selected: answers[index],
                  hintIndex: index,
                  onPick: (value) {
                    if (answers.containsKey(index)) return;
                    setState(() => answers[index] = value);
                    c.state.recordPractice(index, value);
                  },
                ),
                if (answers.containsKey(index))
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('bank-chat'),
                      onPressed: () => _openChat(
                        c,
                        question: index,
                        catalog: _activeBank ?? questions,
                      ),
                      icon: const MotionIcon(Icons.forum_outlined, size: 18),
                      label: Text(c.t('Tanya Emberlyn', 'Ask Emberlyn')),
                    ),
                  ),
                gap16,
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    if (answers.containsKey(index))
                      OutlinedButton(
                        onPressed: () => setState(() => answers.remove(index)),
                        child: Text(c.t('Cuba lagi', 'Retry')),
                      ),
                    nextButton(
                      position + 1 == filtered.length
                          ? c.t('Kembali ke bank', 'Back to bank')
                          : c.t('Seterusnya', 'Next'),
                      () => setState(
                        () => item = position + 1 == filtered.length
                            ? null
                            : filtered[position + 1],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }
    return PageBody(
      width: 950,
      children: [
        const PracticeSwitch(bank: true),
        gap24,
        _PracticeHeader(
          'bank',
          c.t('Bank soalan', 'Question bank'),
          c.t(
            'Jawab mana-mana daripada 24 soalan untuk melihat jalan kerja langkah demi langkah. Latihan ini tidak mempengaruhi markah kuiz.',
            'Answer any of the 24 questions to see its step-by-step solution. Practice does not affect your quiz score.',
          ),
          level: level < 0 ? 1 : level,
        ),
        gap16,
        Row(
          children: [
            Expanded(
              child: Text(
                c.t('Aras latihan', 'Practice level'),
                style: style(20, weight: 680),
              ),
            ),
            TextButton(
              onPressed: level < 0 ? null : () => setState(() => level = -1),
              child: Text(c.t('Semua aras', 'All levels')),
            ),
          ],
        ),
        gap8,
        _Levels(
          selected: level,
          onSelect: (i) => setState(() => level = i == level ? -1 : i),
        ),
        gap16,
        _SlideArea(
          onStep: slide,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(c).copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
              scrollbars: false,
            ),
            child: Material(
              color: Colors.transparent,
              child: TabBar(
                key: const Key('module-tabs'),
                controller: tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                onTap: (i) => setState(() => module = i - 1),
                dividerHeight: 0,
                dividerColor: Colors.transparent,
                labelColor: c.p.onPrimary,
                unselectedLabelColor: c.p.onSurfaceVariant,
                labelStyle: style(14, weight: 690),
                unselectedLabelStyle: style(14, weight: 550),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                indicatorSize: TabBarIndicatorSize.label,
                indicatorAnimation: TabIndicatorAnimation.elastic,
                indicator: BoxDecoration(
                  color: module < 0 ? c.p.primary : _unitAccent(c, module),
                  borderRadius: BorderRadius.circular(13),
                ),
                splashBorderRadius: BorderRadius.circular(13),
                tabs: [
                  for (int i = -1; i < 4; i++)
                    Tab(
                      key: Key('module-tab-$i'),
                      height: math.max(44, 29 * c.scale + 14),
                      child: AppInteractiveMotion(
                        entrance: null,
                        selected: i == module,
                        accent: c.p.onPrimary,
                        hoverOffset: const Offset(0, -.05),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                              side: BorderSide(
                                color: i == module
                                    ? Colors.transparent
                                    : c.p.outline,
                              ),
                            ),
                          ),
                          child: Text(
                            i < 0
                                ? c.t('Semua modul', 'All modules')
                                : '13.${i + 1}',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        gap16,
        Text(
          c.t('${filtered.length} soalan', '${filtered.length} questions'),
          style: style(14, color: c.p.onSurfaceVariant, weight: 620),
        ),
        gap12,
        _SlideArea(
          key: const Key('question-list'),
          onStep: slide,
          child: _Reveal(
            key: ValueKey((module, level)),
            child: Material(
              color: c.p.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: c.p.outline),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final i in filtered) ...[
                    if (i != filtered.first)
                      const Divider(indent: 18, endIndent: 18),
                    ListTile(
                      leading: MediaQuery.sizeOf(c).width < 550 * c.scale
                          ? null
                          : _SymbolBadge(
                              Icons.description_outlined,
                              color: _unitAccent(c, i ~/ 6),
                            ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      onTap: () => setState(() {
                        _activeBank = questions;
                        item = i;
                      }),
                      title: Text(
                        '13.${i ~/ 6 + 1}    /    ${levels[i % 6 ~/ 2]}',
                        style: style(
                          13,
                          weight: 670,
                          color: _unitAccent(c, i ~/ 6),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          c.tr(questions[i].prompt),
                          style: style(15, weight: 510, color: c.p.onSurface),
                        ),
                      ),
                      trailing: answers[i] == null
                          ? const MotionIcon(Icons.chevron_right_rounded)
                          : MotionIcon(
                              answers[i] == questions[i].correct
                                  ? Icons.check_circle_outline
                                  : Icons.replay_rounded,
                            ),
                    ).withIconMotion(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const bank = [
  Question(
    (
      'Syiling dilambung 20 kali dan gambar muncul 9 kali. Berapakah kebarangkalian eksperimen mendapat gambar?',
      'A coin shows heads 9 times in 20 tosses. Find the experimental probability of heads.',
    ),
    ['0.45', '0.55', '0.9', '0.2'],
    0,
    [
      WorkStep.experimental,
      WorkStep(
        'Peristiwa A ialah mendapat gambar. Daripada 20 lambungan, 9 menunjukkan gambar.',
        'Event A means getting heads. Of the 20 tosses, 9 show heads.',
      ),
      WorkStep.frequency(9, 20),
      WorkStep(
        'Untuk mendapat penyebut 100, darabkan pengangka dan penyebut dengan 5.',
        'To get a denominator of 100, multiply the numerator and denominator by 5.',
        '(9 × 5) / (20 × 5) = 45/100',
        r'\frac{9\times 5}{20\times 5}=\frac{45}{100}',
      ),
      WorkStep(
        'Tulis 45 perseratus sebagai perpuluhan.',
        'Write 45 hundredths as a decimal.',
        '45/100 = 0.45',
      ),
    ],
    hint: (
      'Tentukan kekerapan gambar dan jumlah lambungan. Letakkan kekerapan sebagai pengangka, kemudian tukar pecahan kepada perpuluhan.',
      'Use the heads count as the numerator and all tosses as the denominator. Convert the fraction to a decimal.',
    ),
  ),
  Question(
    (
      'Sebuah pemutar berhenti pada merah 7 kali, biru 9 kali dan hijau 4 kali. Berapa jumlah cubaan?',
      'A spinner stops on red 7 times, blue 9 times and green 4 times. How many trials were there?',
    ),
    ['16', '11', '20', '24'],
    2,
    [
      WorkStep(
        'Setiap putaran memberikan satu warna. Jumlah cubaan (N) ialah hasil tambah kekerapan merah (f₁), biru (f₂) dan hijau (f₃).',
        'Each spin gives one colour. The total number of trials (N) is the sum of the counts for red (f₁), blue (f₂) and green (f₃).',
        'N = f₁ + f₂ + f₃',
        r"N=f_1+f_2+f_3",
      ),
      WorkStep(
        'Masukkan kekerapan merah, biru dan hijau.',
        'Substitute the red, blue and green counts.',
        'N = 7 + 9 + 4',
      ),
      WorkStep(
        'Jumlahkan merah dan biru dahulu.',
        'Add red and blue first.',
        '7 + 9 = 16',
      ),
      WorkStep(
        'Tambah 4 putaran hijau.',
        'Add the 4 green spins.',
        '16 + 4 = 20',
      ),
    ],
    hint: (
      'Setiap putaran menghasilkan satu warna. Apakah operasi yang menggabungkan kekerapan semua warna?',
      'Each spin gives a single colour. Which operation combines the counts of all colours?',
    ),
  ),
  Question(
    (
      'Dalam 80 cubaan, kebarangkalian eksperimen bagi peristiwa A ialah 0.35. Berapa kali A berlaku?',
      'In 80 trials, the experimental probability of event A is 0.35. How many times did A occur?',
    ),
    ['35', '28', '52', '18'],
    1,
    [
      WorkStep.experimental,
      WorkStep(
        'Darab kedua-dua belah dengan N untuk mencari kekerapan.',
        'Multiply both sides by N to find the event count.',
        'f(A) = P(A) × N',
      ),
      WorkStep(
        'Masukkan P(A) = 0.35 dan N = 80.',
        'Substitute P(A) = 0.35 and N = 80.',
        'f(A) = 0.35 × 80',
      ),
      WorkStep(
        'Tulis 0.35 sebagai 35 perseratus dan darabkan 35 dengan 80.',
        'Write 0.35 as 35 hundredths and multiply 35 by 80.',
        '0.35 × 80 = (35 × 80) / 100 = 2800/100',
        r'0.35\times80=\frac{35\times80}{100}=\frac{2800}{100}',
      ),
      WorkStep(
        'Bahagikan dengan 100 untuk mendapatkan bilangan kali A berlaku.',
        'Divide by 100 to find how many times A occurred.',
        '2800 ÷ 100 = 28',
      ),
    ],
    hint: (
      'Bayangkan kebarangkalian itu sebagai sebahagian daripada jumlah cubaan. Gunakan darab untuk mencari kekerapan.',
      'Think of the probability as a portion of the trials. Use multiplication to recover the frequency.',
    ),
  ),
  Question(
    (
      'Syiling menunjukkan gambar 12 kali dalam 25 lambungan pertama dan 15 kali dalam 25 lambungan berikutnya. Berapakah kebarangkalian eksperimen mendapat gambar bagi semua lambungan?',
      'A coin shows heads 12 times in the first 25 tosses and 15 times in the next 25. What is the experimental probability of heads across all the tosses?',
    ),
    ['0.48', '0.60', '0.27', '0.54'],
    3,
    [
      WorkStep.experimental,
      WorkStep(
        'Jumlahkan bilangan gambar bagi kedua-dua kumpulan.',
        'Add the heads counts from both groups.',
        '12 + 15 = 27',
      ),
      WorkStep(
        'Jumlahkan semua lambungan.',
        'Add all the tosses.',
        '25 + 25 = 50',
      ),
      WorkStep.frequency(27, 50),
      WorkStep(
        'Bahagikan jumlah gambar dengan jumlah lambungan.',
        'Divide the total heads by the total tosses.',
        '27 ÷ 50 = 0.54',
      ),
    ],
    hint: (
      'Kumpulkan bilangan gambar daripada kedua-dua kumpulan. Kumpulkan juga jumlah lambungan sebelum membahagi.',
      'Combine the heads counts from both batches. Combine the toss counts separately before dividing.',
    ),
  ),
  Question(
    (
      'Merah muncul 8 kali dalam 10 cubaan, kemudian 12 kali dalam 30 cubaan. Berapakah kebarangkalian eksperimen mendapat merah bagi semua cubaan?',
      'Red occurs 8 times in 10 trials and then 12 times in 30 trials. Find the combined experimental probability of red.',
    ),
    ['0.6', '0.5', '0.4', '0.8'],
    1,
    [
      WorkStep.experimental,
      WorkStep(
        'Jumlahkan bilangan kali merah muncul.',
        'Add the counts for red.',
        '8 + 12 = 20',
      ),
      WorkStep(
        'Jumlahkan cubaan daripada kedua-dua kumpulan.',
        'Add the trials from both groups.',
        '10 + 30 = 40',
      ),
      WorkStep.frequency(20, 40),
      WorkStep(
        'Bahagikan jumlah merah dengan jumlah cubaan.',
        'Divide the total red count by the total trials.',
        '20 ÷ 40 = 0.5',
      ),
    ],
    hint: (
      'Saiz kumpulan berbeza. Jumlahkan bilangan merah dan jumlah cubaan secara berasingan supaya setiap cubaan mempunyai pemberat yang sama.',
      'The batches have different sizes. Pool all red counts and all trials separately so each trial carries the same weight.',
    ),
  ),
  Question(
    (
      'Gambar muncul 42 kali dalam 100 lambungan. Berapa lambungan tambahan paling sedikit diperlukan supaya nisbah gambar menjadi 0.5?',
      'Heads appears 42 times in 100 tosses. What is the fewest extra tosses needed to make the ratio 0.5?',
    ),
    ['8', '10', '16', '20'],
    2,
    [
      WorkStep.experimental,
      WorkStep(
        'Masukkan sasaran 0.5. Separuh lambungan mesti menunjukkan gambar.',
        'Substitute the target of 0.5. Half the tosses must show heads.',
        'f(A) / N = 0.5 = 1/2',
        r"\frac{f(A)}{N}=0.5=\frac{1}{2}",
      ),
      WorkStep(
        'Cari bilangan angka dengan menolak bilangan gambar.',
        'Subtract the heads count to find the tails count.',
        '100 − 42 = 58',
      ),
      WorkStep(
        'Untuk nisbah 0.5, bilangan gambar dan angka mesti sama. Cari beza kedua-duanya.',
        'For a ratio of 0.5, heads and tails must be equal. Find the gap.',
        '58 − 42 = 16',
      ),
      WorkStep(
        'Setiap gambar merapatkan beza sebanyak 1. Jadi, paling sedikit perlu 16 gambar berturut-turut.',
        'Each head closes the gap by 1. The minimum requires 16 heads in a row.',
        '42 + 16 = 58',
      ),
      WorkStep(
        'Jumlahkan lambungan asal dan tambahan.',
        'Add the original and extra tosses.',
        '100 + 16 = 116',
      ),
      WorkStep(
        'Semak nisbah selepas 116 lambungan.',
        'Check the ratio after 116 tosses.',
        '58 ÷ 116 = 0.5',
      ),
    ],
    hint: (
      'Untuk mencapai separuh, bilangan gambar mesti menyamai bilangan angka. Cari jurang antara kedua-dua bilangan sekarang. Hasil manakah yang merapatkan jurang paling cepat?',
      'For half, the counts of heads and tails must match. Find the current gap. Which outcome closes that gap fastest?',
    ),
  ),
  Question(
    (
      'Sebiji dadu adil dilambung sekali. Berapakah bilangan unsur dalam ruang sampel (S)?',
      'A fair die is rolled once. How many elements are in the sample space (S)?',
    ),
    ['2', '4', '6', '12'],
    2,
    [
      WorkStep(
        'Ruang sampel (S) ialah set semua kesudahan yang mungkin. Bilangan unsur dalam set ini ditulis sebagai n(S) atau |S|.',
        'The sample space (S) is the set of all possible outcomes. The number of elements in this set is written as n(S) or |S|.',
        'n(S) = |S|',
        r"n(S)=|S|",
      ),
      WorkStep(
        'Satu lambungan memberikan satu nombor pada muka atas dadu. Senaraikan semua nombor yang boleh muncul.',
        'One roll gives one number on the top face of the die. List every number that can appear.',
        'S = {1, 2, 3, 4, 5, 6}',
      ),
      WorkStep(
        'Setiap nombor yang berbeza menyumbang satu unsur. Bilang setiap nombor sekali.',
        'Each distinct number contributes one element. Count each number once.',
        '1 + 1 + 1 + 1 + 1 + 1 = 6',
      ),
      WorkStep(
        'Jadi, ruang sampel bagi satu lambungan dadu mempunyai 6 unsur.',
        'So the sample space for one roll of the die has 6 elements.',
        'n(S) = 6',
      ),
    ],
    hint: (
      'Bayangkan dadu biasa. Senaraikan label berbeza yang boleh muncul di atas, kemudian bilang setiap label sekali.',
      'Picture a standard die. List the distinct labels that can face up, then count each label once.',
    ),
  ),
  Question(
    (
      'Satu nombor dari 1 hingga 8 dipilih secara rawak. Berapakah kebarangkalian mendapat nombor ganjil?',
      'A number from 1 to 8 is chosen at random. What is the probability of choosing an odd number?',
    ),
    ['1/2', '1/4', '3/8', '5/8'],
    0,
    [
      WorkStep.probability,
      WorkStep(
        'Ada 8 nombor dari 1 hingga 8.',
        'There are 8 numbers from 1 to 8.',
        'n(S) = 8',
      ),
      WorkStep(
        'Peristiwa A ialah mendapat nombor ganjil. Pilih nombor yang berbaki 1 apabila dibahagi dengan 2.',
        'Event A means choosing an odd number. Select the numbers that leave a remainder of 1 when divided by 2.',
        'A = {1, 3, 5, 7}',
      ),
      WorkStep('Bilang unsur dalam A.', 'Count the elements in A.', 'n(A) = 4'),
      WorkStep.ratio(4, 8),
      WorkStep.reduce(4, 8, 4),
    ],
    hint: (
      'Tandakan nombor yang berbaki satu apabila dibahagi dua. Bandingkan bilangannya dengan saiz ruang sampel.',
      'Mark the numbers that leave a remainder of one when divided by two. Compare their count with the sample space size.',
    ),
  ),
  Question(
    (
      'Dua syiling adil dilambung secara bebas. Berapakah kebarangkalian kedua-dua syiling menunjukkan gambar?',
      'Two fair coins are tossed independently. What is the probability that both show heads?',
    ),
    ['1/2', '1/4', '3/4', '1/3'],
    1,
    [
      WorkStep.probability,
      WorkStep.pairs,
      WorkStep(
        'Setiap syiling mempunyai dua muka, iaitu gambar dan angka. Setiap muka syiling pertama boleh dipadankan dengan dua muka syiling kedua.',
        'Each coin has two sides, heads and tails. Each side of the first coin can be paired with either side of the second coin.',
        'n(S) = 2 × 2 = 4',
      ),
      WorkStep(
        'Senaraikan semua pasangan mengikut urutan syiling pertama dan kedua.\n(gambar, gambar), (gambar, angka), (angka, gambar), (angka, angka)',
        'List all pairs in order of the first and second coins.\n(heads, heads), (heads, tails), (tails, heads), (tails, tails)',
      ),
      WorkStep(
        'Peristiwa A ialah mendapat dua gambar. Hanya pasangan (gambar, gambar) memenuhi syarat ini.',
        'Event A means getting two heads. Only the pair (heads, heads) meets this condition.',
        'n(A) = 1',
      ),
      WorkStep.ratio(1, 4),
    ],
    hint: (
      'Lukis cabang bagi syiling pertama. Pada setiap hujung, tambah cabang bagi syiling kedua. Semak laluan yang memenuhi kedua-dua syarat.',
      'Branch out the first coin and then the second coin from each branch. Check which paths meet both conditions.',
    ),
  ),
  Question(
    (
      'Satu nombor dari 1 hingga 18 dipilih secara rawak. Berapakah kebarangkalian mendapat gandaan 4?',
      'A number from 1 to 18 is chosen at random. What is the probability of choosing a multiple of 4?',
    ),
    ['1/4', '1/3', '5/18', '2/9'],
    3,
    [
      WorkStep.probability,
      WorkStep(
        'Terdapat 18 nombor yang boleh dipilih.',
        'There are 18 possible numbers.',
        'n(S) = 18',
      ),
      WorkStep(
        'Tambah 4 setiap kali sehingga 18. Ada 4 gandaan kerana 20 melebihi had.',
        'Count in steps of 4 up to 18. There are 4 multiples because 20 is too high.',
        'A = {4, 8, 12, 16}',
      ),
      WorkStep.ratio(4, 18),
      WorkStep.reduce(4, 18, 2),
    ],
    hint: (
      'Senaraikan gandaan positif bermula dengan nombor yang diberi. Berhenti sebelum melepasi had atas. Bina pecahan dan ringkaskan.',
      'List the positive multiples starting with the given number. Stop before passing the upper bound. Form a fraction and simplify.',
    ),
  ),
  Question(
    (
      'Dua biji dadu adil dilambung secara bebas. Berapakah kebarangkalian jumlah kedua-dua nombor ialah 7?',
      'Two fair dice are rolled independently. What is the probability that the two numbers add up to 7?',
    ),
    ['1/6', '1/12', '7/36', '1/7'],
    0,
    [
      WorkStep.probability,
      WorkStep.pairs,
      WorkStep(
        'Setiap muka dadu pertama boleh dipadankan dengan 6 muka dadu kedua.',
        'Each face of the first die pairs with 6 faces of the second die.',
        '6 × 6 = 36',
      ),
      WorkStep(
        'Tolak nombor dadu pertama daripada 7 untuk mencari nombor dadu kedua. Contohnya, jika dadu pertama menunjukkan 1, dadu kedua mesti menunjukkan 6.',
        'Subtract the first roll from 7 to find the second. For example, if the first die shows 1, the second must show 6.',
        '7 − 1 = 6',
      ),
      WorkStep(
        'Ulang untuk setiap muka dadu pertama. Pasangan (1, 6) dan (6, 1) ialah dua kesudahan berbeza.',
        'Repeat for each face of the first die. The pairs (1, 6) and (6, 1) are distinct outcomes.',
        '(1, 6), (2, 5), (3, 4), (4, 3), (5, 2), (6, 1)',
      ),
      WorkStep(
        'Bilang pasangan yang jumlahnya 7.',
        'Count the pairs that add up to 7.',
        'n(A) = 6',
      ),
      WorkStep.ratio(6, 36),
      WorkStep.reduce(6, 36, 6),
    ],
    hint: (
      'Susun pasangan dadu dalam jadual. Pilih satu nilai dadu pertama dan fikirkan nilai dadu kedua yang mencukupkan jumlah sasaran.',
      'Set up a table of ordered rolls. For each first roll, look for a second roll that completes the target sum.',
    ),
  ),
  Question(
    (
      'Satu kad dipilih secara rawak daripada 24 kad bernombor 1 hingga 24. Berapakah kebarangkalian mendapat gandaan 3 atau 4?',
      'A card is drawn at random from 24 cards numbered 1 to 24. What is the probability of drawing a multiple of 3 or 4?',
    ),
    ['7/12', '1/3', '1/2', '5/12'],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Setiap kad mewakili satu kesudahan. Ada 24 kad.',
        'Each card represents one outcome. There are 24 cards.',
        'n(S) = 24',
      ),
      WorkStep(
        'Gandaan 3 ialah 3, 6, 9, 12, 15, 18, 21 dan 24.',
        'The multiples of 3 are 3, 6, 9, 12, 15, 18, 21 and 24.',
        '24 ÷ 3 = 8',
      ),
      WorkStep(
        'Gandaan 4 ialah 4, 8, 12, 16, 20 dan 24.',
        'The multiples of 4 are 4, 8, 12, 16, 20 and 24.',
        '24 ÷ 4 = 6',
      ),
      WorkStep(
        'Jumlahkan bilangan kad dalam kedua-dua senarai.',
        'Add the counts from both lists.',
        '8 + 6 = 14',
      ),
      WorkStep(
        'Kad 12 dan 24 dikira dua kali. Tolak 2 kad tersebut sekali.',
        'Cards 12 and 24 were counted twice. Subtract the 2 duplicates.',
        '14 − 2 = 12',
      ),
      WorkStep.ratio(12, 24),
      WorkStep.reduce(12, 24, 12),
    ],
    hint: (
      'Buat dua senarai gandaan. Apabila menggabungkannya, tandakan kad yang muncul pada kedua-dua senarai supaya tidak dikira berulang.',
      'Make two lists of multiples. When combining them, mark cards that appear in both lists so each is counted once.',
    ),
  ),
  Question(
    (
      'Kebarangkalian peristiwa A berlaku ialah 0.7. Berapakah kebarangkalian peristiwa pelengkapnya (A′)?',
      'The probability of event A is 0.7. What is the probability of its complement (A′)?',
    ),
    ['0.7', '0.3', '1.7', '0.03'],
    1,
    [
      WorkStep.complement,
      WorkStep(
        'Cari bahagian yang tinggal apabila kebarangkalian A ditolak daripada 1. Masukkan P(A) = 0.7.',
        'Find the part that remains after subtracting the probability of A from 1. Substitute P(A) = 0.7.',
        'P(A′) = 1 − 0.7',
      ),
      WorkStep(
        'Tulis 1 sebagai 1.0 dan tolak.',
        'Write 1 as 1.0 and subtract.',
        '1.0 − 0.7 = 0.3',
      ),
      WorkStep(
        'Semak bahawa kedua-dua kebarangkalian berjumlah 1.',
        'Check that the two probabilities add up to 1.',
        '0.7 + 0.3 = 1',
      ),
    ],
    hint: (
      'Bayangkan satu jalur penuh mewakili semua kemungkinan. Selepas bahagian A diambil, apakah operasi untuk mencari baki jalur itu?',
      'Picture a full strip representing all possibilities. Which operation finds the portion left after taking out A?',
    ),
  ),
  Question(
    (
      'Apakah pelengkap bagi mendapat nombor genap pada dadu?',
      'What is the complement of rolling an even number?',
    ),
    ['{1, 3, 5}', '{2, 4, 6}', '{1, 5}', '{2, 3, 5}'],
    0,
    [
      WorkStep.remaining,
      WorkStep(
        'Senaraikan semua muka dadu.',
        'List all faces of the die.',
        'S = {1, 2, 3, 4, 5, 6}',
      ),
      WorkStep(
        'Peristiwa A ialah mendapat nombor genap. Potong semua nombor genap daripada S.',
        'Event A means rolling an even number. Cross all the even numbers out of S.',
        'A = {2, 4, 6}',
      ),
      WorkStep(
        'Bakinya ialah nombor ganjil. Inilah pelengkap A.',
        'The odd numbers left over form the complement of A.',
        'A′ = {1, 3, 5}',
      ),
    ],
    hint: (
      'Tulis ruang sampel. Potong setiap unsur yang boleh dibahagi tepat dengan dua. Periksa unsur yang tinggal.',
      'Write out the sample space. Cross out each element that is divisible by two. Inspect the remaining elements.',
    ),
  ),
  Question(
    (
      'Kebarangkalian peristiwa A tidak berlaku ialah 3/8. Berapakah kebarangkalian A berlaku?',
      'The probability that event A does not occur is 3/8. What is the probability that A occurs?',
    ),
    ['3/8', '3/5', '5/8', '1/8'],
    2,
    [
      WorkStep(
        'Apabila peristiwa A tidak berlaku, pelengkapnya (A′) berlaku. Untuk mencari kebarangkalian A, ditulis P(A), tolak kebarangkalian pelengkapnya, P(A′), daripada 1.',
        'When event A does not occur, its complement (A′) occurs. To find the probability of A, written P(A), subtract the probability of its complement, P(A′), from 1.',
        'P(A) = 1 − P(A′)',
        r"P(A)=1-P(A')",
      ),
      WorkStep(
        'Masukkan kebarangkalian pelengkap.',
        'Substitute the probability of the complement.',
        'P(A) = 1 − 3/8',
      ),
      WorkStep(
        'Samakan penyebut dengan menulis 1 sebagai lapan perlapan.',
        'Use a common denominator by writing 1 as eight eighths.',
        '1 = 8/8',
      ),
      WorkStep(
        'Tolak pengangka dan kekalkan penyebut 8.',
        'Subtract the numerators and keep the denominator 8.',
        '8/8 − 3/8 = 5/8',
      ),
    ],
    hint: (
      'Tulis satu keseluruhan sebagai pecahan yang sama penyebut dengan nilai pelengkap. Fikirkan bahagian yang masih diperlukan.',
      'Express a whole using the denominator of the given complement. Consider what portion is still missing.',
    ),
  ),
  Question(
    (
      'Ada 4 guli merah, 3 guli putih dan 5 guli biru. Cari peluang memilih guli bukan putih secara rawak.',
      'There are 4 red, 3 white and 5 blue marbles. Find the chance of randomly drawing a non-white marble.',
    ),
    ['1/4', '2/3', '5/12', '3/4'],
    3,
    [
      WorkStep.probability,
      WorkStep(
        'Jumlahkan guli merah dan putih dahulu.',
        'Add the red and white marbles first.',
        '4 + 3 = 7',
      ),
      WorkStep(
        'Tambah guli biru untuk mendapatkan jumlah guli.',
        'Add the blue marbles to find the total.',
        '7 + 5 = 12',
      ),
      WorkStep(
        'Guli bukan putih ialah guli merah dan biru.',
        'The non-white marbles are red or blue.',
        '4 + 5 = 9',
      ),
      WorkStep.ratio(9, 12),
      WorkStep.reduce(9, 12, 3),
    ],
    hint: (
      'Cari jumlah semua guli dahulu. Tentukan warna yang termasuk dalam peristiwa bukan putih, kemudian bina nisbah.',
      'Find the total number of marbles. Decide which colours belong to the non-white event, then form the ratio.',
    ),
  ),
  Question(
    (
      'Dua syiling adil dilambung secara bebas. Berapakah kebarangkalian sekurang-kurangnya satu syiling menunjukkan angka?',
      'Two fair coins are tossed independently. What is the probability of getting at least one tail?',
    ),
    ['1/4', '3/4', '1/2', '1'],
    1,
    [
      WorkStep.complement,
      WorkStep(
        'Peristiwa A ialah kedua-dua syiling menunjukkan gambar. Pelengkapnya (A′) ialah sekurang-kurangnya satu syiling menunjukkan angka.',
        'Event A is getting two heads. Its complement (A′) is getting at least one tail.',
      ),
      WorkStep(
        'Setiap syiling boleh menunjukkan gambar atau angka. Senaraikan semua pasangan.\n(gambar, gambar), (gambar, angka), (angka, gambar), (angka, angka)',
        'Each coin can show heads or tails. List all the pairs.\n(heads, heads), (heads, tails), (tails, heads), (tails, tails)',
        '2 × 2 = 4',
      ),
      WorkStep(
        'Hanya satu daripada empat pasangan, iaitu (gambar, gambar), tidak mempunyai angka.',
        'Only one of the four pairs, (heads, heads), has no tails.',
        'P(A) = 1/4',
      ),
      WorkStep(
        'Masukkan peluang tiada angka.',
        'Substitute the probability of no tails.',
        'P(A′) = 1 − 1/4',
      ),
      WorkStep(
        'Tulis 1 sebagai pecahan dengan penyebut 4.',
        'Write 1 with a denominator of 4.',
        '1 = 4/4',
      ),
      WorkStep(
        'Tolak pengangka dan kekalkan penyebut.',
        'Subtract the numerators and keep the denominator.',
        '4/4 − 1/4 = 3/4',
      ),
    ],
    hint: (
      'Fikirkan keadaan apabila tiada angka langsung. Bagaimana pelengkap boleh membantu?',
      'Consider the case where neither coin lands tails. How could the complement help?',
    ),
  ),
  Question(
    (
      'Satu nombor dari 1 hingga 30 dipilih secara rawak. Berapakah kebarangkalian mendapat nombor yang bukan gandaan 2 dan bukan gandaan 3?',
      'A number from 1 to 30 is chosen at random. What is the probability that it is neither a multiple of 2 nor a multiple of 3?',
    ),
    ['1/6', '1/2', '1/3', '2/3'],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Ada 30 nombor. Untuk mencari nombor yang dikehendaki, keluarkan semua gandaan 2 atau 3.',
        'There are 30 numbers. To find the desired outcomes, remove every multiple of 2 or 3.',
        'n(S) = 30',
      ),
      WorkStep(
        'Kira gandaan 2 hingga 30.',
        'Count multiples of 2 up to 30.',
        '30 ÷ 2 = 15',
      ),
      WorkStep(
        'Kira gandaan 3 hingga 30.',
        'Count multiples of 3 up to 30.',
        '30 ÷ 3 = 10',
      ),
      WorkStep(
        'Gandaan sepunya terkecil bagi 2 dan 3 ialah 6. Jadi 6, 12, 18, 24 dan 30 berada dalam kedua-dua kumpulan.',
        'The least common multiple of 2 and 3 is 6. So 6, 12, 18, 24 and 30 are in both groups.',
        '30 ÷ 6 = 5',
      ),
      WorkStep(
        'Tambah bilangan gandaan 2 dan gandaan 3.',
        'Add the counts of multiples of 2 and 3.',
        '15 + 10 = 25',
      ),
      WorkStep(
        'Tolak 5 nombor yang dikira dua kali.',
        'Subtract the 5 numbers counted twice.',
        '25 − 5 = 20',
      ),
      WorkStep(
        'Keluarkan 20 nombor itu daripada 30 nombor asal.',
        'Remove these 20 numbers from the original 30.',
        '30 − 20 = 10',
      ),
      WorkStep(
        'Semak 10 nombor yang tinggal. Tiada satu pun boleh dibahagi tepat dengan 2 atau 3.',
        'Check the 10 remaining numbers. None is divisible by 2 or 3.',
        'A = {1, 5, 7, 11, 13, 17, 19, 23, 25, 29}',
      ),
      WorkStep.ratio(10, 30),
      WorkStep.reduce(10, 30, 10),
    ],
    hint: (
      'Tandakan nombor yang tergolong dalam sekurang-kurangnya satu kumpulan gandaan. Pastikan nombor bertindih dikira sekali, kemudian lihat baki.',
      'Mark numbers belonging to either group of multiples, counting overlaps once. Then look at the numbers left unmarked.',
    ),
  ),
  Question(
    (
      'Antara 20 tiket, 5 tiket menang. Berapakah peluang satu tiket rawak menang?',
      'Out of 20 tickets, 5 win. What is the chance that a random ticket wins?',
    ),
    ['1/5', '1/4', '1/2', '3/4'],
    1,
    [
      WorkStep.probability,
      WorkStep(
        'Semua 20 tiket boleh dipilih. Ini memberikan penyebut pecahan.',
        'Any of the 20 tickets can be drawn. This gives the denominator.',
        'n(S) = 20',
      ),
      WorkStep(
        'Peristiwa A ialah memilih tiket menang. Gunakan 5 tiket menang sebagai pengangka.',
        'Event A means drawing a winning ticket. Use the 5 winners as the numerator.',
        'n(A) = 5',
      ),
      WorkStep.ratio(5, 20),
      WorkStep.reduce(5, 20, 5),
    ],
    hint: (
      'Letakkan bilangan tiket menang sebagai pengangka dan semua tiket sebagai penyebut. Cari faktor sepunya untuk meringkaskan pecahan.',
      'Use winning tickets over all tickets. Look for a common factor to simplify the fraction.',
    ),
  ),
  Question(
    (
      'Rak mengandungi 12 buku sains dan 8 buku sejarah. Cari peluang memilih buku sejarah secara rawak.',
      'A shelf has 12 science and 8 history books. Find the chance of randomly selecting a history book.',
    ),
    ['1/3', '3/5', '1/2', '2/5'],
    3,
    [
      WorkStep.probability,
      WorkStep(
        'Jumlahkan buku sains dan sejarah.',
        'Add the science and history books.',
        '12 + 8 = 20',
      ),
      WorkStep(
        'Peristiwa A ialah memilih buku sejarah. Hanya 8 buku memenuhi syarat ini.',
        'Event A means choosing a history book. Only 8 books meet this condition.',
        'n(A) = 8',
      ),
      WorkStep.ratio(8, 20),
      WorkStep.reduce(8, 20, 4),
    ],
    hint: (
      'Buku daripada kedua-dua subjek membentuk ruang sampel. Gunakan hanya buku daripada subjek yang diminta sebagai pengangka.',
      'Both subjects contribute to the sample space. Only the requested subject contributes to the numerator.',
    ),
  ),
  Question(
    (
      'Daripada 90 mentol, peluang memilih mentol rosak secara rawak ialah 1/15. Berapa mentol yang elok?',
      'Among 90 bulbs, the chance of randomly selecting a faulty one is 1/15. How many work?',
    ),
    ['84', '6', '75', '85'],
    0,
    [
      WorkStep.count,
      WorkStep(
        'A ialah peristiwa memilih mentol rosak. Masukkan peluang rosak dan jumlah mentol.',
        'A means choosing a faulty bulb. Substitute its probability and the total bulb count.',
        'n(A) = 1/15 × 90',
      ),
      WorkStep(
        'Cari bilangan mentol rosak dalam 90 mentol.',
        'Find the number of faulty bulbs among the 90.',
        '90 ÷ 15 = 6',
      ),
      WorkStep(
        'Memilih mentol yang elok ialah peristiwa pelengkap (A′). Untuk mencari bilangannya, n(A′), tolak bilangan mentol rosak daripada jumlah asal.',
        'Choosing a working bulb is the complementary event (A′). To find its count, n(A′), subtract the faulty bulbs from the total.',
        'n(A′) = n(S) − n(A)',
      ),
      WorkStep(
        'Tolak mentol rosak untuk mendapatkan bilangan mentol yang elok.',
        'Subtract the faulty bulbs to find how many work.',
        '90 − 6 = 84',
      ),
    ],
    hint: (
      'Gunakan kebarangkalian rosak untuk mencari bilangan mentol rosak. Soalan meminta kumpulan yang satu lagi.',
      'Use the probability of a fault to find the number of faulty bulbs. The question asks for the other group.',
    ),
  ),
  Question(
    (
      'Peluang memilih sebiji epal hijau secara rawak ialah 2/5. Terdapat 18 epal hijau. Cari jumlah epal.',
      'The probability of randomly drawing a green apple is 2/5. There are 18 green apples. Find the total.',
    ),
    ['36', '40', '45', '50'],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Darab kedua-dua belah dengan n(S).',
        'Multiply both sides by n(S).',
        'P(A) × n(S) = n(A)',
      ),
      WorkStep(
        'Bahagikan kedua-dua belah dengan P(A) untuk mencari jumlah epal.',
        'Divide both sides by P(A) to find the total apples.',
        'n(S) = n(A) ÷ P(A)',
        r"n(S)=\frac{n(A)}{P(A)}",
      ),
      WorkStep(
        'Masukkan 18 epal hijau dan kebarangkalian memilih epal hijau.',
        'Substitute the 18 green apples and the probability of green.',
        'n(S) = 18 ÷ 2/5',
      ),
      WorkStep(
        'Untuk membahagi dengan 2/5, darabkan dengan pecahan songsangnya, iaitu 5/2.',
        'To divide by 2/5, multiply by its reciprocal, 5/2.',
        '18 × 5/2',
      ),
      WorkStep(
        'Sebanyak 18 epal hijau mewakili 2 bahagian yang sama besar. Bahagikan dengan 2 untuk mencari bilangan epal dalam satu bahagian.',
        'The 18 green apples represent 2 equal parts. Divide by 2 to find the number of apples in one part.',
        '18 ÷ 2 = 9',
      ),
      WorkStep(
        'Darab dengan 5 untuk mendapatkan jumlah epal.',
        'Multiply by 5 to find the total number of apples.',
        '9 × 5 = 45',
      ),
    ],
    hint: (
      'Pengangka mewakili bilangan bahagian epal hijau. Cari saiz satu bahagian dahulu, kemudian gunakan penyebut untuk mencari keseluruhan.',
      'The numerator counts the green portions. Find the size of one portion, then use the denominator to recover the whole.',
    ),
  ),
  Question(
    (
      'Ada 8 kad merah dan 12 kad biru. Berapa kad merah perlu dikeluarkan agar peluang memilih merah secara rawak menjadi 1/4?',
      'There are 8 red and 12 blue cards. How many red cards must be removed for the chance of red to be 1/4?',
    ),
    ['2', '3', '4', '5'],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Masukkan pecahan sasaran untuk kad merah.',
        'Substitute the target fraction for red cards.',
        'n(A) / n(S) = 1/4',
        r"\frac{n(A)}{n(S)}=\frac{1}{4}",
      ),
      WorkStep(
        'Untuk peluang merah 1/4, satu bahagian mesti merah. Bakinya ialah bahagian biru.',
        'For a red probability of 1/4, one part must be red. The remaining parts are blue.',
        '4 − 1 = 3',
      ),
      WorkStep(
        'Ada 12 kad biru dalam 3 bahagian. Cari saiz satu bahagian.',
        'The 12 blue cards fill 3 parts. Find the size of one part.',
        '12 ÷ 3 = 4',
      ),
      WorkStep(
        'Kekalkan 4 kad merah. Tolak daripada 8 kad merah asal untuk mencari bilangan yang perlu dikeluarkan.',
        'Keep 4 red cards. Subtract from the original 8 to find how many to remove.',
        '8 − 4 = 4',
      ),
      WorkStep(
        'Semak jumlah kad selepas 4 kad merah dikeluarkan.',
        'Check the total after removing 4 red cards.',
        '4 + 12 = 16',
      ),
      WorkStep(
        'Semak peluang memilih kad merah.',
        'Check the probability of red.',
        'P(A) = 4/16 = 1/4',
      ),
    ],
    hint: (
      'Bilangan kad biru kekal. Tukarkan kebarangkalian sasaran kepada nisbah merah kepada biru. Bandingkan keperluan kad merah dengan bilangan asal.',
      'The blue count stays fixed. Turn the target probability into a red-to-blue ratio. Compare the required red count with the original.',
    ),
  ),
  Question(
    (
      'Beg A ada 3 bola merah daripada 8. Beg B ada 5 bola merah daripada 12. Jika semua bola digabung, berapakah peluang memilih merah secara rawak?',
      'Bag A has 3 red balls out of 8. Bag B has 5 red balls out of 12. If combined, what is the probability of randomly drawing red?',
    ),
    ['2/5', '1/2', '3/8', '5/12'],
    0,
    [
      WorkStep.probability,
      WorkStep(
        'Peristiwa A ialah memilih bola merah. Jumlahkan semua bola merah daripada kedua-dua beg.',
        'Event A means choosing a red ball. Add the red balls from both bags.',
        '3 + 5 = 8',
      ),
      WorkStep(
        'Jumlahkan semua bola daripada kedua-dua beg.',
        'Add all the balls from both bags.',
        '8 + 12 = 20',
      ),
      WorkStep.ratio(8, 20),
      WorkStep.reduce(8, 20, 4),
    ],
    hint: (
      'Saiz kedua-dua beg berbeza. Kira semua bola merah dalam gabungan dan bandingkan dengan semua bola daripada kedua-dua beg.',
      'The bags have different sizes. Count all red balls in the combined collection and compare with all balls from both bags.',
    ),
  ),
];

class _Hint extends StatefulWidget {
  const _Hint(this.hint, {this.index, super.key});
  final Copy hint;
  final int? index;
  @override
  State<_Hint> createState() => _HintState();
}

class _HintState extends State<_Hint> {
  bool open = false;
  OutcomeSet? pieces(BuildContext c) {
    OutcomeSet split(String kind, int n, int chosen, String a, String b) =>
        OutcomeSet(
          kind,
          [
            for (int j = 0; j < n; j++)
              if (j < chosen) a else b,
          ],
          [
            for (int j = 0; j < n; j++)
              if (j < chosen) 1 else 0,
          ],
        );
    return switch (widget.index) {
      0 => split('coins', 20, 9, c.t('G', 'H'), c.t('A', 'T')),
      13 => OutcomeSet.numbers(6),
      7 => OutcomeSet.numbers(8),
      18 => split('tickets', 20, 5, '✓', '–'),
      19 => split('cards', 20, 12, 'S', c.t('Se', 'H')),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        key: const Key('hint'),
        icon: MotionIcon(
          open ? Icons.expand_less : Icons.lightbulb_outline_rounded,
          size: 18,
        ),
        label: Text(
          open
              ? c.t('Tutup petunjuk', 'Hide hint')
              : c.t('Lihat petunjuk', 'Show hint'),
        ),
        onPressed: () => setState(() => open = !open),
      ),
      if (open) ...[
        Note(c.tr(widget.hint), icon: Icons.tips_and_updates_outlined),
        if (hasModels)
          if (pieces(c) case final OutcomeSet sample) ...[
            gap8,
            if (widget.index == 0)
              Text(
                c.t(
                  'Gambar (G)    •    Angka (A)',
                  'Heads (H)    •    Tails (T)',
                ),
              ),
            if (widget.index == 19)
              Text(
                c.t(
                  'Sains (S)    •    Sejarah (Se)',
                  'Science (S)    •    History (H)',
                ),
              ),
            sample.view(c),
          ],
      ],
    ],
  );
}
