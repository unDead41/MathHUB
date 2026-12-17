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
  for (final english in [false, true]) {
    testWidgets('Royale lobby, room validation and solo return ($english)', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = english
          ? const Size(1280, 900)
          : const Size(360, 800);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'mathhub.english': english,
        'mathhub.dark': english,
      });
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.byKey(const Key('royale-invite')));
      expect(find.byType(RoyalePage), findsOneWidget);
      expect(find.text('Zon Peluang Royale'), findsOneWidget);
      await tap(find.byKey(const Key('royale-avatar-3')));
      expect(
        find.text(english ? 'Galaxy Purple' : 'Ungu Galaksi'),
        findsOneWidget,
      );
      final animals = english
          ? ['Midnight Cat', 'Snow Bunny', 'Honey Bear', 'Lime Dino']
          : ['Kucing Malam', 'Arnab Salji', 'Beruang Madu', 'Dino Limau'];
      for (final (i, label) in animals.indexed) {
        final index = 8 + i;
        final tile = find.byKey(Key('royale-avatar-$index'));
        await tap(tile);
        expect(find.text(label), findsOneWidget);
        // Lobby preview and selected tile must show the same character.
        expect(
          find.image(AssetImage('assets/art/royale_$index.png')),
          findsNWidgets(2),
        );
      }
      final selected = find.text(animals.last);
      final name = find.byKey(const Key('royale-name'));
      await t.enterText(name, 'Alexandra123');
      await t.pumpAndSettle();
      expect(t.widget<TextField>(name).controller!.text, 'Alexandra1');
      expect(find.text('10/10'), findsOneWidget);
      await tap(find.text(english ? 'Play with friends' : 'Main dengan kawan'));
      expect(selected, findsOneWidget);
      expect(find.textContaining('WebRTC'), findsNothing);
      expect(
        find.textContaining(
          english
              ? '2–20 players including the host'
              : '2–20 pemain termasuk hos',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('royale-start')), findsNothing);
      await t.enterText(find.byKey(const Key('royale-code')), '1234');
      await tap(find.text(english ? 'Join room' : 'Sertai bilik'));
      expect(
        find.text(
          english
              ? 'Enter a valid 8-character code.'
              : 'Masukkan kod 8 aksara yang sah.',
        ),
        findsOneWidget,
      );
      await tap(
        find.descendant(
          of: find.byType(RoyalePage),
          matching: find.text(english ? 'Play AI' : 'Lawan AI'),
        ),
      );
      await tap(find.byKey(const Key('royale-start')));
      await tap(
        find.text(
          english
              ? 'Open MathHUB in a browser to play'
              : 'Buka MathHUB dalam pelayar untuk bermain',
        ),
      );
      expect(selected, findsOneWidget);
    });
  }
}
