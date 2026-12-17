import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:mathhub/auth_return.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MemoryStorage extends GotrueAsyncStorage {
  final entries = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => entries[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    entries[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    entries.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
  });
  const email = 'learner@example.invalid';
  final uri = Uri.parse('https://example.invalid/MathHUB/?code=test');
  const user = {
    'id': 'learner',
    'email': email,
    'aud': 'authenticated',
    'app_metadata': {},
    'user_metadata': {},
    'created_at': '2026-01-01T00:00:00Z',
  };
  late SupabaseClient db;
  late List<Request> requests;
  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({});
    db = SupabaseClient(
      'https://example.invalid',
      'client-fixture',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.pkce,
        pkceAsyncStorage: _MemoryStorage(),
      ),
      httpClient: MockClient((req) async {
        requests.add(req);
        Response json(Object data) => Response(
          jsonEncode(data),
          200,
          request: req,
          headers: {'content-type': 'application/json'},
        );
        switch (req.url.path.split('/').last) {
          case 'token':
            final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
            final payload = base64Url.encode(
              utf8.encode(jsonEncode({'sub': 'learner', 'exp': exp})),
            );
            return json({
              'access_token': 'e30.$payload.local',
              'refresh_token': 'fixture',
              'token_type': 'bearer',
              'expires_in': 3600,
              'user': user,
            });
          case 'user':
          case 'signup':
            return json(user);
          case 'recover':
          case 'resend':
          case 'logout':
            return json({});
          case 'mathhub_duels':
          case 'mathhub_practice':
          case 'mathhub_profiles':
          case 'mathhub_results':
            return json([]);
          default:
            throw StateError('Unexpected request to ${req.url.path}');
        }
      }),
    );
  });
  tearDown(() async => db.dispose());

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<LearningStore> account(WidgetTester t, {double width = 390}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final store = LearningStore(await SharedPreferences.getInstance(), db);
    await t.pumpWidget(MathHub(store: store));
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Akaun'));
    return store;
  }

  testWidgets(
    'account tabs retain only the email and validate before sending',
    (t) async {
      await account(t);
      final fields = find.byType(TextField);
      final submit = find.byKey(const Key('auth-submit'));
      await tap(t, submit);
      expect(find.text('Masukkan alamat e-mel yang sah.'), findsOneWidget);
      expect(requests.where((r) => r.url.path.startsWith('/auth/')), isEmpty);
      await t.enterText(fields.first, email);
      await t.enterText(fields.last, 'fixture-only');
      await tap(t, find.byTooltip('Tunjukkan kata laluan'));
      expect(t.widget<TextField>(fields.last).obscureText, isFalse);
      await tap(t, find.text('Daftar akaun baharu'));
      expect(fields, findsNWidgets(3));
      expect(t.widget<TextField>(fields.first).controller!.text, email);
      for (final field in t.widgetList<TextField>(fields).skip(1)) {
        expect(field.controller!.text, isEmpty);
        expect(field.obscureText, isTrue);
      }
      expect(find.text('Masukkan kata laluan.'), findsNothing);
      await t.enterText(fields.at(1), 'new-fixture');
      await t.enterText(fields.last, 'diff-fixture');
      await tap(t, submit);
      expect(find.textContaining('tidak sepadan'), findsOneWidget);
      await t.enterText(fields.last, 'new-fixture');
      await tap(t, submit);
      expect(
        requests.where((r) => r.url.path.endsWith('/signup')),
        hasLength(1),
      );
      expect(find.textContaining('pautan pengesahan'), findsOneWidget);
      await tap(t, find.byKey(const Key('auth-resend')));
      expect(fields, findsOneWidget);
      await tap(t, submit);
      expect(
        requests.where((r) => r.url.path.endsWith('/resend')),
        hasLength(1),
      );
      await tap(t, find.text('Lupa kata laluan?'));
      await tap(t, submit);
      expect(
        requests.where((r) => r.url.path.endsWith('/recover')),
        hasLength(1),
      );
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('desktop account signs in, manages a profile and signs out', (
    t,
  ) async {
    final store = await account(t, width: 1280);
    expect(
      t.getCenter(find.text('Akaun MathHUB')).dx,
      lessThan(t.getTopLeft(find.byType(TextField).first).dx),
    );
    await tap(t, find.byKey(const Key('edit-profile')));
    expect(find.text('Profil murid'), findsOneWidget);
    await tap(t, find.byTooltip('Batal'));
    await t.enterText(find.byType(TextField).first, email);
    await t.enterText(find.byType(TextField).last, 'fixture-only');
    await tap(t, find.byKey(const Key('auth-submit')));
    expect(store.owner, 'learner');
    expect(find.text(email), findsOneWidget);
    await tap(t, find.text('Tukar kata laluan'));
    await tap(t, find.text('Batal'));
    await tap(t, find.text('Log keluar'));
    expect(store.owner, isNull);
    expect(
      t.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'keyboard navigation and English recovery work at large text sizes',
    (t) async {
      final store = await account(t);
      final fields = find.byType(TextField);
      await t.enterText(fields.first, email);
      await t.testTextInput.receiveAction(TextInputAction.next);
      await t.pumpAndSettle();
      expect(t.widget<TextField>(fields.last).focusNode!.hasFocus, isTrue);
      store.toggleEnglish(true);
      store.toggleDark();
      store.setHighContrast(true);
      t.view.physicalSize = const Size(320, 740);
      t.platformDispatcher.textScaleFactorTestValue = 1.35;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await tap(t, find.text('Forgot password?'));
      expect(t.widget<TextField>(fields).controller!.text, email);
      expect(find.text('Send link'), findsOneWidget);
      await tap(t, find.text('Back to sign in'));
      await tap(t, find.text('Create an account'));
      expect(fields, findsNWidgets(3));
      await tap(t, find.text('Resend confirmation email'));
      expect(fields, findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  test('a normal guest route does not start recovery', () async {
    expect(
      isAuthReturn(Uri.parse('https://example.invalid/MathHUB/#/account')),
      isFalse,
    );
    expect(isAuthReturn(uri), isTrue);
    for (final suffix in [
      '?code=test',
      '?error=expired',
      '#error_code=expired',
      '?code=a&code=b',
      '#access_token=invalid&type=recovery',
    ]) {
      final input = uri.resolve(suffix);
      expect(isAuthReturn(input), isTrue);
      expect(await finishAuthReturn(db, input), AuthReturn.invalid);
    }
    expect(db.auth.currentSession, isNull);
    expect(requests, isEmpty);
  });

  test(
    'signup confirmation cannot be turned into recovery by a URL parameter',
    () async {
      await db.auth.signUp(email: email, password: 'fixture-only');
      await db.auth.resend(email: email, type: OtpType.signup);
      expect(
        await finishAuthReturn(db, uri.resolve('?code=valid&type=recovery')),
        AuthReturn.verified,
      );
      expect(await finishAuthReturn(db, uri), AuthReturn.invalid);
      expect(requests.map((r) => r.url.path.split('/').last), [
        'signup',
        'resend',
        'token',
      ]);
    },
  );

  testWidgets(
    'a recovery session shows a new password form and checks both entries',
    (t) async {
      await db.auth.resetPasswordForEmail(email);
      final result = await finishAuthReturn(db, uri);
      expect(result, AuthReturn.recovery);
      expect(jsonDecode(requests.first.body)['code_challenge_method'], 's256');
      expect(requests[1].url.queryParameters['grant_type'], 'pkce');
      final store = LearningStore(await SharedPreferences.getInstance(), db);
      await t.pumpWidget(MathHub(store: store, authReturn: result));
      await t.pumpAndSettle();
      expect(find.text('Simpan kata laluan'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'new-fixture');
      await t.enterText(find.byType(TextField).last, 'other-fixture');
      Future<void> save() async {
        final button = find.text('Simpan kata laluan');
        await t.ensureVisible(button);
        await t.pumpAndSettle();
        await t.tap(button);
        await t.pumpAndSettle();
      }

      await save();
      expect(find.textContaining('tidak sepadan'), findsOneWidget);
      expect(requests.where((r) => r.method == 'PUT'), isEmpty);
      await t.enterText(find.byType(TextField).last, 'new-fixture');
      await save();
      expect(find.textContaining('berjaya dikemas kini'), findsOneWidget);
      final write = requests.singleWhere((r) => r.method == 'PUT');
      expect(write.url.path, '/auth/v1/user');
      expect(jsonDecode(write.body)['password'], 'new-fixture');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
