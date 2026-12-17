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
  test(
    'each question contributes once to the correct course unit and skill',
    () {
      final a = Activity();
      expect(StudyReport(a, bank).mistakes(), isEmpty);
      for (final (index, q) in bank.indexed) {
        expect(StudySkill.practiceSkills[index].unit, index ~/ 6);
        a.practice['row-$index'] = PracticeAnswer(index, (q.correct + 1) % 4);
      }
      for (final i in quiz.asMap().keys) {
        expect(StudySkill.quizSkills[i].unit, i ~/ 2);
      }
      a.add('quiz-test', [for (final q in quiz) q.correct]);
      a.draft.add(0);
      final report = StudyReport(a, bank);
      expect(report.overall.total, 32);
      expect(report.overall.errors, 24);
      expect(report.bySkill.values.fold<int>(0, (n, s) => n + s.total), 32);
      expect(report.byUnit.map((s) => s.total), [8, 8, 8, 8]);
      expect(
        StudyReport(a, bank, source: AnswerSource.quizOnly).mistakes(),
        isEmpty,
      );
      final stats = report.bySkill[StudySkill.frequency]!;
      expect(stats.questions.where((q) => q.index == 0), hasLength(2));
      expect(stats.questions.singleWhere((q) => q.isQuiz).errors, 0);
      expect(
        stats.questions.singleWhere((q) => !q.isQuiz && q.index == 0).errors,
        1,
      );
    },
  );

  void seed(LearningStore s) {
    for (final (id, misses, hits) in [(0, 3, 7), (12, 2, 1), (8, 1, 2)]) {
      for (int i = 0; i < misses + hits; i++) {
        s.recordPractice(id, (bank[id].correct + (i < misses ? 1 : 0)) % 4);
      }
    }
  }

  test(
    'ranking by count differs from rate and skips untouched skills',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      seed(store);
      final report = StudyReport(
        Activity.decode(store.activity.encode()),
        bank,
      );
      expect(report.mistakes().map((r) => r.errors), [3, 2, 1]);
      expect(report.mistakes().first.skill, StudySkill.frequency);
      expect(report.mistakes(byRate: true).first.skill, StudySkill.complement);
      expect(report.bySkill[StudySkill.changing]!.errorRate, isNull);
      final q = report.mistakes().first.questions.single;
      expect(q.picks, [7, 3, 0, 0]);
    },
  );

  Future<LearningStore> start(WidgetTester t, {double width = 390}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    seed(store);
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Workspace))).go('/progress');
    await t.pumpAndSettle();
    return store;
  }

  Finder key(String id) => find.byKey(Key(id));
  String? mood(WidgetTester t) =>
      t.widget<Semantics>(key('emberlyn-pet')).properties.value;
  Future<void> tap(WidgetTester t, Finder target, {bool settle = true}) async {
    await Scrollable.ensureVisible(t.element(target), alignment: .38);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pump();
    if (settle) await t.pumpAndSettle();
  }

  testWidgets(
    'personal graph drills down, counts practice once and switches language',
    (t) async {
      final store = await start(t);
      expect(key('inspect-practice-0'), findsOneWidget);
      await tap(t, key('order-rate'));
      expect(key('inspect-practice-12'), findsOneWidget);
      await tap(t, key('skill-frequency'));
      await tap(t, key('inspect-practice-0'));
      expect(find.text('7 kali'), findsOneWidget);
      expect(find.text('3 kali'), findsOneWidget);
      await tap(t, find.text('Semak jalan kerja'));
      expect(find.byType(WorkedSolution), findsOneWidget);
      expect(find.text('Kurang tepat'), findsNothing);
      await tap(t, key('retry-mistake'));
      expect(
        find.byType(AnswerPanel).hitTestable(at: Alignment.topCenter),
        findsOneWidget,
      );
      await tap(t, key('choice-0'), settle: false);
      expect(mood(t), 'Gembira');
      expect(store.activity.practice.length, 17);
      await t.pump(const Duration(seconds: 2));
      await tap(t, key('back-to-skills'));
      expect(find.text('3 salah daripada 11 cubaan'), findsOneWidget);
      store.toggleEnglish(true);
      store.toggleDark();
      t.view.physicalSize = const Size(320, 770);
      t.platformDispatcher.textScaleFactorTestValue = 1.35;
      await t.pumpAndSettle();
      expect(find.text('Mistakes by skill'), findsOneWidget);
      await tap(t, key('inspect-practice-0'));
      await tap(t, key('retry-mistake'));
      await tap(t, key('choice-1'), settle: false);
      expect(mood(t), 'Sad');
      await t.pump(const Duration(seconds: 2));
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('quiz review retry does not write a grade or practice record', (
    t,
  ) async {
    final store = await start(t, width: 1200);
    for (final (i, q) in quiz.indexed) {
      store.answerQuiz(i, i == 1 ? 0 : q.correct);
    }
    await t.pumpAndSettle();
    await tap(t, key('source-quizOnly'));
    await tap(t, key('inspect-quiz-1'));
    await tap(t, key('retry-mistake'));
    await tap(t, key('choice-2'), settle: false);
    expect(mood(t), 'Gembira');
    expect(store.activity.best, 7);
    expect(store.activity.attempts, hasLength(1));
    expect(store.activity.practice, hasLength(16));
    expect(store.activity.draft, isEmpty);
    await t.pumpAndSettle();
  });

  testWidgets(
    'only a checked selection triggers the companion, including reduced motion',
    (t) async {
      final store = await start(t);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      GoRouter.of(t.element(find.byType(Workspace))).go('/lesson/2');
      await t.pumpAndSettle();
      await tap(t, find.text('Cuba aktiviti'));
      await tap(t, find.widgetWithText(FilterChip, 'GA'));
      expect(mood(t), 'Memerhati');
      await tap(t, find.text('Semak jawapan'), settle: false);
      expect(mood(t), 'Sedih');
      await t.pump(const Duration(seconds: 2));
      await tap(t, find.widgetWithText(FilterChip, 'AG'));
      await tap(t, find.text('Semak jawapan'), settle: false);
      expect(mood(t), 'Gembira');
      store.setShowEmberlyn(false);
      await t.pumpAndSettle();
      await tap(t, find.text('Uji kefahaman'));
      await tap(t, key('choice-0'));
      expect(key('emberlyn-pet'), findsNothing);
      expect(find.byType(WorkedSolution), findsOneWidget);
    },
  );
}
