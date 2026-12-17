import 'package:flutter/gestures.dart' show PointerDeviceKind;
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
  final pet = find.byKey(const Key('emberlyn-pet'));
  final bubble = find.byKey(const Key('emberlyn-bubble'));
  String? state(WidgetTester t) => t.widget<Semantics>(pet).properties.value;
  String asset(WidgetTester t) {
    final sprite = t.widget<Image>(
      find.descendant(of: pet, matching: find.byType(Image)),
    );
    return ((sprite.image as ResizeImage).imageProvider as AssetImage)
        .assetName;
  }

  Future<LearningStore> open(WidgetTester t, {bool reduce = false}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: reduce);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    return store;
  }

  testWidgets('a failed resize keeps the same sprite and animation', (t) async {
    await open(t);
    final target = find.descendant(of: pet, matching: find.byType(Image));
    final sprite = t.widget<Image>(target);
    final retry = sprite.errorBuilder!(
      t.element(target),
      StateError('resize unavailable'),
      null,
    ) as Image;
    expect(retry.image, (sprite.image as ResizeImage).imageProvider);
    expect(retry.frameBuilder, same(sprite.frameBuilder));
    expect(retry.frameBuilder, isNotNull);
    expect(retry.errorBuilder, isNull);
  });

  testWidgets('an expression change keeps the decoded body mounted', (t) async {
    await open(t);
    final image = find.descendant(of: pet, matching: find.byType(Image));
    final original = t.element(image);
    for (final correct in [true, false]) {
      EmberlynAnswer(correct).dispatch(t.element(pet));
      await t.pump();
      for (var frame = 0; frame < 20; frame++) {
        expect(t.element(image), same(original));
        await t.pump(const Duration(milliseconds: 110));
      }
    }
  });

  testWidgets('tap and double tap have distinct, temporary reactions', (
    t,
  ) async {
    await open(t);
    expect(state(t), 'Memerhati');
    await t.tap(pet);
    await t.pump(const Duration(milliseconds: 350));
    expect(state(t), 'Gembira');
    expect(find.byKey(const ValueKey('emberlyn-happy-0')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('emberlyn-happy-3')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 610));
    expect(find.byKey(const ValueKey('emberlyn-happy-9')), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(state(t), 'Memerhati');
    await t.tap(pet);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(pet);
    await t.pump();
    expect(state(t), 'Marah');
    expect(asset(t), endsWith('_front.png'));
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 100));
      expect(asset(t), endsWith('_front.png'));
      expect(state(t), 'Marah');
    }
    await t.pump(const Duration(seconds: 2));
    expect(state(t), 'Memerhati');
    expect(asset(t), endsWith('_front.png'));
  });

  testWidgets('following, hold, dizzy drag, bounds and recovery across pages', (
    t,
  ) async {
    await open(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    final start = t.getCenter(pet);
    await mouse.moveTo(Offset(350, start.dy));
    await t.pump();
    expect(asset(t), endsWith('_front.png'));
    await t.pump(const Duration(milliseconds: 135));
    expect(asset(t), endsWith('_frontRight.png'));
    await t.pump(const Duration(milliseconds: 135));
    expect(asset(t), endsWith('_right.png'));
    final touch = await t.startGesture(start);
    await t.pump(const Duration(milliseconds: 600));
    expect(state(t), 'Diangkat');
    await touch.moveTo(const Offset(290, 345));
    await t.pump();
    expect(state(t), 'Pening');
    expect(t.getCenter(pet), const Offset(290, 345));
    await touch.moveTo(const Offset(600, 85));
    await t.pump();
    expect(t.getRect(pet).right, lessThanOrEqualTo(390));
    expect(t.getRect(pet).top, greaterThanOrEqualTo(64));
    await touch.up();
    await t.pump(const Duration(milliseconds: 250));
    expect(state(t), 'Pening');
    await t.pump(const Duration(seconds: 2));
    await mouse.moveTo(const Offset(50, 260));
    await t.pump();
    await t.pump(const Duration(milliseconds: 135));
    expect(asset(t), endsWith('_frontLeft.png'));
    await t.pump(const Duration(milliseconds: 135));
    expect(state(t), 'Memerhati');
    expect(asset(t), endsWith('_left.png'));
    final end = t.getCenter(pet);
    GoRouter.of(t.element(pet)).go('/duel');
    await t.pumpAndSettle();
    expect(t.getCenter(pet), end);
    t.view.physicalSize = const Size(320, 568);
    await t.pumpAndSettle();
    expect(t.getRect(pet).right, lessThanOrEqualTo(320));
    final returnToBar = await t.startGesture(t.getCenter(pet));
    await t.pump(const Duration(milliseconds: 600));
    await returnToBar.moveTo(const Offset(38, 35));
    await returnToBar.up();
    await t.pumpAndSettle();
    expect(t.getCenter(pet).dy, lessThan(64));
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'watching turns through eight views and holds the last direction',
    (t) async {
      await open(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      final touch = await t.startGesture(t.getCenter(pet));
      await t.pump(const Duration(milliseconds: 550));
      const center = Offset(195, 370);
      await touch.moveTo(center);
      await touch.up();
      await t.pump(const Duration(seconds: 2));
      expect(asset(t), endsWith('_front.png'));
      for (final (target, mid, end) in [
        (const Offset(140, 0), 'frontRight', 'right'),
        (const Offset(0, -140), 'backRight', 'back'),
        (const Offset(-140, 0), 'backLeft', 'left'),
        (const Offset(0, 140), 'frontLeft', 'front'),
      ]) {
        await mouse.moveTo(center + target);
        await t.pump();
        await t.pump(const Duration(milliseconds: 135));
        expect(asset(t), endsWith('_$mid.png'));
        await t.pump(const Duration(milliseconds: 135));
        expect(asset(t), endsWith('_$end.png'));
      }
      await mouse.moveTo(center + const Offset(-120, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 135));
      expect(asset(t), endsWith('_frontLeft.png'));
      await mouse.moveTo(center + const Offset(120, 0));
      await t.pump();
      expect(asset(t), endsWith('_frontLeft.png'));
      await t.pump(const Duration(milliseconds: 380));
      expect(asset(t), endsWith('_right.png'));
      await t.pump(const Duration(seconds: 2));
      expect(asset(t), endsWith('_right.png'));
    },
  );

  testWidgets(
    'ten seconds tracking, seven seconds whistling, then back to the latest mouse position',
    (t) async {
      await open(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      final center = t.getCenter(pet);
      await mouse.moveTo(center + const Offset(200, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(asset(t), endsWith('_right.png'));
      await t.pump(const Duration(milliseconds: 3700));
      await mouse.moveTo(center + const Offset(210, 20));
      await t.pump(const Duration(seconds: 4));
      await mouse.moveTo(center + const Offset(210, 0));
      await t.pump(const Duration(milliseconds: 1999));
      expect(state(t), 'Memerhati');
      expect(asset(t), endsWith('_right.png'));
      await t.pump(const Duration(milliseconds: 1));
      expect(state(t), 'Bersiul');
      await t.pump(const Duration(milliseconds: 500));
      expect(asset(t), endsWith('_front.png'));
      await mouse.moveTo(center + const Offset(200, 0));
      await t.pump(const Duration(seconds: 3));
      expect(state(t), 'Bersiul');
      expect(asset(t), endsWith('_front.png'));
      await mouse.moveTo(center + const Offset(120, 130));
      await t.pump(const Duration(milliseconds: 3499));
      expect(state(t), 'Bersiul');
      expect(asset(t), endsWith('_front.png'));
      await t.pump(const Duration(milliseconds: 1));
      expect(state(t), 'Memerhati');
      await t.pump(const Duration(milliseconds: 270));
      expect(asset(t), endsWith('_frontRight.png'));
      await mouse.moveTo(center + const Offset(0, 190));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(asset(t), endsWith('_front.png'));
      await t.pump(const Duration(milliseconds: 9430));
      expect(state(t), 'Bersiul');
    },
  );

  testWidgets('the latest mouse position survives an answer reaction', (
    t,
  ) async {
    await open(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(pet) + const Offset(0, 190));
    await t.pump(const Duration(seconds: 6));
    EmberlynAnswer(true).dispatch(t.element(pet));
    await t.pump();
    await mouse.moveTo(t.getCenter(pet) + const Offset(190, 0));
    await t.pump(const Duration(milliseconds: 550));
    expect(state(t), 'Gembira');
    expect(asset(t), endsWith('_front.png'));
    await t.pump(const Duration(milliseconds: 850));
    await t.pump(const Duration(milliseconds: 300));
    expect(state(t), 'Memerhati');
    expect(asset(t), endsWith('_right.png'));
    await t.pump(const Duration(milliseconds: 3699));
    expect(state(t), 'Memerhati');
    await t.pump(const Duration(milliseconds: 1));
    expect(state(t), 'Bersiul');
  });

  testWidgets(
    'leaving pauses tracking and answering does not extend the whistle',
    (t) async {
      await open(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      final target = t.getCenter(pet) + const Offset(170, 0);
      await mouse.addPointer();
      await mouse.moveTo(target);
      await t.pump(const Duration(seconds: 4));
      await mouse.removePointer();
      await t.pump(const Duration(seconds: 2));
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(target + const Offset(1, 0));
      await t.pump(const Duration(milliseconds: 5999));
      expect(state(t), 'Memerhati');
      await t.pump(const Duration(milliseconds: 1));
      expect(state(t), 'Bersiul');
      await t.pump(const Duration(seconds: 2));
      EmberlynAnswer(false).dispatch(t.element(pet));
      await t.pump();
      expect(state(t), 'Sedih');
      await t.pump(const Duration(seconds: 2));
      expect(state(t), 'Bersiul');
      await t.pump(const Duration(seconds: 3));
      expect(state(t), 'Memerhati');
      await t.pump(const Duration(milliseconds: 300));
      expect(asset(t), endsWith('_right.png'));
    },
  );

  testWidgets('whistle, translated tips, close and persistent visibility', (
    t,
  ) async {
    final store = await open(t, reduce: true);
    final router = GoRouter.of(t.element(pet));
    router.go('/lesson/3');
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 7));
    expect(state(t), 'Bersiul');
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(bubble, findsOneWidget);
    expect(
      find.descendant(of: bubble, matching: find.textContaining('pelengkap')),
      findsOneWidget,
    );
    store.toggleEnglish(true);
    await t.pumpAndSettle();
    expect(
      find.descendant(of: bubble, matching: find.textContaining('complement')),
      findsOneWidget,
    );
    await t.tap(find.byTooltip('Dismiss tip'));
    await t.pumpAndSettle();
    expect(bubble, findsNothing);
    router.go('/settings');
    await t.pumpAndSettle();
    final option = find.byKey(const Key('emberlyn-switch'));
    await t.ensureVisible(option);
    await t.pumpAndSettle();
    await t.tap(option);
    await t.pumpAndSettle();
    expect(pet, findsNothing);
    final restored = LearningStore(await SharedPreferences.getInstance());
    addTearDown(restored.dispose);
    expect(restored.showEmberlyn, isFalse);
    await t.pump(const Duration(seconds: 65));
    expect(bubble, findsNothing);
    await t.tap(option);
    await t.pumpAndSettle();
    expect(pet, findsOneWidget);
    for (final path in [
      '/',
      '/quiz',
      '/bank',
      '/progress',
      '/account',
      '/lab',
      '/duel',
      '/lesson/4',
    ]) {
      router.go(path);
      await t.pumpAndSettle();
      expect(pet, findsOneWidget, reason: path);
      expect(t.takeException(), isNull, reason: path);
    }
  });
}
