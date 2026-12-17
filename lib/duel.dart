part of 'main.dart';

// Trials match mathhub_simulate_duel, so both local and remote opponents
// use the same sampling accuracy. Timing is per round and independent of hits.
const _duelLevels = [
  (trials: 12, thinkMs: 9000, chooseMs: 2800),
  (trials: 100, thinkMs: 7000, chooseMs: 2400),
  (trials: 1200, thinkMs: 5600, chooseMs: 2000),
];

// The opponent observes sampled outcomes, never the learner's choice or key.
class MonteCarloOpponent {
  MonteCarloOpponent(this.random);
  final math.Random random;
  (int, int) choose(
    List<int> options,
    int total,
    int budget,
    bool Function(int) event,
  ) {
    int hits = 0;
    for (int i = 0; i < budget; i++) {
      if (event(random.nextInt(total))) hits++;
    }
    return (_nearest(options, hits * total / budget), hits);
  }

  int _nearest(List<int> options, double estimate) {
    final order = [0, 1, 2, 3]..shuffle(random);
    order.sort(
      (a, b) => (options[a] - estimate).abs().compareTo(
        (options[b] - estimate).abs(),
      ),
    );
    return order.first;
  }

  // The server and the offline simulator both supply 1200 trials. Take a
  // random subset without replacement for Advanced. Adjacent answers differ
  // by one count, so aim for +/- 0.5 at the central 80% normal interval.
  // Estimate the variance from the sample, without inspecting the answer key.
  RoundData forPlay(RoundData round) {
    if (round.trials != _duelLevels.last.trials) return round;
    final total = round.pieces.labels.length;
    final p = round.hits / round.trials;
    const z = 1.28155;
    final n = (4 * z * z * total * total * p * (1 - p))
        .round()
        .clamp(1, round.trials);
    var hits = 0;
    for (var i = 0; i < n; i++) {
      if (random.nextInt(round.trials - i) < round.hits - hits) hits++;
    }
    final options = [
      for (final fraction in round.item.choices)
        int.parse(fraction.split('/').first),
    ];
    return RoundData(
      round.item,
      _nearest(options, hits * total / n),
      hits,
      n,
      round.pieces,
      round.favourable,
    );
  }
}

class RoundData {
  const RoundData(
    this.item,
    this.botChoice,
    this.hits,
    this.trials,
    this.pieces,
    this.favourable,
  );
  final Question item;
  final int botChoice, hits, trials;
  final OutcomeSet pieces;
  final List<int> favourable;

  static List<RoundData> draw(int count, int level, math.Random random) {
    // Draw before generating questions so even short matches can use all
    // ten variants. Each variant can appear only once in the same match.
    final deck = List.generate(10, (i) => i)..shuffle(random);
    return [
      for (final index in deck.take(count))
        RoundData.generate(index, _duelLevels[level].trials, random),
    ];
  }

