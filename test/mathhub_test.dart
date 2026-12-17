import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mathhub/content.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
  });
  Future<LearningStore> start(
    WidgetTester t, {
    double width = 1280,
    bool en = false,
    double scale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({'mathhub.english': en});
    final s = LearningStore(await SharedPreferences.getInstance());
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 900);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await t.pumpWidget(MathHub(store: s));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target.first);
    await t.pumpAndSettle();
    await t.tap(target.first);
    await t.pumpAndSettle();
  }

  Future<void> go(WidgetTester t, String path) async {
    GoRouter.of(t.element(find.byType(Workspace))).go(path);
    await t.pumpAndSettle();
  }

  test('fair coin and die maintain exact frequencies, ratios and limit', () {
    for (final sides in [2, 6]) {
      final ex = Experiment(sides, random: Random(13));
      ex.run(1000);
      expect(ex.n, 1000);
      expect(ex.counts.reduce((a, b) => a + b), 1000);
      expect(
        ex.hits,
        sides == 2 ? ex.counts[0] : ex.counts[1] + ex.counts[3] + ex.counts[5],
      );
      expect(ex.ratios.last, ex.hits / 1000);
      expect(ex.ratios.last, closeTo(.5, .06));
      ex.run(100000);
      expect(ex.n, 100000);
    }
  });
  test(
    'quiz and check keys match database version. All bank choices are unique',
    () {
      expect(quiz.map((q) => q.correct), [1, 2, 0, 3, 1, 0, 2, 3]);
      expect(checkpoints.map((q) => q.correct), [2, 1, 3, 0]);
      expect(bank.length, 24);
      for (final q in [...checkpoints, ...quiz, ...bank]) {
        for (final en in [true, false]) {
          expect(List.generate(4, (i) => q.choice(i, en)).toSet().length, 4);
          expect(q.choice(q.correct, en), isNotEmpty);
        }
      }
    },
  );
  test('every hint is a bilingual strategy distinct from its answer', () {
    for (final q in [
      ...bank,
      ...checkpoints,
      ...quiz,
      for (final budget in [12, 100, 1200])
        for (int i = 0; i < 5; i++)
          RoundData.generate(i, budget, Random(97 + i)).item,
    ]) {
      for (final en in [false, true]) {
        final hint = q.hint.inLanguage(en);
        expect(hint.length, greaterThan(30));
        expect(hint, isNot(contains(q.choice(q.correct, en))));
        expect(hint, isNot(contains(RegExp(r'=|\d+/\d+'))));
        expect(q.steps.length, greaterThanOrEqualTo(3));
        for (final step in q.steps) {
          final instruction = en ? step.en : step.ms;
          expect(instruction, isNotEmpty);
          expect(instruction, isNot(hint));
        }
      }
    }
  });
  test(
    'every question starts with the general formula before using values',
    () {
      for (final question in [
        ...checkpoints,
        ...quiz,
        ...bank,
        for (final budget in [12, 100, 1200])
          for (int i = 0; i < 10; i++)
            RoundData.generate(i, budget, Random(i)).item,
      ]) {
        final formula = question.steps.first;
        expect(formula.tex, isNotEmpty, reason: question.prompt.$1);
        expect(formula.calculation, contains('='), reason: question.prompt.$1);
        expect(
          question.steps.skip(1).any((step) => step.calculation != null),
          isTrue,
        );
      }
      expect(
        quiz.first.steps.map((step) => step.calculation).whereType<String>(),
        ['P(A) = f(A) ÷ N', 'P(A) = 24/60', '24 ÷ 60 = 0.40'],
      );
      expect(
        bank[21].steps.map((step) => step.calculation),
        containsAllInOrder([
          'P(A) = n(A) ÷ n(S)',
          'n(S) = n(A) ÷ P(A)',
          'n(S) = 18 ÷ 2/5',
          '18 × 5/2',
          '18 ÷ 2 = 9',
          '9 × 5 = 45',
        ]),
      );
    },
  );
  test('bot uses its own sampled estimate', () {
    for (final budget in [12, 100, 1200]) {
      for (int i = 0; i < 250; i++) {
        final round = RoundData.generate(i % 10, budget, Random(i));
        final item = round.item;
        final total = round.pieces.labels.length;
        expect(round.trials, budget);
        expect(round.pieces.colors.length, total);
        expect(round.favourable.toSet().length, round.favourable.length);
        expect(round.favourable, everyElement(inInclusiveRange(0, total - 1)));
        expect(item.choices[item.correct], '${round.favourable.length}/$total');
        expect(
          item.steps.last.calculation,
          'P(A) = ${item.choices[item.correct]}',
        );
        if (round.pieces.kind == 'cards') {
          expect(
            item.steps[item.steps.length - 2].calculation,
            'A = {${round.favourable.map((n) => n + 1).join(", ")}}',
          );
        }
        expect(item.choices.toSet().length, 4);
        final choices = item.choices
            .map((s) => int.parse(s.split('/')[0]) / int.parse(s.split('/')[1]))
            .toList();
        expect(choices.toSet().length, 4);
        expect(choices.every((v) => v >= 0 && v <= 1), isTrue);
        final estimate = round.hits / round.trials;
        expect(choices, everyElement(inInclusiveRange(0, 1)));
        expect(
          (choices[round.botChoice] - estimate).abs(),
          closeTo(choices.map((v) => (v - estimate).abs()).reduce(min), 1e-8),
        );
      }
    }
  });
  testWidgets('three levels, eight hints and clear duel results', (t) async {
    final store = await start(t, width: 390);
    await go(t, '/bank');
    for (final i in [2, 1, 0]) {
      await tap(t, find.byKey(Key('level-$i')));
      expect(find.text('8 soalan'), findsOneWidget);
      for (int module = 0; module < 4; module++) {
        for (int number = 0; number < 2; number++) {
          expect(
            find.text(bank[module * 6 + i * 2 + number].prompt.$1),
            findsOneWidget,
          );
        }
      }
    }
    await tap(t, find.text(bank.first.prompt.$1));
    for (int i = 0; i < 8; i++) {
      await tap(t, find.byKey(const Key('hint')));
      expect(find.text('Tutup petunjuk'), findsOneWidget);
      expect(find.byType(Note), findsOneWidget);
      await tap(t, find.text(i == 7 ? 'Kembali ke bank' : 'Seterusnya'));
    }
    await go(t, '/duel');
    for (int i = 0; i < 3; i++) {
      await tap(t, find.byKey(Key('level-$i')));
      expect(find.textContaining('cubaan AI'), findsNothing);
      expect(find.textContaining('Monte Carlo'), findsNothing);
      await tap(t, find.text('Mula perlawanan'));
      for (int j = 0; j < 5; j++) {
        await tap(t, find.byKey(const Key('choice-0')));
        expect(find.byType(Note), findsNothing);
        expect(find.byType(WorkedSolution), findsOneWidget);
        expect(find.textContaining('AI pilih '), findsOneWidget);
        await tap(
          t,
          find.text(j == 4 ? 'Lihat keputusan' : 'Pusingan seterusnya'),
        );
      }
      expect(store.activity.duels.values.last.difficulty, i);
      await tap(t, find.text('Tukar aras'));
    }
  });
  test(
    'guest reload, duplicate completion, bad answer, quiz recovery',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = LearningStore(prefs);
      s.complete(0, 0);
      expect(s.activity.count, 0);
      s.complete(0, 2);
      s.complete(0, 2);
      s.visit(2);
      s.answerQuiz(0, 1);
      s.answerQuiz(0, 1);
      s.dispose();
      final fresh = LearningStore(prefs);
      expect(fresh.activity.draft, [1]);
      expect(fresh.activity.count, 1);
      expect(fresh.activity.nextUnit, 2);
      for (int i = 1; i < quiz.length; i++) {
        fresh.answerQuiz(i, quiz[i].correct);
      }
      expect(fresh.activity.best, 8);
      expect(fresh.activity.draft, isEmpty);
      fresh.dispose();
    },
  );
  for (final size in [320.0, 390.0, 768.0, 1024.0, 1100.0, 1440.0]) {
    testWidgets('responsive home $size', (t) async {
      final s = await start(t, width: size);
      expect(find.byType(UnitCard), findsNWidgets(4));
      expect(t.takeException(), isNull);
      s.toggleEnglish(true);
      s.toggleDark();
      await t.pumpAndSettle();
      expect(find.text('Simple Probability'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets(
    'team signup explains email limits and preserves guest progress',
    (t) async {
      final store = await start(t, width: 360, scale: 1.25);
      store.complete(0, 2);
      await go(t, '/account');
      await tap(t, find.text('Daftar akaun baharu'));
      expect(find.textContaining('menerima e-mel pengesahan'), findsOneWidget);
      expect(find.text('Hantar semula e-mel pengesahan'), findsOneWidget);
      store.toggleEnglish(true);
      await t.pumpAndSettle();
      expect(find.textContaining('confirmation emails'), findsOneWidget);
      await tap(t, find.text('Continue as guest'));
      expect(find.byType(UnitCard), findsNWidgets(4));
      expect(store.activity.count, 1);
      expect(store.owner, isNull);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('large text, LaTeX and small screens across all routes', (
    t,
  ) async {
    await start(t, width: 360, scale: 1.35);
    await tap(t, find.text('Nota'));
    expect(find.byType(Formula), findsNWidgets(4));
    expect(find.byKey(const Key('latex-fallback')), findsNothing);
    await tap(t, find.text('Tutup'));
    for (final path in [
      '/lesson/1',
      '/lesson/2',
      '/lesson/3',
      '/lesson/4',
      '/lab',
      '/duel',
      '/bank',
      '/quiz',
      '/progress',
      '/account',
    ]) {
      await go(t, path);
      expect(t.takeException(), isNull, reason: path);
      expect(find.byKey(const Key('latex-fallback')), findsNothing);
    }
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: const [
              Tex(r'\frac{1}{1+\frac{1}{2}}', '2/3'),
              Tex(
                r"A'=S\setminus A,\quad P(A')=1-P(A),\quad 0\leq P(A)\leq 1",
                'Sets',
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('latex-fallback')), findsNothing);
  });
  testWidgets('spinner events, exact fractions and sampled outcomes', (
    t,
  ) async {
    await start(t, width: 390);
    for (final (label, values) in <String, Set<int>>{
      'Genap': {2, 4, 6, 8},
      '> 5': {6, 7, 8},
      '< 3': {1, 2},
    }.entries.map((e) => (e.key, e.value))) {
      if (label != 'Genap') {
        await tap(t, find.byKey(const Key('rule')));
        await tap(t, find.text(label).last);
      }
      expect(
        t.widget<Tex>(find.byType(Tex).first).fallback,
        'P(A) = ${values.length}/8',
      );
      await tap(t, find.byKey(const Key('spin')));
      final output = t
          .widget<Text>(find.textContaining(RegExp('[∈∉] A')))
          .data!;
      final outcome = int.parse(output[0]);
      expect(outcome, inInclusiveRange(1, 8));
      expect(output.contains('∈'), values.contains(outcome));
      expect(t.takeException(), isNull);
    }
  });
  testWidgets(
    'sample groups, visible fractions and accessible alternate views',
    (t) async {
      await start(t, width: 360);
      const fractions = [
        ['14 / 25', '11 / 25'],
        ['3 / 6', '3 / 6'],
        ['3 / 5', '2 / 5'],
        ['15 / 60', '25 / 100'],
      ];
      for (final (i, pair) in fractions.indexed) {
        await go(t, '/lesson/${i + 1}');
        for (final view in [0, 1, 0]) {
          await tap(t, find.byKey(Key('sample-$view')));
          expect(
            t.widget<ChoiceChip>(find.byKey(Key('sample-$view'))).selected,
            isTrue,
          );
          expect(
            find.byWidgetPredicate(
              (w) => w is Tex && w.fallback.endsWith(pair[view]),
            ),
            findsOneWidget,
          );
          if (i == 1) {
            expect(
              find.text(view == 0 ? '{2, 4, 6}' : '{1, 3, 5}'),
              findsOneWidget,
            );
          }
          expect(find.byKey(const Key('latex-fallback')), findsNothing);
          expect(t.takeException(), isNull);
        }
      }
    },
  );
  testWidgets(
    'one scrollable row of module tabs and swiping filtered questions',
    (t) async {
      await start(t, width: 320);
      await go(t, '/bank');
      await tap(t, find.byKey(const Key('level-2')));
      final bar = find.byKey(const Key('module-tabs'));
      await t.ensureVisible(bar);
      await t.pumpAndSettle();
      final y = t.getCenter(find.text('Semua modul')).dy;
      for (final label in ['13.1', '13.2', '13.3', '13.4']) {
        expect(t.getCenter(find.text(label)).dy, closeTo(y, 1));
      }
      final last = find.text('13.4');
      final initialX = t.getCenter(last).dx;
      await t.drag(bar, const Offset(-240, 0));
      await t.pumpAndSettle();
      expect(t.getCenter(last).dx, lessThan(initialX));
      await tap(t, last);
      expect(find.text('2 soalan'), findsOneWidget);
      expect(find.text(bank[22].prompt.$1), findsOneWidget);
      await t.ensureVisible(find.text(bank[22].prompt.$1));
      await t.pumpAndSettle();
      await t.drag(find.text(bank[22].prompt.$1), const Offset(135, 0));
      await t.pumpAndSettle();
      expect(find.text(bank[16].prompt.$1), findsOneWidget);
      expect(t.widget<TabBar>(bar).controller!.index, 3);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('hints are optional and never submit or persist an answer', (
    t,
  ) async {
    final store = await start(t, width: 390);
    for (final path in ['/bank', '/quiz', '/duel']) {
      await go(t, path);
      if (path == '/bank') {
        await tap(t, find.byKey(const Key('level-2')));
        await tap(t, find.text(bank[4].prompt.$1));
      }
      if (path == '/duel') {
        await tap(t, find.text('Mula perlawanan'));
      }
      final before = t.widget<AnswerPanel>(find.byType(AnswerPanel));
      expect(find.byType(WorkedSolution), findsNothing);
      await tap(t, find.text('Lihat petunjuk'));
      expect(t.widget<AnswerPanel>(find.byType(AnswerPanel)).selected, isNull);
      expect(
        t.widget<Note>(find.byType(Note)).message,
        before.question.hint.$1,
      );
      expect(store.activity.draft, isEmpty);
      expect(store.activity.games, 0);
      await tap(t, find.text('Tutup petunjuk'));
      await tap(t, find.byKey(const Key('choice-0')));
      expect(find.byKey(const Key('hint')), findsNothing);
      expect(find.text('Jalan kerja'), findsOneWidget);
      final solution = t.widget<WorkedSolution>(find.byType(WorkedSolution));
      expect(solution.steps, before.question.steps);
      expect(
        solution.answer,
        before.question.choice(before.question.correct, false),
      );
    }
  });
  testWidgets(
    'a wrong answer reveals each calculation in order on a narrow phone',
    (t) async {
      final store = await start(t, width: 320, scale: 1.4);
      await go(t, '/bank');
      await tap(t, find.text(bank[17].prompt.$1));
      expect(find.byType(WorkedSolution), findsNothing);
      await tap(t, find.byKey(const Key('choice-0')));
      final panel = find.byType(WorkedSolution);
      expect(t.widget<WorkedSolution>(panel).good, isFalse);
      final lines = t
          .widgetList<MathCopy>(
            find.descendant(of: panel, matching: find.byType(MathCopy)),
          )
          .map((line) => line.value);
      expect(
        lines,
        containsAllInOrder([
          '30 ÷ 2 = 15',
          '30 ÷ 3 = 10',
          '30 ÷ 6 = 5',
          '15 + 10 = 25',
          '25 − 5 = 20',
          '30 − 20 = 10',
          'P(A) = 10/30',
        ]),
      );
      expect(find.text('Formula asal'), findsOneWidget);
      final formulas = t
          .widgetList<Tex>(
            find.descendant(of: panel, matching: find.byType(Tex)),
          )
          .map((tex) => tex.fallback);
      expect(
        formulas,
        containsAllInOrder([
          'P(A) = n(A) ÷ n(S)',
          '10/30',
          '(10 ÷ 10) / (30 ÷ 10) = 1/3',
        ]),
      );
      store.toggleEnglish(true);
      await t.pumpAndSettle();
      expect(find.text('Worked solution'), findsOneWidget);
      expect(find.text('Original formula'), findsOneWidget);
      expect(find.text('Jalan kerja'), findsNothing);
      expect(t.widget<WorkedSolution>(panel).answer, '1/3');
      await tap(t, find.text('Retry'));
      expect(panel, findsNothing);
      expect(find.byKey(const Key('latex-fallback')), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('four guided activities through mastery', (t) async {
    final s = await start(t);
    await tap(t, find.byKey(const Key('start')));
    for (int i = 0; i < 4; i++) {
      await tap(t, find.text('Cuba aktiviti'));
      if (i == 0) {
        await tap(t, find.byKey(const Key('run-25')));
      } else {
        expect(find.byKey(const Key('hint')), findsOneWidget);
        final labels = i == 1
            ? ['GA', 'AG']
            : i == 2
            ? ['1', '3', '5', '7']
            : ['24'];
        for (final label in labels) {
          await tap(t, find.widgetWithText(FilterChip, label));
        }
        await tap(t, find.text('Semak jawapan'));
        expect(find.text('Jalan kerja'), findsOneWidget);
        expect(find.text('Formula asal'), findsOneWidget);
        expect(find.byKey(const Key('latex-fallback')), findsNothing);
      }
      await tap(t, find.text('Uji kefahaman'));
      await tap(t, find.byKey(const Key('hint')));
      expect(t.widget<Note>(find.byType(Note)).message, checkpoints[i].hint.$1);
      await tap(
        t,
        find.byKey(Key('choice-${(checkpoints[i].correct + 1) % 4}')),
      );
      expect(s.activity.count, i);
      await tap(t, find.text('Cuba lagi'));
      final retry = t.widget<AnswerPanel>(find.byType(AnswerPanel));
      expect(retry.question.prompt, isNot(checkpoints[i].prompt));
      expect(retry.selected, isNull);
      expect(find.byType(WorkedSolution), findsNothing);
      expect(find.byType(Note), findsNothing);
      await tap(t, find.byKey(Key('choice-${retry.question.correct}')));
      expect(find.text('Jalan kerja'), findsOneWidget);
      expect(s.activity.count, i + 1);
      expect(s.activity.results['lesson-${i + 1}'], [checkpoints[i].correct]);
      await tap(t, find.text('Soalan lain'));
      final extra = t.widget<AnswerPanel>(find.byType(AnswerPanel));
      expect(extra.question.prompt, isNot(retry.question.prompt));
      await tap(
        t,
        find.byKey(Key('choice-${(extra.question.correct + 1) % 4}')),
      );
      expect(s.activity.count, i + 1);
      await tap(t, find.text(i == 3 ? 'Buka kuiz' : 'Modul seterusnya'));
    }
    expect(find.byType(QuizPage), findsOneWidget);
  });
  testWidgets('five rounds, filtered practice, graded quiz and review', (
    t,
  ) async {
    final s = await start(t, width: 390, en: true);
    await go(t, '/duel');
    await tap(t, find.text('Start match'));
    for (int i = 0; i < 5; i++) {
      await tap(t, find.byKey(const Key('choice-0')));
      await tap(t, find.text(i == 4 ? 'View results' : 'Next round'));
    }
    expect(find.text('Final score'), findsOneWidget);
    expect(s.activity.games, 1);
    await go(t, '/bank');
    await tap(t, find.text('13.2'));
    await tap(t, find.text('Advanced'));
    expect(find.text('2 questions'), findsOneWidget);
    await tap(t, find.text(bank[10].prompt.$2));
    await tap(t, find.byKey(const Key('choice-0')));
    expect(s.activity.attempts, isEmpty);
    await go(t, '/quiz');
    for (final (i, q) in quiz.indexed) {
      await tap(t, find.byKey(Key('choice-${q.correct}')));
      await tap(t, find.text(i == 7 ? 'View results' : 'Next question'));
    }
    expect(find.text('8 / 8'), findsOneWidget);
    expect(find.text('Worked solution'), findsNWidgets(quiz.length));
    expect(s.activity.best, 8);
    await go(t, '/progress');
    await tap(t, find.text('8/8'));
    expect(find.text('Quiz review'), findsOneWidget);
    expect(find.text('Worked solution'), findsWidgets);
  });
}
