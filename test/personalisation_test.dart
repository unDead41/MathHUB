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

  Future<LearningStore> start(WidgetTester t) async {
    SharedPreferences.setMockInitialValues({'mathhub.palette': 'unknown'});
    final store = LearningStore(await SharedPreferences.getInstance());
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, String label) async {
    final finder = find.text(label);
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  GoRouter router(WidgetTester t) =>
      GoRouter.of(t.element(find.byType(Workspace)));

  testWidgets(
    'palette and optional sounds persist independently of display mode',
    (t) async {
      final store = await start(t);
      expect(store.palette, HubPalette.ocean);
      expect(store.sounds, isFalse);
      await t.tap(find.byTooltip('Tetapan'));
      await t.pumpAndSettle();
      final colors = <Color>{};
      const malay = ['Biru laut', 'Hijau zamrud', 'Ungu lembut', 'Biru malam'];
      const english = ['Ocean Blue', 'Emerald', 'Lavender', 'Midnight'];
      for (final name in malay) {
        await tap(t, name);
        colors.add(
          Theme.of(t.element(find.byType(SettingsPage))).colorScheme.primary,
        );
      }
      expect(colors, hasLength(4));
      store.toggleEnglish(true);
      await t.pumpAndSettle();
      for (final name in english) {
        expect(find.text(name), findsOneWidget);
      }
      for (final name in malay) {
        expect(find.text(name), findsNothing);
      }
      store.toggleEnglish(false);
      await t.pumpAndSettle();
      await tap(t, 'Kesan bunyi');
      await tap(t, 'Gelap');
      final restored = LearningStore(await SharedPreferences.getInstance());
      addTearDown(restored.dispose);
      expect(restored.palette, HubPalette.midnight);
      expect(restored.dark, isTrue);
      expect(restored.sounds, isTrue);
      await tap(t, 'Kesan bunyi');
      expect(store.sounds, isFalse);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'the greeting emphasises the default and saved names on a narrow phone',
    (t) async {
      final store = await start(t);
      t.view.physicalSize = const Size(320, 700);
      await t.pumpAndSettle();

      void checkName(String name) {
        final greeting = t.widget<Text>(find.textContaining(', $name!'));
        final span =
            (greeting.textSpan! as TextSpan).children!.single as TextSpan;
        expect(span.text, '$name!');
        expect(greeting.style!.fontSize, closeTo(17 * 1.2, .01));
        expect(span.style!.fontSize, closeTo(23 * 1.2, .01));
        expect(
          span.style!.fontWeight!.value,
          greaterThanOrEqualTo(FontWeight.w800.value),
        );
        expect(t.takeException(), isNull);
      }

      checkName('PenggunaA');
      const name = 'Nur Aisyah Binti Abdul Rahman';
      store.saveProfile(
        StudentProfile(displayName: name, schoolForm: 2, avatar: 0),
      );
      await t.pumpAndSettle();
      checkName(name);
      store.toggleEnglish(true);
      await t.pumpAndSettle();
      checkName(name);
    },
  );

  testWidgets('avatar, greeting and profile stats come from the same learner', (
    t,
  ) async {
    final store = await start(t);
    expect(find.textContaining(', PenggunaA!'), findsOneWidget);
    expect(store.profile, isNull);
    store.saveProfile(
      StudentProfile(displayName: 'Aiman', schoolForm: 2, avatar: 3),
    );
    store.complete(0, checkpoints[0].correct);
    store.matchFinished(true);
    await t.pumpAndSettle();
    expect(find.textContaining(', PenggunaA!'), findsNothing);
    expect(find.textContaining(', Aiman!'), findsOneWidget);
    expect(t.widget<StudentAvatar>(find.byType(StudentAvatar)).avatar, 3);
    await tap(t, 'Kemajuan');
    expect(find.text('1/4 modul'), findsOneWidget);
    expect(find.text('1 kemenangan'), findsOneWidget);
    store.toggleEnglish(true);
    await t.pumpAndSettle();
    expect(find.text('1 win'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('each lesson retains its own accent under a custom theme', (
    t,
  ) async {
    final store = await start(t);
    store.setPalette(HubPalette.lavender);
    final colors = <Color>{};
    for (int i = 1; i <= 4; i++) {
      router(t).go('/lesson/$i');
      await t.pumpAndSettle();
      expect(find.text('Modul 13.$i'), findsOneWidget);
      colors.add(Theme.of(t.element(find.byType(Lesson))).colorScheme.primary);
    }
    expect(colors, hasLength(4));
    expect(t.takeException(), isNull);
  });

  testWidgets('shimmer only covers empty progress while fetching', (t) async {
    final store = await start(t);
    store.syncing = true;
    router(t).go('/progress');
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel('Memuatkan kemajuan'), findsOneWidget);
    store.answerQuiz(0, 0);
    await t.pumpAndSettle();
    expect(find.byType(ProgressPage), findsOneWidget);
    expect(find.bySemanticsLabel('Memuatkan kemajuan'), findsNothing);
  });
}
