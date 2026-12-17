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
  test('no phantom scores, complete quizzes and practice grouped by topic and level', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = LearningStore(prefs);
    addTearDown(s.dispose);
    s.complete(0, checkpoints.first.correct);
    s.answerQuiz(0, quiz.first.correct);
    final empty = StudyReport(s.activity, bank);
    expect(empty.overall.rate, isNull);
    expect(empty.reviewUnit, isNull);
    for (int i = 1; i < quiz.length; i++) {
      s.answerQuiz(i, i == 3 ? (quiz[i].correct + 1) % 4 : quiz[i].correct);
    }
    s.recordPractice(13, (bank[13].correct + 1) % 4);
    s.recordPractice(13, bank[13].correct);
    s.recordPractice(23, bank[23].correct);
    final all = StudyReport(s.activity, bank);
    expect(all.overall.correct, 9);
    expect(all.overall.total, 11);
    expect(all.byUnit.map((a) => a.total), [2, 2, 4, 3]);
    expect(all.reviewUnit, 1);
    expect(all.byLevel.map((a) => a.total), [2, 0, 1]);
    expect(all.questionsTried.length, 2);
    final practice = StudyReport(
      s.activity,
      bank,
      source: AnswerSource.practiceOnly,
    );
    expect(practice.reviewUnit, 2);
    expect(practice.byUnit[0].rate, isNull);
    final quizzed = StudyReport(
      s.activity,
      bank,
      source: AnswerSource.quizOnly,
    );
    expect(quizzed.overall.total, 8);
    expect(quizzed.overall.correct, 7);
    expect(s.activity.pendingPractice, isEmpty);
    expect(() => s.recordPractice(24, 0), throwsFormatException);
    expect(() => s.recordPractice(0, 4), throwsFormatException);
    final again = LearningStore(prefs);
    addTearDown(again.dispose);
    expect(StudyReport(again.activity, bank).overall.correct, 9);
    expect(again.activity.practice.length, 3);
    final legacy = Activity.decode(
      '{"results":{"lesson-1":[2]},"pending":[],"draft":[1]}',
    );
    expect(legacy.practice, isEmpty);
    expect(legacy.count, 1);
    expect(legacy.draft, [1]);
  });

  test(
    'display names are optional until profile creation and validated on save',
    () {
      for (final name in ['   ', 'a\nb', 'x' * 33]) {
        expect(
          () => StudentProfile(displayName: name, schoolForm: 2, avatar: 3),
          throwsFormatException,
        );
      }
      expect(
        () => StudentProfile(displayName: 'A', schoolForm: 6, avatar: 3),
        throwsFormatException,
      );
      expect(
        () => StudentProfile(displayName: 'A', schoolForm: 5, avatar: -1),
        throwsFormatException,
      );
      expect(
        StudentProfile(
          displayName: '  Ari  ',
          schoolForm: 1,
          avatar: 0,
        ).displayName,
        'Ari',
      );
    },
  );

  testWidgets(
    'a guest can save a profile, practise, filter and open a suggested lesson',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = LearningStore(prefs);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 820);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(MathHub(store: s));
      await t.pumpAndSettle();
      Future<void> go(String dest) async {
        GoRouter.of(t.element(find.byType(Workspace))).go(dest);
        await t.pumpAndSettle();
      }

      Future<void> tap(Finder f) async {
        await t.ensureVisible(f.first);
        await t.pumpAndSettle();
        await t.tap(f.first);
        await t.pumpAndSettle();
      }

      Future<void> hit(String key) => tap(find.byKey(Key(key)));
      await go('/progress');
      await hit('edit-profile');
      await hit('save-profile');
      expect(s.profile, isNull);
      await t.enterText(find.byKey(const Key('display-name')), 'Nia');
      await hit('avatar-4');
      await hit('school-form');
      await tap(find.text('Tingkatan 5').last);
      await hit('save-profile');
      expect(s.profile?.avatar, 4);
      expect(s.profile?.schoolForm, 5);
      expect(find.text('Nia'), findsWidgets);
      await go('/bank');
      await tap(find.text(bank.first.prompt.$1));
      await hit('choice-${(bank.first.correct + 1) % 4}');
      expect(s.activity.practice.length, 1);
      await go('/progress');
      expect(find.text('0 daripada 1 betul'), findsOneWidget);
      await hit('source-quizOnly');
      expect(find.text('Buka kuiz'), findsOneWidget);
      await hit('source-practiceOnly');
      expect(find.text('Belum dicuba'), findsWidgets);
      s.toggleEnglish(true);
      s.toggleDark();
      t.view.physicalSize = const Size(320, 750);
      t.platformDispatcher.textScaleFactorTestValue = 1.35;
      await t.pumpAndSettle();
      expect(find.text('0 of 1 correct'), findsOneWidget);
      expect(find.text('By difficulty'), findsOneWidget);
      await hit('review-suggestion');
      expect(s.activity.lastUnit, 0);
      expect(t.takeException(), isNull);
      final again = LearningStore(prefs);
      expect(again.profile?.displayName, 'Nia');
      expect(again.activity.practice.length, 1);
      again.dispose();
    },
  );
}