  factory RoundData.generate(int round, int trials, math.Random random) {
    final easy = trials == _duelLevels.first.trials;
    final hard = trials == _duelLevels.last.trials;
    // Revisit each skill with a different sample space in the second set.
    final index = round % 5;
    final total = (easy
        ? const [6, 8, 8, 10, 10, 8, 10, 12, 12, 12]
        : hard
        ? const [12, 16, 18, 20, 24, 14, 18, 20, 22, 21]
        : const [10, 12, 16, 20, 24, 14, 16, 18, 22, 20])[round];
    final red = 2 + random.nextInt(total - 3);
    final k = 2 + random.nextInt(3);
    final threshold = total ~/ 2 + random.nextInt(3);
    final numbers = (
      'Pilih satu kad secara rawak daripada kad bernombor 1 hingga $total.',
      'Draw one card at random from the cards numbered 1 to $total.',
    );
    var pieces = OutcomeSet.numbers(total);
    late final bool Function(int) qualifies;
    late final Copy prompt;
    final steps = <WorkStep>[WorkStep.probability];
    if (hard) {
      final (ms, en, condition) = switch (index) {
        0 => (
          'genap dan lebih besar daripada $k',
          'even and greater than $k',
          (int n) => n.isEven && n > k,
        ),
        1 => (
          'ganjil dan kurang daripada $threshold',
          'odd and below $threshold',
          (int n) => n.isOdd && n < threshold,
        ),
        2 => (
          'gandaan $k atau gandaan ${k + 1}',
          'a multiple of $k or ${k + 1}',
          (int n) => n % k == 0 || n % (k + 1) == 0,
        ),
        3 => (
          'bukan gandaan $k dan bukan gandaan ${k + 1}',
          'neither a multiple of $k nor of ${k + 1}',
          (int n) => n % k != 0 && n % (k + 1) != 0,
        ),
        _ => (
          'gandaan $k tetapi bukan gandaan ${k + 1}',
          'a multiple of $k but not of ${k + 1}',
          (int n) => n % k == 0 && n % (k + 1) != 0,
        ),
      };
      qualifies = condition;
      prompt = (
        '${numbers.$1} Berapakah kebarangkalian nombor pada kad itu $ms?',
        '${numbers.$2} What is the probability that the number is $en?',
      );
      String cards(bool Function(int) test) =>
          '{${[for (var n = 1; n <= total; n++)
            if (test(n)) n].join(", ")}}';
      if (index < 2) {
        steps.add(
          index == 0
              ? WorkStep(
                  'Senaraikan kad genap.',
                  'List the even cards.',
                  cards((n) => n.isEven),
                )
              : WorkStep(
                  'Senaraikan kad ganjil.',
                  'List the odd cards.',
                  cards((n) => n.isOdd),
                ),
        );
      } else {
        for (final d in [k, k + 1]) {
          steps.add(
            WorkStep(
              'Senaraikan gandaan $d.',
              'List the multiples of $d.',
              cards((n) => n % d == 0),
            ),
          );
        }
      }
    } else if (index == 0 || (easy && index == 3)) {
      final blue = total - red;
      final wantRed = index == 0;
      final target = wantRed ? red : blue;
      pieces = OutcomeSet('balls', List.filled(total, ''), [
        for (int i = 0; i < total; i++)
          if (i < red) 2 else 1,
      ]);
      qualifies = (n) => (n <= red) == wantRed;
      prompt = (
        'Sebuah beg ada $red guli merah dan $blue guli biru. Cari peluang memilih guli ${wantRed ? "merah" : "biru"} secara rawak.',
        'A bag holds $red red and $blue blue marbles. Find the probability of randomly drawing a ${wantRed ? "red" : "blue"} marble.',
      );
      steps.add(
        WorkStep(
          'Jumlahkan guli merah dan biru.',
          'Add the red and blue marbles.',
          '$red + $blue = $total',
        ),
      );
      steps.add(
        WorkStep(
          'Kira guli ${wantRed ? "merah" : "biru"} sahaja.',
          'Count only the ${wantRed ? "red" : "blue"} marbles.',
          'n(A) = $target',
        ),
      );
    } else if (index == 1 || index == 3) {
      pieces = OutcomeSet(
        'tickets',
        [
          for (int i = 0; i < total; i++)
            if (i < red) '✓' else '–',
        ],
        [
          for (int i = 0; i < total; i++)
            if (i < red) 3 else 0,
        ],
      );
      qualifies = (n) => (n <= red) == easy;
      prompt = (
        'Daripada $total tiket, $red tiket menang. Cari peluang satu tiket rawak ${easy ? "menang" : "tidak menang"}.',
        'Of $total tickets, $red win. Find the probability that a random ticket ${easy ? "wins" : "does not win"}.',
      );
      steps.add(
        WorkStep(
          'Kira semua tiket.',
          'Count all the tickets.',
          'n(S) = $total',
        ),
      );
      steps.add(
        easy
            ? WorkStep(
                'Kira tiket menang sahaja.',
                'Count only winning tickets.',
                'n(A) = $red',
              )
            : WorkStep(
                'Tolak tiket menang untuk mencari bilangan tiket yang tidak menang.',
                'Subtract the winners to count non-winning tickets.',
                '$total − $red = ${total - red}',
              ),
      );
    } else {
      final (ms, en, condition) = switch ((easy, index)) {
        (true, 2) => ('nombor genap', 'an even number', (int n) => n.isEven),
        (true, _) => (
          'nombor kurang daripada $red',
          'a number below $red',
          (int n) => n < red,
        ),
        (false, 2) => (
          'nombor lebih besar daripada $red',
          'a number greater than $red',
          (int n) => n > red,
        ),
        _ => ('gandaan $k', 'a multiple of $k', (int n) => n % k == 0),
      };
      qualifies = condition;
      prompt = (
        '${numbers.$1} Berapakah kebarangkalian mendapat $ms?',
        '${numbers.$2} What is the probability of drawing $en?',
      );
      steps.add(
        WorkStep(
          'Kad bernombor 1 hingga $total.',
          'The cards run from 1 to $total.',
          'n(S) = $total',
        ),
      );
    }
    final favorable = [
      for (int n = 1; n <= total; n++)
        if (qualifies(n)) n - 1,
    ];
    final actual = favorable.length;
    final start = (actual - 1 - random.nextInt(2)).clamp(0, total - 3);
    final options = List.generate(4, (i) => start + i)..shuffle(random);
    final (answer, hits) = MonteCarloOpponent(random)
        .choose(options, total, trials, (i) => qualifies(i + 1));
    if (pieces.kind == 'cards') {
      final (ms, en) = switch ((hard, index)) {
        (true, 0) => (
          'Ambil nombor yang melebihi $k.',
          'Keep numbers above $k.',
        ),
        (true, 1) => (
          'Ambil nombor yang kurang daripada $threshold.',
          'Keep numbers below $threshold.',
        ),
        (true, 2) => (
          'Gabungkan kedua-dua senarai tanpa mengulang kad.',
          'Combine the lists, counting each card once.',
        ),
        (true, 3) => (
          'Pilih kad yang tiada dalam kedua-dua senarai.',
          'Keep cards that appear in neither list.',
        ),
        (true, _) => (
          'Daripada senarai pertama, potong kad yang juga ada dalam senarai kedua.',
          'From the first list, remove cards also in the second list.',
        ),
        (false, 2) when easy => (
          'Pilih nombor genap.',
          'Select the even numbers.',
        ),
        (false, 2) => (
          'Mulakan dengan ${red + 1} kerana $red tidak termasuk.',
          'Start at ${red + 1} because $red is excluded.',
        ),
        _ when easy => (
          'Berhenti pada ${red - 1} kerana $red tidak termasuk.',
          'Stop at ${red - 1} because $red is excluded.',
        ),
        _ => ('Senaraikan gandaan $k.', 'List the multiples of $k.'),
      };
      steps.add(
        WorkStep(ms, en, 'A = {${favorable.map((i) => i + 1).join(", ")}}'),
      );
    }
    steps.add(WorkStep.ratio(actual, total));
    final Copy hint = hard
        ? switch (index) {
            0 || 1 => (
              'Gunakan syarat genap atau ganjil dahulu. Daripada baki kad, pilih hanya yang melepasi syarat kedua. Perhatikan sempadan yang tidak termasuk.',
              'Filter by even or odd first. Of those cards, keep only the ones meeting the other condition. Watch the excluded boundary.',
            ),
            2 => (
              'Bina dua senarai gandaan dan gabungkannya. Tandakan pertindihan supaya kad yang sama tidak dikira dua kali.',
              'Make two lists of multiples and combine them. Mark overlaps so no card is counted twice.',
            ),
            3 => (
              'Potong gandaan dalam kumpulan pertama dan kemudian kumpulan kedua. Apakah yang diwakili oleh kad yang belum dipotong?',
              'Cross out multiples of the first number and then of the second. What do the remaining cards represent?',
            ),
            _ => (
              'Mulakan dengan gandaan nombor pertama sahaja. Singkirkan kad yang juga boleh dibahagi tepat dengan nombor kedua.',
              'Start with multiples of the first number. Remove any card that is also divisible by the second.',
            ),
          }
        : switch (pieces.kind) {
            'balls' => (
              'Jumlahkan guli kedua-dua warna. Gunakan bilangan warna yang diminta sebagai pengangka dan semua guli sebagai penyebut.',
              'Add both groups of marbles. Use the requested colour count over the total number of marbles.',
            ),
            'tickets' =>
              easy
                  ? (
                      'Bandingkan bilangan tiket menang dengan semua tiket yang boleh dipilih.',
                      'Compare the winning ticket count with all available tickets.',
                    )
                  : (
                      'Kenal pasti tiket yang tidak menang dengan menggunakan pelengkap. Jumlah tiket asal kekal sebagai penyebut.',
                      'Use the complement to count non-winning tickets. The denominator remains the original number of tickets.',
                    ),
            _ when easy && index == 2 => (
              'Cari kad yang boleh dibahagi tepat dengan dua. Gunakan bilangan semua kad sebagai penyebut.',
              'Find the cards divisible by two. Use the entire card count as the denominator.',
            ),
            _ when !easy && index == 4 => (
              'Bina senarai gandaan sehingga had atas. Bahagikan bilangan gandaan yang dijumpai dengan jumlah kad.',
              'List multiples up to the upper limit. Divide the number of multiples by the total card count.',
            ),
            _ => (
              'Tandakan nombor sempadan. Pilih kad di sebelah yang diminta, tanpa memasukkan nombor sempadan itu sendiri.',
              'Mark the boundary number. Choose the requested side without including the boundary itself.',
            ),
          };
    return RoundData(
      Question(
        prompt,
        options.map((n) => '$n/$total').toList(),
        options.indexOf(actual),
        steps,
        hint: hint,
      ),
      answer,
      hits,
      trials,
      pieces,
      favorable,
    );
  }
}

