import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:mathhub/royale_qr.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const id = '7a30069be25d4208a5b8eefca25bd41a';
  String token(int seconds) =>
      '$id.${DateTime.now().add(Duration(seconds: seconds)).millisecondsSinceEpoch}';

  test('an invite lasts two minutes and cannot contain a manual code', () {
    expect(RoyaleQr.lifetime.inSeconds, 120);
    expect(RoyaleQr.parse('ABCD2345'), isNull);
    expect(RoyaleQr.parse('$id.0'), isNull);
    expect(RoyaleQr.parse('${token(90)}.ABCD2345'), isNull);
    expect(RoyaleQr.parse(token(-1))!.expired, isTrue);
    final valid = token(110);
    expect(RoyaleQr.parse(valid)!.value, valid);
    expect(RoyaleQr.parse(valid)!.expired, isFalse);
    expect(
      RoyaleQr.fromScan('https://example.org/MathHUB/#/royale?invite=$valid')!
          .value,
      valid,
    );
    expect(
      RoyaleQr.fromScan('https://example.org/#/account?invite=$valid'),
      isNull,
    );
    expect(RoyaleQr.fromScan('javascript:alert(1)'), isNull);
    expect(RoyaleQr.fromScan('ABCD2345'), isNull);
  });

  for (final english in [false, true]) {
    testWidgets('QR deep link, expired invite and manual entry ($english)', (
      t,
    ) async {
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'mathhub.english': english});
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(MathHub(store: store));
      await t.pumpAndSettle();
      final router = GoRouter.of(
        t.element(find.byKey(const Key('royale-invite'))),
      );
      final join = find.byKey(const Key('royale-qr-join'));
      final manual = find.byKey(const Key('royale-code'));
      router.go('/royale?invite=${token(110)}');
      await t.pumpAndSettle();
      expect(join, findsOneWidget);
      expect(manual, findsNothing);
      await t.ensureVisible(join);
      await t.pumpAndSettle();
      await t.tap(join);
      await t.pumpAndSettle();
      expect(
        find.textContaining(
          english ? 'Invitation unavailable' : 'Jemputan tidak tersedia',
        ),
        findsOneWidget,
      );
      for (final value in [token(-1), 'bad', '']) {
        router.go('/royale?invite=$value');
        await t.pumpAndSettle();
        expect(join, findsNothing);
        expect(
          find.textContaining(english ? 'has expired' : 'tamat tempoh'),
          findsOneWidget,
        );
      }
      final fallback = find.text(
        english ? 'Enter room code' : 'Masukkan kod bilik',
      );
      await t.ensureVisible(fallback);
      await t.pumpAndSettle();
      await t.tap(fallback);
      await t.pumpAndSettle();
      expect(manual, findsOneWidget);
      expect(join, findsNothing);
      await t.enterText(manual, 'ABCD2345');
      final scan = find.text(english ? 'Scan QR' : 'Imbas QR');
      await t.ensureVisible(scan);
      await t.pumpAndSettle();
      await t.tap(scan);
      await t.pumpAndSettle();
      expect(manual, findsNothing);
      expect(
        find.textContaining(
          english ? 'browser to scan' : 'pelayar untuk mengimbas',
        ),
        findsOneWidget,
      );
      await t.tap(fallback);
      await t.pumpAndSettle();
      expect(t.widget<TextField>(manual).controller!.text, 'ABCD2345');
      expect(t.takeException(), isNull);
    });
  }
}
