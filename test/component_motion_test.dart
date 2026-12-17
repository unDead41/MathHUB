import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/icon_motion.dart';
import 'package:mathhub/shared/widgets/app_motion.dart';

void main() {
  const face = Key('face');
  const surface = Key('surface');
  Future<void> mount(
    WidgetTester t,
    Widget child, {
    bool reduce = false,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tick(WidgetTester t, int ms) async {
    await t.pump();
    await t.pump(Duration(milliseconds: ms));
  }

  testWidgets(
    'hover lifts a card, a press compresses it and scrolling cancels activation',
    (t) async {
      var taps = 0;
      await mount(
        t,
        SizedBox(
          width: 260,
          height: 240,
          child: ListView(
            children: [
              AppInteractiveMotion(
                key: surface,
                entrance: null,
                hoverOffset: const Offset(0, -.05),
                child: InkWell(
                  onTap: () => taps++,
                  child: const SizedBox(key: face, height: 100, width: 260),
                ),
              ),
              const SizedBox(height: 700),
            ],
          ),
        ),
      );
      final target = find.byKey(face);
      final initial = t.getRect(target);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(initial.center);
      await tick(t, 130);
      expect(t.getCenter(target).dy, lessThan(initial.center.dy - 4));
      expect(t.getRect(find.byKey(surface)), initial);
      await mouse.removePointer();
      await t.pumpAndSettle();
      final press = await t.startGesture(initial.center);
      await tick(t, 80);
      expect(t.getRect(target).width, lessThan(initial.width * .98));
      await press.moveBy(const Offset(0, -40));
      await press.moveBy(const Offset(0, -25));
      await press.up();
      await t.pumpAndSettle();
      expect(taps, 0);
      expect(t.getRect(target).width, closeTo(initial.width, .01));
      expect(t.hasRunningAnimations, isFalse);
    },
  );

  testWidgets(
    'a selected answer responds once even when the choice becomes locked',
    (t) async {
      for (final wrong in [false, true]) {
        final value = ValueNotifier(false);
        addTearDown(value.dispose);
        await mount(
          t,
          ValueListenableBuilder<bool>(
            valueListenable: value,
            builder: (_, chosen, _) => AppInteractiveMotion(
              key: ValueKey(wrong),
              entrance: null,
              enabled: !chosen,
              selected: chosen,
              incorrect: wrong,
              child: const ColoredBox(
                key: face,
                color: Colors.white,
                child: SizedBox(width: 260, height: 66),
              ),
            ),
          ),
        );
        final target = find.byKey(face);
        final initial = t.getCenter(target);
        value.value = true;
        await tick(t, 120);
        final d = t.getCenter(target) - initial;
        if (wrong) {
          expect(d.dx.abs(), greaterThan(3));
          expect(d.dy, 0);
        } else {
          expect(d.dy, lessThan(-1.5));
          expect(d.dx, 0);
        }
        await t.pumpAndSettle();
        expect(t.getCenter(target), initial);
        await t.tap(target);
        await tick(t, 110);
        expect(t.getCenter(target), initial);
        expect(t.hasRunningAnimations, isFalse);
      }
    },
  );

  testWidgets(
    'keyboard focus moves a chip and reduced motion keeps its position',
    (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final oldMode = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = oldMode);
      for (final reduce in [false, true]) {
        await mount(
          t,
          ChoiceChip(
            focusNode: focus,
            label: const Text('13.2'),
            selected: false,
            onSelected: (_) {},
          ).withIconMotion(),
          reduce: reduce,
        );
        final chip = find.byType(ChoiceChip);
        final initial = t.getCenter(chip);
        focus.requestFocus();
        await t.pump();
        await tick(t, 120);
        expect(focus.hasPrimaryFocus, isTrue);
        if (reduce) {
          expect(t.getCenter(chip), initial);
        } else {
          expect(t.getCenter(chip).dy, lessThan(initial.dy - 1));
        }
        focus.unfocus();
        await t.pumpAndSettle();
        expect(t.getCenter(chip), initial);
      }
    },
  );

  testWidgets(
    'directional icon travels five pixels and rebounds before resting',
    (t) async {
      await mount(t, const MotionIcon(Icons.arrow_forward_rounded));
      final glyph = find.byIcon(Icons.arrow_forward_rounded);
      final initial = t.getCenter(glyph);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(initial);
      await tick(t, 180);
      expect(t.getCenter(glyph).dx - initial.dx, greaterThan(5));
      await t.pump(const Duration(milliseconds: 280));
      expect(t.getCenter(glyph).dx, lessThan(initial.dx));
      await mouse.removePointer();
      await t.pumpAndSettle();
      expect(t.getCenter(glyph), initial);
      expect(t.hasRunningAnimations, isFalse);
    },
  );
}
