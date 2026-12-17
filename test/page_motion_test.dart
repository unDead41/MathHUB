import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

  testWidgets(
    'rapid navigation replaces the page but retains the navigation bar',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1440, 950);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      final shell = t.element(find.byType(Workspace));
      final router = GoRouter.of(shell);
      for (final (path, type) in [
        ('/lab', Lab),
        ('/duel', DuelPage),
        ('/quiz', QuizPage),
        ('/bank', BankPage),
        ('/progress', ProgressPage),
        ('/settings', SettingsPage),
        ('/account', AccountPage),
        for (int i = 1; i <= 4; i++) ('/lesson/$i', Lesson),
        ('/', Home),
      ]) {
        router.go(path);
        await t.pump();
        await t.pump(const Duration(milliseconds: 32));
        expect(find.byType(type), findsOneWidget, reason: path);
        expect(find.byType(PageBody), findsOneWidget, reason: path);
        expect(t.element(find.byType(Workspace)), same(shell));
      }
      await t.pumpAndSettle();
      expect(find.byType(Home), findsOneWidget);
    },
  );

  testWidgets(
    'Simulation handles an immediate first visit with a fresh trial',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(MathHub(store: store));
      // Do not settle: navigate as soon as the first frame accepts input.
      for (int i = 0; i < 10 && find.byType(Home).evaluate().isEmpty; i++) {
        await t.pump();
      }
      expect(find.byType(Home), findsOneWidget);
      final nav = find.text('Simulasi').last;
      await t.tap(nav);
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      expect(find.byType(Lab, skipOffstage: false), findsOneWidget);
      expect(find.byType(PageBody), findsOneWidget);
      expect(find.byType(TextFormField, skipOffstage: false), findsNothing);
      final run = find.byKey(const Key('run-25'));
      expect(run, findsOneWidget);
      expect(find.text('0 cubaan'), findsOneWidget);
      await t.ensureVisible(run);
      await t.tap(run);
      await t.pumpAndSettle();
      expect(find.text('25 cubaan'), findsOneWidget);
      await t.tap(find.text('Belajar').last);
      await t.pumpAndSettle();
      expect(find.byType(Lab, skipOffstage: false), findsNothing);
      expect(find.byType(TextFormField, skipOffstage: false), findsNothing);
      expect(find.byType(ChoiceChip, skipOffstage: false), findsNothing);
    },
  );

  testWidgets(
    'full motion keeps page timing even when the system shortens animations',
    (t) async {
      SharedPreferences.setMockInitialValues({'mathhub.motion': 'full'});
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      GoRouter.of(t.element(find.byType(Workspace))).go('/settings');
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 90));
      final opacity = find
          .descendant(of: find.byType(PageBody), matching: find.byType(Opacity))
          .first;
      expect(t.widget<Opacity>(opacity).opacity, inExclusiveRange(.62, 1));
      await t.pump(const Duration(milliseconds: 160));
      expect(t.widget<Opacity>(opacity).opacity, 1);
      await t.pumpAndSettle();
    },
  );

  testWidgets('arrival runs once per step and respects reduced motion', (
    t,
  ) async {
    Future<void> show(int step, {bool reduce = false}) => t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: PageBody(scrollKey: step, children: [Text('Step $step')]),
        ),
      ),
    );
    double opacity() => t
        .widget<Opacity>(
          find.descendant(
            of: find.byType(PageBody),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    await show(1);
    final initial = opacity();
    expect(initial, inExclusiveRange(0, 1));
    await t.pump();
    await t.pump(const Duration(milliseconds: 95));
    expect(opacity(), inExclusiveRange(initial, 1));
    await t.pump(const Duration(milliseconds: 150));
    expect(opacity(), 1);
    await show(1);
    expect(opacity(), 1);
    await show(2);
    expect(opacity(), initial);
    await show(2, reduce: true);
    expect(opacity(), 1);
    await show(3, reduce: true);
    expect(opacity(), 1);
    await t.pumpAndSettle();
    expect(find.text('Step 3'), findsOneWidget);
  });
}
