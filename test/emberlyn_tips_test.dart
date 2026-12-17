import 'package:emberlyn_core/emberlyn_sdk.dart' as sdk;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mathhub/emberlyn_tips.dart';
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

  Future<sdk.EmberlynMessage> tip(
    String route,
    int sequence, {
    bool english = false,
    String? owner,
  }) => Chapter13Tips.lookup(
    location: route,
    sequence: sequence,
    english: english,
    owner: owner,
  );

  test(
    'Chapter 13 tips are bilingual local SDK facts with consistent sources',
    () async {
      const topics = {
        '/': 3,
        '/lesson/1': 3,
        '/lesson/2': 3,
        '/lesson/3': 3,
        '/lesson/4': 3,
        '/duel': 2,
        '/royale': 2,
        '/progress': 2,
        '/settings': 2,
      };
      final ids = <String>{};
      for (final entry in topics.entries) {
        final route = entry.key;
        for (var i = 0; i < entry.value; i++) {
          final ms = await tip(route, i);
          final en = await tip(route, i, english: true, owner: 'learner-a');
          expect(ms.text, isNot(en.text));
          for (final reply in [ms, en]) {
            expect(reply.source, 'localKnowledge');
            expect(reply.isUser, isFalse);
            expect(reply.toJson().toString(), isNot(contains('learner-a')));
            final source = reply.references.single;
            expect(source['sourceKind'], 'project');
            expect(source['edition'], 'f2-c13-v1');
            expect(source['text'], reply.text);
            expect(Uri.parse(source['url'] as String).fragment, route);
          }
          final id = ms.references.single['id'] as String;
          expect(ids.add(id), isTrue, reason: id);
          expect(en.references.single['id'], id);
        }
        expect(
          (await tip(route, entry.value)).text,
          (await tip(route, 0)).text,
        );
      }
    },
  );

  test(
    'practice pages share their lesson tips and never send route data',
    () async {
      for (final pair in const {
        '/lab': '/lesson/1',
        '/bank': '/lesson/4',
        '/quiz': '/lesson/4',
        '/account': '/settings',
        '/unrecognised?code=private': '/',
      }.entries) {
        final actual = await tip(pair.key, 0);
        expect(actual.text, (await tip(pair.value, 0)).text);
        expect(actual.toJson().toString(), isNot(contains('private')));
      }
    },
  );

  testWidgets(
    'the existing avatar forgets the last tip on page or learner change',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      final pet = find.byKey(const Key('emberlyn-pet'));
      final bubble = find.byKey(const Key('emberlyn-bubble'));
      final router = GoRouter.of(t.element(pet));
      for (final path in ['/lesson/1', '/lesson/2']) {
        router.go(path);
        await t.pumpAndSettle();
        expect(bubble, findsNothing);
        await t.pump(const Duration(seconds: 7));
        await t.pump(const Duration(seconds: 2));
        await t.pump(const Duration(seconds: 4));
        await t.pumpAndSettle();
        final expected = await tip(path, 0);
        expect(
          find.descendant(of: bubble, matching: find.text(expected.text)),
          findsOneWidget,
        );
      }
      // Simulate a new store owner while a tip is visible.
      store.owner = 'another-learner';
      store.toggleEnglish(true);
      await t.pumpAndSettle();
      expect(bubble, findsNothing);
      expect(pet, findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
