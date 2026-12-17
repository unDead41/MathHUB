import 'package:flutter_test/flutter_test.dart';
import 'package:mathhub/content.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const answers = [
    [
      '0.60',
      '0.35',
      '0.64',
      '0.40',
      '0.52',
      '0.70',
      '0.60',
      '0.55',
      '0.76',
      '0.42',
      '0.55',
      '0.80',
    ],
    [
      '1/2',
      '1/4',
      '2/5',
      '2/3',
      '1/4',
      '3/5',
      '3/4',
      '1/3',
      '2/3',
      '4/5',
      '1/2',
      '5/6',
    ],
    [
      '0.70',
      '0.35',
      '0.58',
      '0.25',
      '0.84',
      '0.48',
      '0.76',
      '0.17',
      '0.62',
      '0.43',
      '0.28',
      '0.66',
    ],
    ['5', '12', '9', '24', '24', '8', '42', '12', '20', '10', '30', '15'],
  ];

  for (final (index, expected) in answers.indexed) {
    test(
      '13.${index + 1} cycles through distinct bilingual checks with valid solutions',
      () {
        final first = lessonCheck(index, 0);
        expect(first, same(checkpoints[index]));
        final prompts = {first.prompt.$1, first.prompt.$2};
        final positions = <int>{};
        for (final (offset, answer) in expected.indexed) {
          final q = lessonCheck(index, offset + 1);
          expect(q.choices, hasLength(4));
          expect(q.choices.toSet(), hasLength(4));
          positions.add(q.correct);
          for (final en in [false, true]) {
            expect(prompts.add(q.prompt.inLanguage(en)), isTrue);
            expect(q.choice(q.correct, en), answer);
            expect(q.hint.inLanguage(en), isNot(contains(answer)));
          }
          expect(q.steps.first.tex, isNotEmpty);
          expect(q.steps.last.calculation, endsWith(answer));
          for (final step in q.steps) {
            expect(step.ms, isNotEmpty);
            expect(step.en, isNotEmpty);
            expect(step.en, isNot(step.ms));
          }
        }
        expect(positions, hasLength(4));
        expect(
          lessonCheck(index, expected.length + 1).prompt,
          lessonCheck(index, 1).prompt,
        );
      },
    );
  }

  test(
    'retry checks use their own key and persist only one completion per module',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      for (int i = 0; i < units.length; i++) {
        final original = checkpoints[i].correct;
        final retry = lessonCheck(i, 1).correct;
        expect(retry, isNot(original));
        store.complete(i, original, attempt: 1);
        expect(store.activity.finished(i), isFalse);
        store.complete(i, retry, attempt: 1);
        expect(store.activity.finished(i), isTrue);
        store.complete(i, lessonCheck(i, 2).correct, attempt: 2);
        expect(store.activity.results['lesson-${i + 1}'], [original]);
      }
      final reopened = LearningStore(prefs);
      addTearDown(reopened.dispose);
      expect(reopened.activity.count, 4);
      expect(reopened.activity.results, hasLength(4));
      expect(reopened.activity.attempts, isEmpty);
      expect(reopened.activity.practice, isEmpty);
    },
  );
}
