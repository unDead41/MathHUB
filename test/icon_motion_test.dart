import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/emberlyn_icon.dart';
import 'package:mathhub/icon_motion.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const frame = Duration(milliseconds: 90);

  Future<void> render(
    WidgetTester tester,
    Widget child, {
    bool reduce = false,
    bool ticking = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: TickerMode(
            enabled: ticking,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Matrix4 transform(WidgetTester t) {
    final mark = find.descendant(
      of: find.byType(IconMotion),
      matching: find.byType(Transform),
    );
    return t.widget<Transform>(mark.first).transform;
  }

  testWidgets(
    'hovering the label moves only the mark, focus and touch replay it',
    (t) async {
      var taps = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await render(
        t,
        InkWell(
          focusNode: focus,
          onTap: () => taps++,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [EmberlynIcon(), SizedBox(width: 24), Text('Lawan AI')],
          ),
        ).withIconMotion(),
      );
      final label = find.text('Lawan AI');
      final target = t.getCenter(label);
      final mark = find.byType(EmberlynIcon);
      final rect = t.getRect(mark);
      expect(transform(t).isIdentity(), isTrue);

      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(target);
      await t.pump();
      await t.pump(frame);
      expect(transform(t).isIdentity(), isFalse);
      expect(t.getCenter(label), target);
      expect(t.getRect(mark), rect);
      await t.pumpAndSettle();
      expect(transform(t).isIdentity(), isTrue);
      await mouse.removePointer();
      await t.pumpAndSettle();

      focus.requestFocus();
      await t.pump();
      await t.pump();
      await t.pump(frame);
      expect(focus.hasPrimaryFocus, isTrue);
      expect(transform(t).isIdentity(), isFalse);
      await t.pumpAndSettle();
      final press = await t.startGesture(target);
      await t.pump();
      await t.pump(const Duration(milliseconds: 38));
      expect(transform(t).entry(0, 0), lessThan(1));
      expect(taps, 0);
      await press.up();
      await t.pumpAndSettle();
      expect(taps, 1);
      expect(transform(t).isIdentity(), isTrue);
      expect(t.hasRunningAnimations, isFalse);
    },
  );

  testWidgets('Material button states reach the icon even outside its bounds', (
    t,
  ) async {
    Widget button(bool enabled) => FilledButton.icon(
      style: FilledButton.styleFrom(foregroundBuilder: iconButtonLayer),
      onPressed: enabled ? () {} : null,
      label: const Text('Next question'),
      icon: const MotionIcon(Icons.arrow_forward_rounded),
    );
    await render(t, button(true));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getCenter(find.text('Next question')));
    await t.pump();
    await t.pump(frame);
    expect(transform(t).entry(0, 3), greaterThan(0));
    await mouse.removePointer();
    await render(t, button(false));
    await t.tap(find.text('Next question'));
    await t.pump(frame);
    expect(transform(t).isIdentity(), isTrue);
  });

  testWidgets(
    'status changes animate once and respect reduced motion and TickerMode',
    (t) async {
      final value = ValueNotifier(false);
      addTearDown(value.dispose);
      final icon = ValueListenableBuilder<bool>(
        valueListenable: value,
        builder: (_, good, _) => MotionIcon(
          good ? Icons.check_circle_rounded : Icons.cancel_outlined,
          semanticLabel: good ? 'Correct' : 'Incorrect',
        ),
      );
      await render(t, icon);
      value.value = true;
      await t.pump();
      await t.pump(frame);
      expect(transform(t).entry(0, 0), greaterThan(1));
      expect(find.bySemanticsLabel('Correct'), findsOneWidget);
      await t.pumpAndSettle();
      expect(transform(t).isIdentity(), isTrue);
      for (final reduce in [false, true]) {
        await render(t, icon, reduce: reduce, ticking: reduce);
        value.value = !value.value;
        await t.pump();
        await t.tap(find.byType(IconMotion));
        await t.pump(frame);
        expect(transform(t).isIdentity(), isTrue);
        expect(t.hasRunningAnimations, isFalse);
      }
    },
  );

  testWidgets('each motion settles and no frame is scheduled while idle', (
    t,
  ) async {
    for (final move in IconMove.values) {
      final child = IconMotion(
        move: move,
        child: const SizedBox.square(dimension: 24),
      );
      await render(t, child);
      final gesture = await t.startGesture(
        t.getCenter(find.byType(IconMotion)),
      );
      await t.pump();
      await t.pump(frame);
      expect(transform(t).isIdentity(), isFalse, reason: move.name);
      await gesture.up();
      await t.pumpAndSettle();
      expect(transform(t).isIdentity(), isTrue, reason: move.name);
      expect(t.hasRunningAnimations, isFalse);
    }
  });

  test('app icons go through the shared motion component', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.dart') &&
              !file.path.endsWith('icon_motion.dart'),
        );
    Set<String> glyphs(String source) =>
        RegExp(r'\bIcons\.\w+')
            .allMatches(source)
            .map((match) => match[0]!)
            .toSet();
    final mapped = glyphs(File('lib/icon_motion.dart').readAsStringSync());
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(
        RegExp(r'\bIcon\(').hasMatch(source),
        isFalse,
        reason: 'Use MotionIcon for the app icons in ${file.path}',
      );
      expect(
        glyphs(source).difference(mapped),
        isEmpty,
        reason: 'Assign motion for each icon in ${file.path}',
      );
    }
  });
}