class DuelPage extends StatefulWidget {
  const DuelPage({super.key});
  @override
  State<DuelPage> createState() => _DuelPageState();
}

class _DuelPageState extends State<DuelPage> with TickerProviderStateMixin {
  // The OS can shorten implicit animations. Preserve the round clock even
  // when the arena uses still poses for reduced motion.
  late final _thinking = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed) _tryChoosing();
  });
  late final _choosing = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_finishReveal);
  late final _reaction = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_finishReveal);

  List<RoundData> rounds = [];
  int difficulty = 1, count = 5, turn = 0, user = 0, bot = 0;
  int? picked;
  RoundData? reacted;
  bool _showSolution = false;

  Activity? _learner;
  final _answers = <int>[];
  bool _starting = false, _cloudBot = false;

  @override
  void dispose() {
    _thinking.dispose();
    _choosing.dispose();
    _reaction.dispose();
    super.dispose();
  }

  void _finishReveal(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        _choosing.isCompleted &&
        _reaction.isCompleted) {
      setState(() => _showSolution = true);
    }
  }

  void _beginRound() {
    picked = null;
    reacted = null;
    _showSolution = false;
    final level = _duelLevels[difficulty];
    _thinking.duration = Duration(milliseconds: level.thinkMs);
    _choosing.duration = Duration(milliseconds: level.chooseMs);
    final data = rounds[turn];
    final correct = data.botChoice == data.item.correct;
    _reaction.duration = _poseDuration(correct ? _PetMood.happy : _PetMood.sad);
    _reaction.reset();
    _choosing.reset();
    _thinking.forward(from: 0);
  }

  void _tryChoosing() {
    if (picked != null && _thinking.isCompleted && _choosing.isDismissed) {
      _choosing.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = context.state.activity;
    if (active == _learner) return;
    _thinking.reset();
    _choosing.reset();
    _reaction.reset();
    _learner = active;
    rounds = [];
    _starting = false;
    _answers.clear();
  }

  Future<void> start() async {
    if (_starting) return;
    final learner = _learner;
    final db = context.state.client;
    final random = math.Random();
    final local = RoundData.draw(count, difficulty, random);
    List<RoundData>? remote;
    if (db != null) {
      setState(() => _starting = true);
      remote = await simulateDuel(db, difficulty, local);
      if (!mounted || learner != context.state.activity) return;
    }
    final opponent = MonteCarloOpponent(random);
    setState(() {
      _starting = false;
      _cloudBot = remote != null;
      rounds = (remote ?? local).map(opponent.forPlay).toList();
      _answers.clear();
      turn = user = bot = 0;
      _beginRound();
    });
  }

  void _finish() {
    if (_learner != context.state.activity || _answers.length != rounds.length) {
      return;
    }
    context.state.recordDuel(DuelRecord(
      difficulty: difficulty,
      cloudBot: _cloudBot,
      player: _answers,
      bot: [for (final r in rounds) r.botChoice],
      answers: [for (final r in rounds) r.item.correct],
    ));
  }

  void answer(RoundData data, int choice) {
    if (picked != null || turn >= rounds.length || data != rounds[turn]) return;
    setState(() {
      picked = choice;
      _answers.add(choice);
      if (choice == data.item.correct) user++;
      if (data.botChoice == data.item.correct) bot++;
    });
    _tryChoosing();
    // Commit once on the final answer, even if the player skips the animation.
    if (turn == rounds.length - 1) _finish();
  }

  @override
  Widget build(BuildContext c) {
    if (_starting) {
      return PageBody(
        children: [
          Heading(
            c.t('Lawan AI', 'AI Duel'),
            subtitle: c.t('Emberlyn sedang bersedia…', 'Emberlyn is getting ready…'),
          ),
          const LinearProgressIndicator(),
        ],
      );
    }
    if (rounds.isEmpty) return setup(c);
    if (turn == rounds.length) return results(c);
    final data = rounds[turn];
    final arena = _DuelArena(
      data: data,
      thought: _thinking,
      selection: _choosing,
      reaction: _reaction,
      pick: picked,
      user: user,
      bot: bot,
      round: turn + 1,
      onChoiceShown: () {
        // A layout or motion preference change can remount the score badge.
        if (reacted == data ||
            picked == null ||
            turn >= rounds.length ||
            rounds[turn] != data) {
          return;
        }
        reacted = data;
        if (MediaQuery.disableAnimationsOf(c)) {
          _reaction.value = 1;
        } else {
          _reaction.forward(from: 0);
        }
        EmberlynAnswer(data.botChoice == data.item.correct).dispatch(c);
      },
    );
    final question = Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                c.t(
                  'Pusingan ${turn + 1} / ${rounds.length}',
                  'Round ${turn + 1} / ${rounds.length}',
                ),
                style: style(16, weight: 700, color: c.p.primary),
              ),
              Text(
                c.tr(_levels[difficulty]),
                style: style(14, weight: 590, color: c.p.onSurfaceVariant),
              ),
            ],
          ),
          gap12,
          meter(c, (turn + (picked == null ? 0 : 1)) / rounds.length),
          gap16,
          AnswerPanel(
            question: data.item,
            twoColumns: true,
            emberlynReacts: false,
            showSolution: _showSolution,
            visual: hasModels
                ? data.pieces.view(
                    c,
                    hits: picked == null ? const [] : data.favourable,
                  )
                : null,
            selected: picked,
            onPick: (i) => answer(data, i),
          ),
          if (_showSolution) ...[
            gap16,
            Align(
              alignment: Alignment.centerRight,
              child: nextButton(
                turn == rounds.length - 1
                    ? c.t('Lihat keputusan', 'View results')
                    : c.t('Pusingan seterusnya', 'Next round'),
                () {
                  if (picked == null) return;
                  setState(() {
                    turn++;
                    if (turn < rounds.length) _beginRound();
                  });
                },
              ),
            ),
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (c, box) {
        // Keep the scoreboard in sight when the worked solution scrolls into view.
        // On short windows leave the whole page scrollable.
        if (box.maxHeight < 410 * c.scale) {
          return PageBody(scrollKey: data, children: [arena, gap16, question]);
        }
        final inset = box.maxWidth >= 650 ? 32.0 : 16.0;
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset,
                box.maxWidth >= 650 ? 22 : 12,
                inset,
                0,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 868),
                child: arena,
              ),
            ),
            Expanded(
              child: PageBody(scrollKey: data, children: [question]),
            ),
          ],
        );
      },
    );
  }

  Widget setup(BuildContext c) {
    return PageBody(
      children: [
        _PracticeHeader(
          'ai',
          c.t('Lawan AI', 'AI Duel'),
          c.t(
            'Satu mata bagi setiap jawapan betul. Jawab untuk lihat pilihan Emberlyn.',
            'One point for each correct answer. Answer to see Emberlyn’s choice.',
          ),
          level: difficulty,
        ),
        gap16,
        Text(
          c.t('Pilih tahap lawan', 'Choose your opponent level'),
          style: style(21, weight: 690),
        ),
        gap12,
        _Levels(
          selected: difficulty,
          duel: true,
          onSelect: (i) => setState(() => difficulty = i),
        ),
        gap16,
        Paper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.t('Bilangan soalan', 'Number of questions'),
                style: style(18, weight: 690),
              ),
              gap12,
              Row(
                spacing: 10,
                children: [
                  for (final n in [3, 5, 10])
                    Expanded(
                      child: Semantics(
                        selected: count == n,
                        child: OutlinedButton(
                          key: Key('rounds-$n'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 4,
                            ),
                            backgroundColor: count == n
                                ? c.p.primaryContainer
                                : c.p.surface,
                            foregroundColor: count == n
                                ? c.p.primary
                                : c.p.onSurface,
                            side: BorderSide(
                              color: count == n ? c.p.primary : c.p.outline,
                              width: count == n ? 1.6 : 1,
                            ),
                          ),
                          onPressed: () => setState(() => count = n),
                          child: Text(
                            '$n',
                            semanticsLabel: c.t('$n soalan', '$n questions'),
                            style: style(17, weight: 710),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              gap16,
              nextButton(
                c.t('Mula perlawanan', 'Start match'),
                start,
                icon: Icons.play_arrow_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget results(BuildContext c) => PageBody(
    children: [
      _PracticeHeader(
        'result',
        user > bot
            ? c.t('Anda menang', 'You win')
            : user == bot
            ? c.t('Seri', 'Draw')
            : c.t('AI menang', 'AI wins'),
        '${c.t("Anda", "You")}  $user   —   $bot  Emberlyn',
        level: user,
        total: rounds.length,
      ),
      gap16,
      Paper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              c.t('Skor akhir', 'Final score'),
              style: style(21, weight: 720),
            ),
            gap8,
            Text(
              c.t(
                'Anda menjawab $user daripada ${rounds.length} soalan dengan betul.',
                'You answered $user out of ${rounds.length} correctly.',
              ),
              style: style(16),
            ),
            gap24,
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                nextButton(
                  c.t('Main lagi', 'Play again'),
                  start,
                  icon: Icons.refresh_rounded,
                ),
                OutlinedButton(
                  onPressed: () => setState(() {
                    rounds = [];
                    turn = 0;
                  }),
                  child: Text(c.t('Tukar aras', 'Change level')),
                ),
                TextButton.icon(
                  onPressed: () => c.go('/progress?section=duel'),
                  icon: const MotionIcon(Icons.insights_rounded),
                  label: Text(c.t('Lihat kemajuan', 'View progress')),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
