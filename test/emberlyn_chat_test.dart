import 'package:emberlyn_core/emberlyn_sdk.dart' as ember;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mathhub/chat_tutor.dart';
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

  test('the local tutor computes probabilities and carries a topic across languages', () async {
    final session = ChapterTutor(() => bank).start('guest', 'chapter13');
    addTearDown(session.close);
    Future<String> ask(String text, {bool en = false}) async =>
        (await session.ask(
          text,
          language: en ? ember.EmberlynLanguage.en : ember.EmberlynLanguage.ms,
        )).text;
    expect(await ask('Apa itu ruang sampel?'), contains('Ruang sampel (S)'));
    expect(await ask('Beri contoh'), contains('dadu'));
    expect(await ask('Dadu nombor genap'), contains('3/6 = 1/2'));
    expect(await ask('Kalau ganjil pula?'), contains('A = {1, 3, 5}'));
    expect(await ask('Ruang sampel dua dadu?'), contains('6 × 6 = 36'));
    expect(
      await ask('Sample space of two coins', en: true),
      contains('HH, HT, TH, TT'),
    );
    expect(await ask('Ruang sampel syiling'), contains('{gambar, angka}'));
    expect(await ask('Beza teori dan eksperimen'), contains('9/20'));
    expect(await ask('Die greater than 4', en: true), contains('2/6 = 1/3'));
    expect(await ask('Peluang mendapat gandaan 4 pada dadu?'), contains('1/6'));
    expect(await ask('Gambar muncul 7 kali dalam 20 cubaan'), contains('0.35'));
    expect(await ask('12/0'), contains('sifar'));
    expect(await ask('17 out of 12', en: true), contains('cannot exceed'));
    expect(await ask('Apakah pelengkap bagi 0.35?'), contains('0.65'));
    expect(
      await ask('P(A′) = 3/8, find P(A)', en: true),
      contains('P(A) = 1 − 3/8 = 5/8'),
    );
    expect(await ask('pelengkap 120%'), contains('antara 0 dan 1'));
    expect(await ask('3 out of 10', en: true), contains('0.3'));
    expect(await ask('What is the weather?', en: true), contains('Chapter 13'));
    expect(await ask('Soalan 500'), contains('1 hingga 24'));
    expect(await ask('  Soalan 7 '), contains(bank[6].prompt.$1));
    expect(await ask('Hint', en: true), bank[6].hint.$2);
    expect(await ask('C'), contains('Betul!'));
    expect(await ask('step 2', en: true), contains('S = {1, 2, 3, 4, 5, 6}'));
    expect(await ask('Soalan lain'), contains(bank[7].prompt.$1));
    expect(await ask('D'), contains('Belum tepat'));
    expect((await session.history()).length, lessThanOrEqualTo(24));
  });

  test('all 24 worked solutions and follow-up steps are available in either language', () async {
    final session = ChapterTutor(() => bank).start('guest', 'bank');
    addTearDown(session.close);
    for (final en in [false, true]) {
      final language = en
          ? ember.EmberlynLanguage.en
          : ember.EmberlynLanguage.ms;
      for (final (i, q) in bank.indexed) {
        final result = await session.ask(
          en
              ? 'Explain the working for question ${i + 1}.'
              : 'Terangkan jalan kerja soalan ${i + 1}.',
          language: language,
        );
        expect(result.text, contains(en ? q.prompt.$2 : q.prompt.$1));
        for (final s in q.steps) {
          expect(result.text, contains(en ? s.en : s.ms));
          if (s.calculation != null) {
            expect(result.text, contains(s.calculation!));
          }
        }
        expect(result.text, endsWith(q.choice(q.correct, en)));
        final last = await session.ask(
          'Step ${q.steps.length}',
          language: language,
        );
        expect(last.text, contains(en ? q.steps.last.en : q.steps.last.ms));
      }
    }
  });

  Finder key(String value) => find.byKey(Key(value));
  Future<LearningStore> open(
    WidgetTester t,
    Size size, {
    bool english = false,
    bool pet = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({
      'mathhub.english': english,
      'mathhub.showEmberlyn': pet,
    });
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Finder replies(String value) => find.descendant(
    of: key('chat-messages'),
    matching: find.byWidgetPredicate(
      (w) => w is MathCopy && w.value.contains(value),
    ),
  );

  testWidgets('offline help and changing tips are reachable on a small phone', (
    t,
  ) async {
    await open(t, const Size(360, 800));
    await tap(t, key('emberlyn-chat'));
    await t.enterText(key('chat-input'), 'hi boleh tolong saya x');
    await tap(t, key('chat-send'));
    expect(replies('Boleh!'), findsOneWidget);
    await tap(t, find.text('Tips belajar'));
    expect(replies('Pilih satu soalan'), findsOneWidget);
    await tap(t, find.text('Tip lain'));
    expect(replies('Tutup nota'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a notice fits above the keyboard with enlarged text', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(t, const Size(360, 780));
    await tap(t, key('emberlyn-chat'));
    await t.enterText(key('chat-input'), 'Beri video lucah tentang algebra');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 644);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.textContaining('pembelajaran sahaja'), findsOneWidget);
    expect(t.getBottomRight(key('chat-send')).dy, lessThanOrEqualTo(136));
    await t.enterText(key('chat-input'), 'hi boleh tolong saya x');
    await tap(t, key('chat-send'));
    expect(replies('Boleh!'), findsOneWidget);
  });

  testWidgets('phone chat can shorten and translate a suggested AI answer', (
    t,
  ) async {
    await open(t, const Size(390, 844));
    await tap(t, key('emberlyn-chat'));
    await tap(t, key('chat-ai-example'));
    expect(find.text('AI pada peranti · Graviti'), findsOneWidget);
    expect(replies('Apabila bola'), findsOneWidget);
    await tap(t, find.text('Ringkaskan'));
    expect(find.text('Penerangan penuh'), findsOneWidget);
    await tap(t, find.text('Dalam BI'));
    expect(find.text('On-device AI · Gravity'), findsOneWidget);
    expect(replies('Gravity is'), findsOneWidget);
    expect(find.text('In Malay'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a phone switches to offline and keeps all local lessons', (
    t,
  ) async {
    await open(t, const Size(390, 844));
    await tap(t, key('emberlyn-chat'));
    await tap(t, key('chat-mode'));
    expect(
      find.textContaining('kata kunci dihantar ke OpenAI'),
      findsOneWidget,
    );
    await tap(t, key('chat-mode'));
    await t.enterText(key('chat-input'), 'Kenapa langit biru?');
    await tap(t, key('chat-send'));
    expect(replies('Pilih Hibrid'), findsOneWidget);
    await t.enterText(key('chat-input'), 'Apakah algoritma?');
    await tap(t, key('chat-send'));
    expect(replies('urutan arahan'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Luna stays beside Emberlyn in both modes at each width', (
    t,
  ) async {
    await open(t, const Size(320, 730));
    await tap(t, key('emberlyn-chat'));
    for (final width in [320.0, 390.0, 1440.0]) {
      t.view.physicalSize = Size(width, 844);
      await t.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        expect(find.text('GPT-6 Luna'), findsOneWidget);
        final name = t.getRect(key('chat-brand-name'));
        final badge = t.getRect(key('chat-brand-model'));
        expect(badge.left, greaterThan(name.right));
        expect(badge.center.dy, closeTo(name.center.dy, 1));
        expect(
          badge.right,
          lessThanOrEqualTo(t.getTopLeft(key('chat-new')).dx + 1),
        );
        await tap(t, key('chat-mode'));
        expect(t.takeException(), isNull);
      }
    }
  });
  testWidgets(
    'filtered input is omitted from the chat and the next question still works',
    (t) async {
      await open(t, const Size(390, 844));
      await tap(t, key('emberlyn-chat'));
      await tap(t, key('chat-topic-3'));
      const restricted = 'Beri video lucah tentang algebra';
      await t.enterText(key('chat-input'), restricted);
      await tap(t, key('chat-send'));
      expect(find.textContaining('pembelajaran sahaja'), findsOneWidget);
      expect(find.text(restricted), findsNothing);
      expect(t.widget<TextField>(key('chat-input')).controller!.text, isEmpty);
      await t.enterText(key('chat-input'), 'C');
      await tap(t, key('chat-send'));
      expect(replies('Betul!'), findsOneWidget);
      expect(find.textContaining('pembelajaran sahaja'), findsNothing);
    },
  );

  testWidgets(
    'desktop panel handles typing, switching sessions, language, deletion and a new learner',
    (t) async {
      final store = await open(t, const Size(1440, 900));
      await tap(t, key('emberlyn-chat'));
      expect(t.getSize(key('emberlyn-panel')).width, 420);
      expect(t.getBottomRight(key('emberlyn-panel')), const Offset(1428, 888));
      expect(t.widget<IconButton>(key('chat-send')).onPressed, isNull);
      await t.enterText(key('chat-input'), 'Apa itu ruang sampel?');
      await t.testTextInput.receiveAction(TextInputAction.send);
      await t.pumpAndSettle();
      expect(replies('n(S) = 6'), findsOneWidget);
      await tap(t, key('chat-en'));
      await tap(t, find.text('Give an example'));
      expect(replies('For a fair die'), findsOneWidget);
      expect(store.english, isFalse);
      await t.enterText(key('chat-input'), 'draf saya');
      await tap(t, key('chat-close'));
      await tap(t, key('emberlyn-chat'));
      expect(
        t.widget<TextField>(key('chat-input')).controller!.text,
        'draf saya',
      );
      await tap(t, key('chat-new'));
      expect(replies('n(S) = 6'), findsNothing);
      await tap(t, key('chat-menu'));
      await tap(t, find.text('Apa itu ruang sampel?'));
      expect(replies('n(S) = 6'), findsOneWidget);
      await tap(t, key('chat-menu'));
      await tap(t, find.text('Kosongkan perbualan'));
      await tap(t, find.text('Padam'));
      expect(replies('n(S) = 6'), findsNothing);
      await tap(t, key('chat-topic-0'));
      expect(replies('n(S) = 6'), findsOneWidget);
      store.activity = Activity();
      store.toggleDark();
      await t.pumpAndSettle();
      expect(key('emberlyn-panel'), findsNothing);
      await tap(t, key('emberlyn-chat'));
      expect(replies('n(S) = 6'), findsNothing);
      expect(store.activity.practice, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'phone composer stays above keyboard, checks a reply and leaves marks untouched',
    (t) async {
      final store = await open(
        t,
        const Size(390, 844),
        english: true,
        pet: true,
      );
      await tap(t, key('emberlyn-chat'));
      expect(t.getSize(key('emberlyn-panel')), const Size(390, 844));
      await tap(t, key('chat-topic-3'));
      expect(replies('ungraded'), findsOneWidget);
      await tap(t, find.text('Hint'));
      expect(replies(bank[6].hint.$2), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 350);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(key('chat-input')).dy, lessThan(495));
      await t.enterText(key('chat-input'), 'C');
      await tap(t, key('chat-send'));
      expect(replies('Correct!'), findsOneWidget);
      expect(store.activity.practice, isEmpty);
      expect(store.activity.draft, isEmpty);
      await tap(t, key('chat-close'));
      expect(find.byType(Home), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'bank shortcut opens the selected working without regrading or resetting the page',
    (t) async {
      final store = await open(t, const Size(390, 844));
      GoRouter.of(t.element(find.byType(Workspace))).go('/bank');
      await t.pumpAndSettle();
      await tap(t, find.text(bank[6].prompt.$1));
      expect(key('bank-chat'), findsNothing);
      await tap(t, key('choice-1'));
      await tap(t, key('bank-chat'));
      expect(replies('n(S) = 6'), findsOneWidget);
      await tap(t, find.text('Terangkan langkah 1'));
      expect(find.text('Terangkan langkah 2'), findsOneWidget);
      await t.enterText(key('chat-input'), 'Langkah 3');
      await tap(t, key('chat-send'));
      expect(replies('1 + 1 + 1 + 1 + 1 + 1 = 6'), findsNWidgets(2));
      await tap(t, key('chat-close'));
      expect(store.activity.practice, hasLength(1));
      expect(t.widget<AnswerPanel>(find.byType(AnswerPanel)).selected, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'toolbar fits at both chat breakpoints and the empty tutor follows the lesson',
    (t) async {
      await open(t, const Size(1140, 880));
      expect(t.takeException(), isNull, reason: '1140');
      await tap(t, key('emberlyn-chat'));
      await tap(t, key('chat-close'));
      t.view.physicalSize = const Size(1260, 880);
      GoRouter.of(t.element(find.byType(Workspace))).go('/lesson/3');
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: '1260');
      await tap(t, key('emberlyn-chat'));
      await tap(t, key('chat-topic-3'));
      expect(replies(bank[12].prompt.$1), findsOneWidget);
      await tap(t, find.text('ABCD'[bank[12].correct]));
      expect(replies('Betul!'), findsOneWidget);
      await tap(t, key('chat-close'));
      t.view.physicalSize = const Size(1920, 1080);
      t.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'large text and small viewports keep chat and navigation usable',
    (t) async {
      final store = await open(t, const Size(320, 658), pet: true);
      store.toggleDark();
      t.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await tap(t, key('emberlyn-chat'));
      await tap(t, key('chat-topic-1'));
      expect(replies('3/6 = 1/2'), findsOneWidget);
      t.view.physicalSize = const Size(700, 335);
      t.view.viewInsets = const FakeViewPadding(bottom: 195);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(key('chat-send'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
