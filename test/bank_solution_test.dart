import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mathhub/content.dart';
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

  test('standalone questions explain probability notation before use', () {
    final items = [
      ...bank,
      ...quiz,
      for (int unit = 0; unit < checkpoints.length; unit++)
        for (int attempt = 0; attempt <= 12; attempt++)
          lessonCheck(unit, attempt),
      for (final budget in [12, 100, 1200])
        for (int i = 0; i < 10; i++)
          RoundData.generate(i, budget, Random(i)).item,
    ];
    for (final item in items) {
      for (final en in [false, true]) {
        final text = item.prompt.inLanguage(en);
        expect(
          text,
          isNot(matches(RegExp(r'\bP\(|\bP eksperimen|Experimental P\b'))),
          reason: text,
        );
        for (final (symbol, term) in [
          (RegExp(r'\bS\b'), en ? 'sample space' : 'ruang sampel'),
          (RegExp('A′'), en ? 'complement' : 'pelengkap'),
        ]) {
          final index = text.indexOf(symbol);
          if (index >= 0) {
            expect(
              text.substring(0, index).toLowerCase(),
              contains(term),
              reason: text,
            );
          }
        }
      }
    }
    expect(bank[6].prompt.$1, contains('ruang sampel (S)'));
    expect(bank[6].prompt.$2, contains('sample space (S)'));
    expect(
      bank[6].steps.map((s) => s.calculation),
      containsAllInOrder([
        'S = {1, 2, 3, 4, 5, 6}',
        '1 + 1 + 1 + 1 + 1 + 1 = 6',
        'n(S) = 6',
      ]),
    );
  });

  testWidgets(
    'all 24 bank answers reveal the full bilingual working on a phone',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 800);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      GoRouter.of(t.element(find.byType(Workspace))).go('/bank');
      await t.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await t.ensureVisible(finder);
        await t.pumpAndSettle();
        await t.tap(finder);
        await t.pumpAndSettle();
      }

      await tap(find.text(bank.first.prompt.$1));
      final panel = find.byType(WorkedSolution);
      for (final (i, q) in bank.indexed) {
        expect(
          t.widget<AnswerPanel>(find.byType(AnswerPanel)).question.prompt,
          q.prompt,
        );
        expect(panel, findsNothing);
        final choice = (q.correct + i % 2) % 4;
        await tap(find.byKey(Key('choice-$choice')));
        for (final en in [i.isOdd, i.isEven]) {
          store.toggleEnglish(en);
          await t.pumpAndSettle();
          final solution = t.widget<WorkedSolution>(panel);
          expect(solution.good, choice == q.correct);
          expect(solution.answer, q.choice(q.correct, en));
          final text = t
              .widgetList<MathCopy>(
                find.descendant(of: panel, matching: find.byType(MathCopy)),
              )
              .map((w) => w.value);
          expect(
            text,
            containsAllInOrder([
              for (final step in q.steps) ...[
                en ? step.en : step.ms,
                if (step.tex == null && step.calculation != null)
                  step.calculation!,
              ],
            ]),
            reason: q.prompt.$1,
          );
          final formulas = find.descendant(
            of: panel,
            matching: find.byType(Tex),
          );
          final bold = t
              .widgetList<Tex>(formulas)
              .where((w) => w.source.startsWith(r'\boldsymbol{'));
          expect(bold.single.source, '\\boldsymbol{${q.steps.first.tex}}');
          expect(
            t.widgetList<Tex>(formulas).map((w) => w.fallback),
            containsAllInOrder([
              for (final s in q.steps)
                if (s.tex != null) s.calculation,
            ]),
          );
          final firstLine = find
              .descendant(of: panel, matching: find.byType(MathCopy))
              .first;
          expect(
            t.getBottomLeft(firstLine).dy,
            lessThanOrEqualTo(t.getTopLeft(formulas.first).dy),
          );
          expect(find.byKey(const Key('latex-fallback')), findsNothing);
          expect(t.takeException(), isNull);
        }
        if (i < bank.length - 1) {
          await tap(find.text(i.isEven ? 'Next' : 'Seterusnya'));
        }
      }
      expect(store.activity.practice, hasLength(bank.length));
    },
  );
}
