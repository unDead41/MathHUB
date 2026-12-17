import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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

  Future<LearningStore> openSettings(WidgetTester t, double width) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 800);
    addTearDown(() {
      t.view.resetDevicePixelRatio();
      t.view.resetPhysicalSize();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Tetapan'));
    await t.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
    return store;
  }

  Future<void> choose(WidgetTester t, String label) async {
    final target = find.text(label);
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets('Windows defaults to full motion and honours saved overrides', (
    t,
  ) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final store = await openSettings(t, 1100);
    final prefs = store.preferences!;
    bool reduced() =>
        MediaQuery.disableAnimationsOf(t.element(find.byType(SettingsPage)));
    expect(store.motion, HubMotion.full);
    expect(reduced(), isFalse);
    expect(prefs.containsKey('mathhub.motion'), isFalse);
    final sessionOnly = LearningStore(null);
    addTearDown(sessionOnly.dispose);
    expect(sessionOnly.motion, HubMotion.full);

    for (final (label, mode) in [
      ('Ikut peranti', HubMotion.system),
      ('Kurang', HubMotion.reduced),
      ('Penuh', HubMotion.full),
    ]) {
      await choose(t, label);
      expect(reduced(), mode != HubMotion.full);
      final restored = LearningStore(prefs);
      expect(restored.motion, mode);
      restored.dispose();
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    'other platforms keep the device animation preference',
    (t) async {
      final store = LearningStore(null);
      addTearDown(store.dispose);
      expect(store.motion, HubMotion.system);
    },
    variant: TargetPlatformVariant(
      TargetPlatform.values.toSet()..remove(TargetPlatform.windows),
    ),
  );

  testWidgets('animation mode follows the device until explicitly overridden', (
    t,
  ) async {
    final store = await openSettings(t, 1100);
    final device = t.platformDispatcher;
    addTearDown(device.clearAccessibilityFeaturesTestValue);
    bool reduced() =>
        MediaQuery.disableAnimationsOf(t.element(find.byType(SettingsPage)));
    expect(reduced(), isFalse);
    device.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await t.pumpAndSettle();
    expect(reduced(), isTrue);
    await choose(t, 'Penuh');
    expect(reduced(), isFalse);
    expect(store.preferences!.getString('mathhub.motion'), 'full');
    final restored = LearningStore(await SharedPreferences.getInstance());
    addTearDown(restored.dispose);
    expect(restored.motion, HubMotion.full);
    await choose(t, 'Bahasa Inggeris');
    await choose(t, 'Reduced');
    expect(reduced(), isTrue);
    device.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures();
    await t.pumpAndSettle();
    expect(reduced(), isTrue);
    await choose(t, 'Use device setting');
    expect(reduced(), isFalse);
    expect(store.motion, HubMotion.system);
    expect(t.takeException(), isNull);
  });

  testWidgets('preferences apply across pages and survive a new store', (
    t,
  ) async {
    final store = await openSettings(t, 1100);
    store.answerQuiz(0, 2);
    await choose(t, 'Gelap');
    await choose(t, 'Kontras tinggi');
    await choose(t, 'Bahasa Inggeris');
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Guest mode'), findsOneWidget);
    expect(find.byTooltip('Light mode'), findsOneWidget);
    await choose(t, 'My account');
    expect(find.byType(AccountPage), findsOneWidget);
    final scheme = Theme.of(t.element(find.byType(AccountPage))).colorScheme;
    expect(scheme.brightness, Brightness.dark);
    expect(scheme.outline, scheme.onSurface);
    final restored = LearningStore(await SharedPreferences.getInstance());
    addTearDown(restored.dispose);
    expect(restored.english, isTrue);
    expect(restored.dark, isTrue);
    expect(restored.highContrast, isTrue);
    expect(restored.activity.draft, [2]);
    expect(t.takeException(), isNull);
  });

  testWidgets('small screen fits large text and retains learning navigation', (
    t,
  ) async {
    final store = await openSettings(t, 320);
    t.platformDispatcher.textScaleFactorTestValue = 1.35;
    await t.pumpAndSettle();
    await choose(t, 'Bahasa Inggeris');
    await choose(t, 'Dark');
    await choose(t, 'Light');
    expect(store.dark, isFalse);
    await choose(t, 'Learn');
    expect(find.byType(Home), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('BM and BI stay in sync between the phone menu and settings', (
    t,
  ) async {
    final store = await openSettings(t, 390);
    final menu = find.byType(PopupMenuButton<bool>);
    final settings = find.byType(SettingsPage);
    Finder label(Finder parent, String text) =>
        find.descendant(of: parent, matching: find.text(text));

    expect(label(menu, 'BM'), findsOneWidget);
    for (final name in ['BM', 'Bahasa Melayu', 'BI', 'Bahasa Inggeris']) {
      expect(
        t.getSize(label(settings, name)).height,
        lessThan(25),
        reason: name,
      );
    }
    await t.tap(menu);
    await t.pumpAndSettle();
    final items = find.byType(PopupMenuItem<bool>);
    expect(label(items, 'BM'), findsOneWidget);
    expect(label(items, 'Bahasa Inggeris'), findsOneWidget);
    await t.tap(label(items, 'BI'));
    await t.pumpAndSettle();
    expect(label(menu, 'BI'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(store.english, isTrue);

    expect(label(settings, 'English'), findsOneWidget);
    await choose(t, 'Malay');
    expect(label(menu, 'BM'), findsOneWidget);
    expect(find.text('Tetapan'), findsOneWidget);
    expect(store.english, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets('settings shows the current app version below the account', (
    t,
  ) async {
    await openSettings(t, 390);
    expect(appBuildName, isNotEmpty);
    final version = find.text('MathHUB · v$appBuildName');
    await t.ensureVisible(version);
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(version).dy,
      greaterThan(t.getBottomLeft(find.text('Mod tetamu')).dy),
    );
    final footer = t.widget<Text>(version);
    expect(footer.textAlign, TextAlign.center);
    expect(footer.semanticsLabel, 'MathHUB · Versi $appBuildName');
    await choose(t, 'Bahasa Inggeris');
    expect(
      t.widget<Text>(version).semanticsLabel,
      'MathHUB · Version $appBuildName',
    );
  });

  testWidgets('phone theme labels fit one line in both languages', (t) async {
    await openSettings(t, 390);
    for (final label in ['Cerah', 'Gelap', 'Light', 'Dark']) {
      if (label == 'Light') await choose(t, 'Bahasa Inggeris');
      expect(t.getSize(find.text(label)).height, lessThan(25), reason: label);
    }
    await t.tap(find.byTooltip('Dark mode'));
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(SettingsPage))).brightness,
      Brightness.dark,
    );
    expect(find.byTooltip('Light mode'), findsOneWidget);
  });

  testWidgets('system contrast takes precedence over local preference', (
    t,
  ) async {
    final store = await openSettings(t, 390);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpAndSettle();
    final toggle = t.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Kontras tinggi'),
    );
    expect(toggle.value, isTrue);
    expect(toggle.onChanged, isNull);
    expect(store.highContrast, isFalse);
  });
}
