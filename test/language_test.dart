import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mathhub/content.dart';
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

  test('questions, hints, word choices and steps have both languages', () {
    final questions = [
      ...bank,
      ...quiz,
      for (int module = 0; module < checkpoints.length; module++)
        for (int attempt = 0; attempt <= 12; attempt++)
          lessonCheck(module, attempt),
      for (final budget in [12, 100, 1200])
        for (int i = 0; i < 10; i++)
          RoundData.generate(i, budget, Random(i)).item,
    ];
    for (final q in questions) {
      for (final (ms, en) in [
        q.prompt,
        q.hint,
        for (final s in q.steps) (s.ms, s.en),
      ]) {
        expect(ms.trim(), isNotEmpty, reason: q.prompt.$1);
        expect(en.trim(), isNotEmpty, reason: q.prompt.$2);
        expect(en, isNot(ms), reason: q.prompt.$1);
      }
      for (final (i, choice) in q.choices.indexed) {
        if (!choice.contains(RegExp('[a-zA-Z]{2,}'))) continue;
        expect(q.choice(i, false), isNot(q.choice(i, true)), reason: choice);
        for (final english in [false, true]) {
          expect(q.choice(i, english), isNotEmpty);
          expect(q.choice(i, english), isNot(contains('|')));
        }
      }
    }
  });

  Future<LearningStore> open(WidgetTester t, String path) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Workspace))).go(path);
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> switchLanguage(WidgetTester t, bool english) async {
    await tap(t, find.byType(PopupMenuButton<bool>));
    await tap(
      t,
      find.widgetWithText(PopupMenuItem<bool>, english ? 'BI' : 'BM'),
    );
    expect(find.byTooltip(english ? 'Language' : 'Bahasa'), findsOneWidget);
  }

  List<String> lines(WidgetTester t, Finder parent) => t
      .widgetList<MathCopy>(
        find.descendant(of: parent, matching: find.byType(MathCopy)),
      )
      .map((line) => line.value)
      .toList();

  void checkSteps(WidgetTester t, Question q, bool en) {
    final panel = find.byType(WorkedSolution);
    final text = lines(t, panel);
    expect(find.text(en ? 'Worked solution' : 'Jalan kerja'), findsOneWidget);
    expect(
      text,
      containsAllInOrder([for (final s in q.steps) en ? s.en : s.ms]),
    );
    for (final s in q.steps) {
      expect(text, isNot(contains(en ? s.ms : s.en)));
    }
    expect(t.widget<WorkedSolution>(panel).answer, q.choice(q.correct, en));
  }

  for (final path in ['/bank', '/quiz', '/duel']) {
    testWidgets(
      '$path preserves open hints, selections and solutions across BM/BI',
      (t) async {
        final store = await open(t, path);
        if (path == '/bank') await tap(t, find.text(bank.first.prompt.$1));
        if (path == '/duel') await tap(t, find.text('Mula perlawanan'));
        if (path == '/quiz') {
          await tap(t, find.byKey(const Key('choice-0')));
          await tap(t, find.text('Soalan seterusnya'));
        }
        final panel = find.byType(AnswerPanel);
        final q = t.widget<AnswerPanel>(panel).question;
        await tap(t, find.byKey(const Key('hint')));
        for (final en in [false, true]) {
          if (en) await switchLanguage(t, en);
          final text = lines(t, panel);
          expect(text, contains(q.prompt.inLanguage(en)));
          expect(text, contains(q.hint.inLanguage(en)));
          expect(text, isNot(contains(q.hint.inLanguage(!en))));
          expect(
            text,
            containsAllInOrder([for (int i = 0; i < 4; i++) q.choice(i, en)]),
          );
          expect(find.byType(WorkedSolution), findsNothing);
        }
        final pick = (q.correct + 1) % 4;
        await tap(t, find.byKey(Key('choice-$pick')));
        checkSteps(t, q, true);
        if (path == '/duel') {
          expect(find.textContaining('AI chose '), findsOneWidget);
        }
        await switchLanguage(t, false);
        expect(t.widget<AnswerPanel>(panel).question, same(q));
        expect(t.widget<AnswerPanel>(panel).selected, pick);
        checkSteps(t, q, false);
        expect(store.activity.draft, path == '/quiz' ? [0] : isEmpty);
        if (path == '/bank') expect(store.activity.practice, hasLength(1));
        if (path == '/duel') {
          expect(find.text('LAWAN'), findsOneWidget);
          expect(find.textContaining('AI pilih '), findsOneWidget);
          expect(find.textContaining('AI chose '), findsNothing);
        }
      },
    );
  }

  testWidgets('coin tree uses the same picks when G/A change to H/T', (
    t,
  ) async {
    await open(t, '/lesson/2');
    expect(find.textContaining('SP 13.2'), findsOneWidget);
    await tap(t, find.text('Cuba aktiviti'));
    await tap(t, find.widgetWithText(FilterChip, 'GA'));
    await switchLanguage(t, true);
    expect(find.textContaining('LS 13.2'), findsOneWidget);
    expect(
      t.widget<FilterChip>(find.widgetWithText(FilterChip, 'HT')).selected,
      isTrue,
    );
    await tap(t, find.widgetWithText(FilterChip, 'TH'));
    await tap(t, find.text('Check answer'));
    final solution = find.byType(WorkedSolution);
    expect(t.widget<WorkedSolution>(solution).answer, '{HT, TH}');
    await switchLanguage(t, false);
    expect(t.widget<WorkedSolution>(solution).answer, '{GA, AG}');
    await tap(t, find.text('Uji kefahaman'));
    await tap(t, find.byKey(const Key('hint')));
    await switchLanguage(t, true);
    final q = checkpoints[1];
    expect(lines(t, find.byType(AnswerPanel)), contains(q.hint.$2));
    await tap(t, find.byKey(Key('choice-${q.correct}')));
    await switchLanguage(t, false);
    checkSteps(t, q, false);
    await tap(t, find.text('Soalan lain'));
    await tap(t, find.byKey(const Key('hint')));
    await switchLanguage(t, true);
    final retry = lessonCheck(1, 1);
    expect(
      lines(t, find.byType(AnswerPanel)),
      containsAll([retry.prompt.$2, retry.hint.$2]),
    );
    await tap(t, find.byKey(Key('choice-${retry.correct}')));
    checkSteps(t, retry, true);
  });

  testWidgets(
    'notes, simulation, progress and account use the current locale',
    (t) async {
      await open(t, '/');
      expect(find.text('Modul pembelajaran'), findsOneWidget);
      await switchLanguage(t, true);
      await tap(t, find.text('Notes'));
      expect(find.text('Quick notes'), findsOneWidget);
      for (final unit in units) {
        expect(lines(t, find.byType(AlertDialog)), contains(unit.idea.$2));
      }
      await tap(t, find.text('Close'));
      final router = GoRouter.of(t.element(find.byType(Workspace)));
      router.go('/lab');
      await t.pumpAndSettle();
      await tap(t, find.byKey(const Key('run-25')));
      expect(find.text('25 trials'), findsOneWidget);
      await switchLanguage(t, false);
      expect(find.text('25 cubaan'), findsOneWidget);
      expect(find.text('Heads'), findsNothing);
      expect(find.text('Gambar'), findsWidgets);
      await tap(t, find.text('Kemajuan'));
      expect(find.text('Kemajuan saya'), findsOneWidget);
      await switchLanguage(t, true);
      expect(find.text('Learning analytics'), findsOneWidget);
      await tap(t, find.byTooltip('Account'));
      expect(find.text('MathHUB account'), findsOneWidget);
      await switchLanguage(t, false);
      expect(find.text('Akaun MathHUB'), findsOneWidget);
      expect(find.text('Kata laluan'), findsWidgets);
    },
  );

  testWidgets(
    'past quiz reviews translate the chosen and correct text answers',
    (t) async {
      final store = await open(t, '/progress');
      for (int i = 0; i < quiz.length; i++) {
        store.answerQuiz(i, 0);
      }
      await t.pumpAndSettle();
      await switchLanguage(t, true);
      await tap(t, find.text('${store.activity.best}/8'));
      final review = find.byWidgetPredicate((w) => w is Review && w.index == 1);
      await t.scrollUntilVisible(
        review,
        350,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.pumpAndSettle();
      expect(
        lines(t, review),
        containsAll([
          'Your answer • Always increases',
          'Answer  •  Approaches 0.5',
        ]),
      );
      store.toggleEnglish(false);
      await t.pumpAndSettle();
      expect(
        lines(t, review),
        containsAll([
          'Jawapan anda • Sentiasa meningkat',
          'Jawapan  •  Menghampiri 0.5',
        ]),
      );
      expect(store.activity.attempts, hasLength(1));
    },
  );
}
