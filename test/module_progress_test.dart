import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/content.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'module segments follow actual completion across layouts and routes',
    (t) async {
      await (FontLoader(
        'Inter',
      )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      t.view.physicalSize = const Size(1440, 950);
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      store.complete(2, checkpoints[2].correct);
      await t.pumpAndSettle();

      void verifySegments() {
        final indicators = t.widgetList<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(indicators.map((segment) => segment.value), [0, 0, 1, 0]);
      }

      verifySegments();
      store.toggleEnglish(true);
      store.toggleDark();
      t.view.physicalSize = const Size(390, 844);
      await t.pumpAndSettle();
      expect(find.text('1/4 complete'), findsOneWidget);
      verifySegments();
      await t.tap(find.text('Progress'));
      await t.pumpAndSettle();
      expect(find.text('1 of 4 modules complete'), findsOneWidget);
      verifySegments();
    },
  );
}
