import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/emberlyn_motion.dart';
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
  final drawing = find.descendant(of: pet, matching: find.byType(Image));
  // Compare the sprite's local axes, independent of hearts/stars painted
  // outside the face and the intentional roll of the character.
  void checkScale(WidgetTester t) {
    final box = t.renderObject<RenderBox>(drawing);
    final origin = box.localToGlobal(Offset.zero);
    for (final axis in [const Offset(1, 0), const Offset(0, 1)]) {
      expect((box.localToGlobal(axis) - origin).distance, closeTo(1, 1e-5));
    }
  }

  Future<void> open(WidgetTester t, double width) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
  }

  for (final width in [390.0, 1240.0]) {
    testWidgets('correct answer has two smooth, bounded jumps at $width', (
      t,
    ) async {
      await open(t, width);
      final rest = t.getCenter(drawing).dy;
      final size = t.getSize(pet).height;
      final limit = size * 16 / (width < 600 ? 225 : 100);
      EmberlynAnswer(true).dispatch(t.element(pet));
      await t.pump();
      final samples = <double>[];
      for (var i = 0; i < 70; i++) {
        await t.pump(const Duration(milliseconds: 20));
        checkScale(t);
        samples.add(rest - t.getCenter(drawing).dy);
      }
      final peaks = [
        for (var i = 1; i < samples.length - 1; i++)
          if (samples[i] > samples[i - 1] && samples[i] >= samples[i + 1])
            samples[i],
      ];
      expect(peaks, hasLength(2));
      expect(peaks.first, closeTo(limit, .1));
      expect(peaks.last, closeTo(limit * .75, .1));
      expect(samples.last, closeTo(0, .01));
      for (var i = 1; i < samples.length; i++) {
        expect((samples[i] - samples[i - 1]).abs(), lessThan(limit * .2));
      }
    });
  }

  testWidgets('sad tilt moves between drawings and stops for reduced motion', (
    t,
  ) async {
    await open(t, 390);
    EmberlynAnswer(false).dispatch(t.element(pet));
    await t.pump();
    await t.pump(const Duration(milliseconds: 190));
    final before = t.getTopLeft(drawing);
    await t.pump(const Duration(milliseconds: 20));
    expect(t.getTopLeft(drawing), isNot(before));
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await t.pump();
    final still = t.getTopLeft(drawing);
    await t.pump(const Duration(milliseconds: 500));
    expect(t.getTopLeft(drawing), still);
    expect(t.widget<Semantics>(pet).properties.value, 'Sedih');
    await t.pump(const Duration(seconds: 2));
    expect(t.widget<Semantics>(pet).properties.value, 'Memerhati');
  });

  String? mood(WidgetTester t) => t.widget<Semantics>(pet).properties.value;

  testWidgets('hair trails a jump, pleats flare on landing and settle', (
    t,
  ) async {
    await open(t, 390);
    await t.runAsync(
      () => precacheImage(t.widget<Image>(drawing).image, t.element(pet)),
    );
    await t.pump();
    final art = find.descendant(
      of: pet,
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is EmberlynMotion,
      ),
    );
    EmberlynDrape drape() =>
        (t.widget<CustomPaint>(art).painter! as EmberlynMotion).drape;
    expect(
      (t.widget<CustomPaint>(art).painter! as EmberlynMotion).directPaint,
      isTrue,
    );
    EmberlynAnswer(true).dispatch(t.element(pet));
    await t.pump();
    final rest = drape();
    await t.pump(const Duration(milliseconds: 180));
    final rising = drape();
    expect(rising.fall, greaterThan(1));
    expect(rising.flutter.abs(), greaterThan(.2));
    await t.pump(const Duration(milliseconds: 430));
    final landing = drape();
    expect(landing.fall, lessThan(-1));
    expect(landing.spread, greaterThan(rising.spread));
    expect(landing.skirt, isNot(rising.skirt));
    expect(landing.bounce, isNot(rising.bounce));
    await t.pump(const Duration(milliseconds: 790));
    expect(drape(), rest);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await t.pump();
    expect(art, findsNothing);
    expect(drawing, findsOneWidget);
  });

  for (final width in [390.0, 1240.0]) {
    testWidgets(
      'whistling faces forward on both sides of the screen at $width',
      (t) async {
        await open(t, width);
        // Reset the idle clock after the page's entrance animation.
        await t.tapAt(const Offset(2, 2));
        await t.pump(const Duration(seconds: 7));
        for (var i = 0; i < 12; i++) {
          expect(mood(t), 'Bersiul');
          final image = t.widget<Image>(drawing).image as ResizeImage;
          expect(
            (image.imageProvider as AssetImage).assetName,
            'assets/art/emberlyn_front.png',
          );
          await t.pump(const Duration(milliseconds: 160));
        }
        await t.pump(const Duration(milliseconds: 100));
        expect(mood(t), 'Memerhati');
      },
    );
  }

  testWidgets('idle breathing and whistling keep the feet near their anchor', (
    t,
  ) async {
    await open(t, 390);
    final initial = t.getTopLeft(drawing);
    final feet = t.getBottomLeft(drawing);
    await t.pump(const Duration(milliseconds: 1300));
    await t.pump(const Duration(milliseconds: 900));
    expect(mood(t), 'Memerhati');
    expect(t.getTopLeft(drawing), isNot(initial));
    expect((t.getBottomLeft(drawing) - feet).distance, lessThan(2));
    await t.pump(const Duration(milliseconds: 4900));
    expect(mood(t), 'Bersiul');
    await t.pump(const Duration(milliseconds: 320));
    final first = t.getTopLeft(drawing);
    await t.pump(const Duration(milliseconds: 16));
    expect(t.getTopLeft(drawing), isNot(first));
    await t.pump(const Duration(seconds: 2));
    expect(mood(t), 'Memerhati');
  });

  testWidgets(
    'angry shake moves within a drawing and drag release keeps its phase',
    (t) async {
      await open(t, 1240);
      await t.tap(pet);
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(pet);
      await t.pump();
      await t.pump(const Duration(milliseconds: 340));
      expect(mood(t), 'Marah');
      final point = t.getCenter(drawing);
      await t.pump(const Duration(milliseconds: 16));
      expect((t.getCenter(drawing) - point).distance, inExclusiveRange(.1, 2));
      await t.pump(const Duration(seconds: 2));

      final touch = await t.startGesture(t.getCenter(pet));
      await t.pump(const Duration(milliseconds: 550));
      expect(mood(t), 'Diangkat');
      await t.pump(const Duration(milliseconds: 210));
      expect(t.getCenter(drawing).dy, lessThan(t.getCenter(pet).dy));
      await touch.moveTo(const Offset(550, 420));
      await t.pump();
      for (var i = 0; i < 99; i++) {
        await t.pump(const Duration(milliseconds: 20));
        checkScale(t);
      }
      expect(mood(t), 'Pening');
      final beforeDrop = t.getTopLeft(drawing);
      await touch.up();
      await t.pump();
      expect((t.getTopLeft(drawing) - beforeDrop).distance, lessThan(.1));
      await t.pump(const Duration(milliseconds: 450));
      expect(mood(t), 'Pening');
      await t.pump(const Duration(seconds: 2));
      expect(mood(t), 'Memerhati');
    },
  );

  testWidgets('reduced motion leaves idle and angry poses still', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await open(t, 390);
    final initial = t.getTopLeft(drawing);
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(milliseconds: 900));
    expect(t.getTopLeft(drawing), initial);
    await t.tap(pet);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(pet);
    await t.pump();
    await t.pump(const Duration(milliseconds: 330));
    expect(mood(t), 'Marah');
    expect(t.getTopLeft(drawing), initial);
    await t.pump(const Duration(seconds: 2));
    expect(mood(t), 'Memerhati');
  });

  testWidgets(
    'held motion continues until release and a late drop settles smoothly',
    (t) async {
      await open(t, 390);
      final touch = await t.startGesture(t.getCenter(pet));
      await t.pump(const Duration(milliseconds: 550));
      await t.pump(const Duration(milliseconds: 1800));
      final before = t.getTopLeft(drawing);
      await t.pump(const Duration(milliseconds: 120));
      expect(mood(t), 'Diangkat');
      expect((t.getTopLeft(drawing) - before).distance, greaterThan(.1));
      await touch.moveTo(const Offset(220, 350));
      await t.pump();
      await t.pump(const Duration(milliseconds: 1690));
      final atDrop = t.getTopLeft(drawing);
      await touch.up();
      await t.pump();
      expect((t.getTopLeft(drawing) - atDrop).distance, lessThan(.1));
      await t.pump(const Duration(milliseconds: 300));
      expect(mood(t), 'Pening');
      await t.pump(const Duration(seconds: 2));
      expect(mood(t), 'Memerhati');
    },
  );

  testWidgets('a new response interrupts a reaction without a stale reset', (
    t,
  ) async {
    await open(t, 390);
    EmberlynAnswer(true).dispatch(t.element(pet));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1150));
    EmberlynAnswer(false).dispatch(t.element(pet));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    expect(mood(t), 'Sedih');
    await t.pump(const Duration(milliseconds: 1200));
    expect(mood(t), 'Memerhati');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 20));
    expect(t.takeException(), isNull);
  });
}
