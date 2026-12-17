import 'dart:math';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
  });

  test(
    'ten rounds have distinct questions and valid solutions at every level',
    () {
      for (final budget in [12, 100, 1200]) {
        for (var seed = 0; seed < 20; seed++) {
          final random = Random(seed);
          final prompts = <String>{};
          for (var i = 0; i < 10; i++) {
            final data = RoundData.generate(i, budget, random);
            final q = data.item;
            expect(prompts.add(q.prompt.$1), isTrue);
            final total = data.pieces.labels.length;
            expect(q.choices.toSet(), hasLength(4));
            final answer = '${data.favourable.length}/$total';
            expect(q.choices[q.correct], answer);
            expect(q.steps.last.calculation, 'P(A) = $answer');
            expect(data.trials, budget);
            final errors = q.choices
                .map(
                  (choice) =>
                      (int.parse(choice.split('/').first) / total -
                              data.hits / budget)
                          .abs(),
                )
                .toList();
            expect(errors[data.botChoice], closeTo(errors.reduce(min), 1e-10));
          }
        }
      }
    },
  );

  test('short matches draw from the entire shuffled deck without repeats', () {
    for (final count in [3, 5, 10]) {
      final random = Random(910);
      final openingTotals = <int>{};
      for (var game = 0; game < 40; game++) {
        final rounds = RoundData.draw(count, 2, random);
        expect(rounds, hasLength(count));
        expect(rounds.map((r) => r.item.prompt.$1).toSet(), hasLength(count));
        openingTotals.add(rounds.first.pieces.labels.length);
      }
      expect(openingTotals.length, greaterThan(5));
      expect(openingTotals.intersection({14, 21, 22}), isNotEmpty);
    }
  });

  test('higher levels improve accuracy across the full mix of questions', () {
    const samples = 5000;
    var previous = 0;
    for (var level = 0; level < 3; level++) {
      final random = Random(7301);
      final opponent = MonteCarloOpponent(random);
      var hits = 0;
      for (var i = 0; i < samples ~/ 10; i++) {
        for (final raw in RoundData.draw(10, level, random)) {
          final round = opponent.forPlay(raw);
          if (round.botChoice == round.item.correct) hits++;
        }
      }
      debugPrint('Duel level $level: $hits/$samples correct');
      if (level == 2) expect(hits / samples, closeTo(.80, .025));
      expect(hits, greaterThan(previous));
      expect(hits, lessThan(samples));
      previous = hits;
    }
  });

  Future<LearningStore> open(
    WidgetTester t, {
    double width = 390,
    double scale = 1,
    bool reduced = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: reduced);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
      t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    // Use the real entry points, including the desktop shortcut below the modules.
    final entry = width >= 1090
        ? find.text('Pilih 3, 5 atau 10 soalan')
        : find.text('Lawan AI');
    await t.ensureVisible(entry);
    await t.pumpAndSettle();
    await t.tap(entry);
    await t.pumpAndSettle();
    expect(find.byType(DuelPage), findsOneWidget);
    return store;
  }

  Future<void> tap(WidgetTester t, Finder f, {bool settle = true}) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pump();
    if (settle) await t.pumpAndSettle();
  }

  final chosen = find.byKey(const Key('ai-reaction'));
  String status(WidgetTester t) => t.widget<Text>(chosen).data!;

  for (final (level, thinkMs, chooseMs, motion) in [
    (0, 9000, 2800, HubMotion.full),
    (1, 7000, 2400, HubMotion.full),
    (2, 5600, 2000, HubMotion.full),
    (1, 7000, 2400, HubMotion.reduced),
  ]) {
    testWidgets(
      'early answer respects level $level timing with ${motion.name} motion',
      (t) async {
        // Windows may request reduced motion even when the learner selected Full.
        final store = await open(t, reduced: true);
        store.setMotion(motion);
        await t.pumpAndSettle();
        await tap(t, find.byKey(Key('level-$level')));
        await tap(t, find.text('Mula perlawanan'), settle: false);
        final panel = t.widget<AnswerPanel>(find.byType(AnswerPanel));
        await t.pump(const Duration(milliseconds: 400));
        panel.onPick(0);
        await t.pump();
        expect(status(t), 'AI sedang berfikir…');
        expect(t.widget<AnswerPanel>(find.byType(AnswerPanel)).selected, 0);
        await t.pump(Duration(milliseconds: thinkMs ~/ 2 - 400));
        expect(status(t), 'Hmm… yang mana satu?');
        expect(find.byType(WorkedSolution), findsNothing);
        await t.pump(Duration(milliseconds: thinkMs ~/ 2 - 16));
        expect(status(t), 'AI sedang berfikir…');
        await t.pump(const Duration(milliseconds: 32));
        await t.pump();
        expect(status(t), 'AI memilih…');
        final hand = find.byIcon(Icons.touch_app_rounded);
        expect(hand, motion == HubMotion.full ? findsOneWidget : findsNothing);
        final start = motion == HubMotion.full ? t.getCenter(hand) : null;
        final revealMs = chooseMs * 3 ~/ 4;
        await t.pump(Duration(milliseconds: revealMs ~/ 2));
        if (start != null) expect(t.getCenter(hand).dx, greaterThan(start.dx));
        await t.pump(Duration(milliseconds: revealMs ~/ 2 - 16));
        expect(status(t), 'AI memilih…');
        expect(find.byType(WorkedSolution), findsNothing);
        await t.pump(const Duration(milliseconds: 32));
        expect(status(t), startsWith('AI pilih '));
        expect(find.byType(WorkedSolution), findsNothing);
        await t.pump(Duration(milliseconds: chooseMs - revealMs));
        await t.pump();
        if (motion == HubMotion.full) {
          expect(find.byType(WorkedSolution), findsNothing);
          expect(find.text('Pusingan seterusnya'), findsNothing);
          await t.pumpAndSettle();
        }
        expect(find.byType(WorkedSolution), findsOneWidget);
        expect(find.text('Pusingan seterusnya'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'desktop Emberlyn stays still on hover with room around the portrait',
    (t) async {
      await open(t, width: 1440);
      await tap(t, find.text('Mula perlawanan'));
      final badge = find.byKey(const Key('emberlyn-opponent'));
      final card = find.byKey(const Key('duel-scoreboard'));
      expect(t.getSize(card).width, closeTo(868 * .9, .01));
      expect(t.getSize(card).height, closeTo(180 * .9, .01));
      final portrait = t.getRect(badge);
      expect(portrait.width, closeTo(138, .01));
      expect(portrait.height, closeTo(138, .01));
      expect(t.getRect(card).right - portrait.right, closeTo(12, .01));
      expect(portrait.top - t.getRect(card).top, closeTo(12, .01));
      expect(t.getRect(card).bottom - portrait.bottom, closeTo(12, .01));
      final avatar = find.descendant(
        of: badge,
        matching: find.byType(CircleAvatar),
      );
      final before = t.renderObject(avatar).getTransformTo(null);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(portrait.center);
      await t.pump();
      await t.pump(const Duration(milliseconds: 140));
      expect(t.renderObject(avatar).getTransformTo(null), before);
      await mouse.removePointer();
      expect(
        portrait.left,
        greaterThan(t.getRect(find.text('Emberlyn')).right),
      );
      expect(portrait.top, lessThan(t.getRect(find.text('LAWAN')).top));
      expect(portrait.bottom, greaterThan(t.getRect(chosen).bottom));
      expect(t.getCenter(find.text('LAWAN')).dx, closeTo(720, 1));
      await tap(t, find.byKey(const Key('choice-0')));
      final index = 'ABCD'.indexOf(status(t).split(' ')[2]);
      final picked = find.byKey(Key('ai-picked-$index'));
      expect(t.getRect(picked).right, lessThan(portrait.left));
      expect(t.getRect(badge), rectMoreOrLessEquals(portrait, epsilon: .01));
      for (final (width, height, size) in [
        (1366.0, 768.0, 116.4),
        (1090.0, 844.0, 138.0),
        (1024.0, 844.0, 40.0),
        (390.0, 844.0, 32.0),
      ]) {
        t.view.physicalSize = Size(width, height);
        await t.pumpAndSettle();
        expect(t.getSize(badge).width, closeTo(size, .01));
        expect(t.getSize(badge).height, closeTo(size, .01));
        if (width == 1366) {
          expect(t.getSize(card).width, closeTo(868 * .9, .01));
          expect(t.getSize(card).height, closeTo(156 * .9, .01));
        }
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets('home shortcut to five rounds, progress and a fresh match', (
    t,
  ) async {
    final store = await open(t, width: 1440, reduced: true);
    await tap(t, find.text('Mula perlawanan'));
    for (var n = 1; n <= 5; n++) {
      expect(find.text('Pusingan $n / 5'), findsOneWidget);
      final q = t.widget<AnswerPanel>(find.byType(AnswerPanel)).question;
      final choice = n.isOdd ? q.correct : (q.correct + 1) % 4;
      await tap(t, find.byKey(Key('choice-$choice')));
      await tap(
        t,
        find.text(n == 5 ? 'Lihat keputusan' : 'Pusingan seterusnya'),
      );
    }
    expect(
      find.text('Anda menjawab 3 daripada 5 soalan dengan betul.'),
      findsOneWidget,
    );
    expect(store.activity.games, 1);
    final match = store.activity.duels.values.single;
    expect(match.playerScore, 3);
    expect(match.answers, hasLength(5));
    expect(store.activity.wins, match.botScore < 3 ? 1 : 0);
    await tap(t, find.text('Lihat kemajuan'));
    expect(find.byType(ProgressPage), findsOneWidget);
    expect(find.textContaining('1 perlawanan').hitTestable(), findsOneWidget);
    expect(find.text('Perlawanan terkini').hitTestable(), findsOneWidget);
    expect(find.text('Anda  3 – ${match.botScore}  AI'), findsOneWidget);
    expect(find.textContaining('5 pusingan  ·'), findsNothing);
    expect(find.textContaining('5 pusingan'), findsOneWidget);
    final saved = Activity.decode(store.preferences!.getString(store.cacheKey));
    expect(saved.duels.values.single.toJson(), match.toJson());
    await tap(t, find.text('Mula perlawanan'));
    expect(find.byType(DuelPage), findsOneWidget);
    expect(find.text('Bilangan soalan'), findsOneWidget);
    expect(store.activity.games, 1);
  });

  testWidgets(
    'thinking and locked phases hide the AI choice until the player answers',
    (t) async {
      final store = await open(t);
      await tap(t, find.byKey(const Key('rounds-3')));
      await tap(t, find.text('Mula perlawanan'), settle: false);
      expect(status(t), 'AI sedang berfikir…');
      await t.pump(const Duration(milliseconds: 1800));
      expect(status(t), 'AI sedang berfikir…');
      await t.pump(const Duration(milliseconds: 2200));
      expect(status(t), 'Hmm… yang mana satu?');
      await t.pumpAndSettle();
      expect(status(t), 'Jawapan AI dikunci');
      expect(find.byType(Note), findsNothing);
      expect(find.byType(WorkedSolution), findsNothing);
      for (var n = 1; n <= 3; n++) {
        expect(find.text('Pusingan $n / 3'), findsOneWidget);
        final panel = t.widget<AnswerPanel>(find.byType(AnswerPanel));
        await tap(
          t,
          find.byKey(Key('choice-${panel.question.correct}')),
          settle: false,
        );
        panel.onPick(panel.question.correct);
        await t.pump(const Duration(milliseconds: 450));
        expect(status(t), 'AI memilih…');
        expect(find.byIcon(Icons.touch_app_rounded), findsOneWidget);
        expect(find.byType(WorkedSolution), findsNothing);
        expect(find.byType(Note), findsNothing);
        await t.pumpAndSettle();
        expect(find.byType(WorkedSolution), findsOneWidget);
        final index = 'ABCD'.indexOf(status(t).split(' ')[2]);
        expect(find.byKey(Key('ai-picked-$index')), findsOneWidget);
        expect(status(t), endsWith(' · ${panel.question.choices[index]}'));
        expect(find.byType(Note), findsNothing);
        expect(store.activity.games, n == 3 ? 1 : 0);
        await tap(
          t,
          find.text(n == 3 ? 'Lihat keputusan' : 'Pusingan seterusnya'),
        );
      }
      expect(
        find.text('Anda menjawab 3 daripada 3 soalan dengan betul.'),
        findsOneWidget,
      );
      await tap(t, find.text('Main lagi'));
      expect(find.text('Pusingan 1 / 3'), findsOneWidget);
      expect(store.activity.games, 1);
    },
  );

  testWidgets('ten rounds, large text and reduced motion on a narrow screen', (
    t,
  ) async {
    final store = await open(t, width: 320, scale: 1.35, reduced: true);
    store.toggleEnglish(true);
    await t.pumpAndSettle();
    await tap(t, find.byKey(const Key('rounds-10')));
    await tap(t, find.byKey(const Key('level-2')));
    expect(find.textContaining('AI trials'), findsNothing);
    expect(find.textContaining('Monte Carlo'), findsNothing);
    await tap(t, find.text('Start match'));
    for (var n = 1; n <= 10; n++) {
      expect(find.text('Round $n / 10'), findsOneWidget);
      expect(status(t), 'AI answer locked');
      final panel = t.widget<AnswerPanel>(find.byType(AnswerPanel));
      await tap(t, find.byKey(Key('choice-${panel.question.correct}')));
      expect(status(t), startsWith('AI chose '));
      expect(find.byType(Note), findsNothing);
      expect(find.byType(WorkedSolution), findsOneWidget);
      expect(find.byIcon(Icons.touch_app_rounded), findsNothing);
      await tap(t, find.text(n == 10 ? 'View results' : 'Next round'));
    }
    expect(find.text('You answered 10 out of 10 correctly.'), findsOneWidget);
    expect(store.activity.games, 1);
    await tap(t, find.text('Change level'));
    expect(find.text('Number of questions'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
