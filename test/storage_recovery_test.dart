import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/content.dart';
import 'package:mathhub/identity.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = '120f32a7-9afd-4e01-81a3-97a3d065c91e';

  test('a preference from an older client cannot block startup', () async {
    SharedPreferences.setMockInitialValues({
      'mathhub.english': 'yes',
      'mathhub.dark': true,
      'mathhub.motion': 0,
      'mathhub.palette': 'lavender',
      'mathhub.sounds': 1,
      'mathhub.showEmberlyn': 'yes',
    });
    final store = LearningStore(await SharedPreferences.getInstance());
    addTearDown(store.dispose);
    expect(store.dark, isTrue);
    expect(store.palette, HubPalette.lavender);
    expect(store.english, isFalse);
    expect(store.sounds, isFalse);
    expect(store.showEmberlyn, isTrue);
    expect(store.localError, isFalse);
  });

  test(
    'one damaged entry does not erase other work on the next save',
    () async {
      final cached = {
        'results': {
          'lesson-1': [checkpoints.first.correct],
          'lesson-2': [false],
          'quiz-$id': [for (final q in quiz) q.correct],
        },
        'pending': ['lesson-1', 'lesson-2', 'quiz-$id', null],
        'draft': [1, 2],
        'practice': {
          id: {'choice': 1, 'question_id': 3},
        },
        'pendingPractice': [id],
        'last': 2,
      };
      SharedPreferences.setMockInitialValues({
        'mathhub.$course.guest': jsonEncode(cached),
      });
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      store.visit(3);
      final restored = Activity.decode(prefs.getString(store.cacheKey));
      expect(restored.count, 1);
      expect(restored.best, quiz.length);
      expect(restored.pending, {'lesson-1', 'quiz-$id'});
      expect(restored.draft, [1, 2]);
      expect(restored.practice.keys, [id]);
      expect(restored.pendingPractice, {id});
      expect(restored.lastUnit, 3);
    },
  );

  test('bad sync IDs cannot block uploads of the other records', () {
    final answers = [for (final q in quiz) q.correct];
    final restored = Activity.decode(
      jsonEncode({
        'results': {'quiz-$id': answers, 'quiz-old': answers},
        'pending': ['quiz-old', 'quiz-$id'],
        'practice': {
          for (final key in [id, 'old']) key: {'question_id': 0, 'choice': 1},
        },
        'pendingPractice': ['old', id],
      }),
    );
    expect(restored.pending, {'quiz-$id'});
    expect(restored.pendingPractice, {id});
    expect(restored.attempts, hasLength(2));
    expect(restored.practice, hasLength(2));
  });

  test('invalid draft, counters and lists leave valid progress usable', () {
    final restored = Activity.decode(
      jsonEncode({
        'results': {
          'lesson-1': [checkpoints.first.correct],
        },
        'draft': [1, 9],
        'games': 2,
        'wins': -1,
        'practice': {
          id: {'choice': 2, 'question_id': 0},
        },
        'pendingPractice': false,
        'last': 'unknown',
      }),
    );
    expect(restored.count, 1);
    expect(restored.draft, isEmpty);
    expect(restored.games, 2);
    expect(restored.wins, 0);
    expect(restored.practice.keys, [id]);
    expect(restored.lastUnit, isNull);
  });
}
