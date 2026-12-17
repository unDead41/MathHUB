import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
  });

  final pet = find.byKey(const Key('emberlyn-pet'));
  final badge = find.byKey(const Key('emberlyn-opponent'));
  final tears = find.byKey(const Key('emberlyn-opponent-sad'));

  for (final reduced in [false, true]) {
    testWidgets('Emberlyn reacts to her own revealed answer, reduced=$reduced', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(reduced ? 390 : 1280, 900);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduced);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);

      // Alternate misses and hits independent of the random questions.
      final client = (await t.runAsync(
        () async => SupabaseClient(
          'https://mathhub.invalid',
          'fixture',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            final specs = jsonDecode(request.body)['p_rounds'] as List;
            final results = [
              for (final (i, spec) in specs.indexed)
                _choice(spec, correct: i.isOdd),
            ];
            return Response(
              jsonEncode(results),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => t.runAsync(client.dispose));
      SharedPreferences.setMockInitialValues({'mathhub.english': reduced});
      final store = LearningStore(
        await SharedPreferences.getInstance(),
        client,
      );
      final events = <bool>[];
      await t.pumpWidget(
        NotificationListener<EmberlynAnswer>(
          onNotification: (answer) {
            events.add(answer.correct);
            return true;
          },
          child: MathHub(store: store),
        ),
      );
      await t.pumpAndSettle();
      GoRouter.of(t.element(pet)).go('/duel');
      await t.pumpAndSettle();

      Future<void> tap(Finder target) async {
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pump();
      }

      // Supabase decodes RPC data on an isolate, outside Flutter's fake clock.
      final button = find.ancestor(
        of: find.text(reduced ? 'Start match' : 'Mula perlawanan'),
        matching: find.bySubtype<FilledButton>(),
      );
      final start =
          t.widget<FilledButton>(button).onPressed! as Future<void> Function();
      await t.runAsync(start);
      await t.pumpAndSettle();
      for (int i = 0; i < 5; i++) {
        final correct = i.isOdd;
        if (i == 4) {
          store.setShowEmberlyn(false);
          await t.pumpAndSettle();
          expect(pet, findsNothing);
        }
        final question = t
            .widget<AnswerPanel>(find.byType(AnswerPanel))
            .question;
        final playerChoice = i < 2
            ? question.correct
            : (question.correct + 1) % 4;
        expect(tears, findsNothing);
        expect(t.widget<Semantics>(badge).properties.value, isNull);
        await tap(find.byKey(Key('choice-$playerChoice')));
        await t.pump(const Duration(milliseconds: 1700));
        expect(events, hasLength(i));
        expect(tears, findsNothing);
        await t.pump(const Duration(milliseconds: 150));
        await t.pump();
        expect(events, hasLength(i + 1));
        expect(events.last, correct);
        final expected = correct
            ? (reduced ? 'Happy' : 'Gembira')
            : (reduced ? 'Sad' : 'Sedih');
        expect(t.widget<Semantics>(badge).properties.value, expected);
        expect(tears, correct ? findsNothing : findsOneWidget);
        if (i != 4) {
          expect(t.widget<Semantics>(pet).properties.value, expected);
        }
        if (!reduced) {
          final drawing = find.descendant(
            of: badge,
            matching: find.byType(Image),
          );
          final first = t.getCenter(drawing);
          await t.pump(const Duration(milliseconds: 340));
          expect(t.getCenter(drawing), isNot(first));
          await t.pump(const Duration(milliseconds: 690));
          expect(t.getCenter(drawing), isNot(first));
          expect(find.byType(WorkedSolution), findsNothing);
          expect(find.text('Pusingan seterusnya'), findsNothing);
        }
        await t.pumpAndSettle();
        expect(find.byType(WorkedSolution), findsOneWidget);
        if (i < 4) {
          await tap(find.text(reduced ? 'Next round' : 'Pusingan seterusnya'));
          await t.pumpAndSettle();
        }
      }
      expect(events, [false, true, false, true, false]);
      expect(store.activity.duels.values.single.botScore, 2);
      expect(store.activity.duels.values.single.playerScore, 2);
    });
  }
}

Map<String, int> _choice(Map<String, dynamic> spec, {required bool correct}) {
  final options = (spec['options'] as List).cast<int>();
  final answer = options.indexOf((spec['event'] as List).length);
  final index = correct ? answer : (answer + 1) % 4;
  return {
    'choice': index,
    'trials': 100,
    'hits': (100 * options[index] / (spec['total'] as int)).round(),
  };
}
