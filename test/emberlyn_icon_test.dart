import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/emberlyn_icon.dart';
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

  testWidgets('the AI shortcut and both navigation layouts use Emberlyn', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MathHub(store: store));
    await tester.pumpAndSettle();
    final mark = find.byType(EmberlynIcon);
    expect(mark, findsNWidgets(2));
    expect(find.byIcon(Icons.smart_toy_outlined), findsNothing);
    final shortcut = find.byWidgetPredicate(
      (w) => w is EmberlynIcon && w.size == 23,
    );
    await tester.ensureVisible(shortcut);
    await tester.pumpAndSettle();
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.byType(DuelPage), findsOneWidget);
    tester.view.physicalSize = const Size(390, 844);
    store.toggleDark();
    await tester.pumpAndSettle();
    expect(mark, findsOneWidget);
    expect(tester.getSize(mark).shortestSide, inInclusiveRange(20, 24));
    expect(EmberlynIcon.accent, const Color(0xffff8a88));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
