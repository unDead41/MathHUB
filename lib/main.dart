import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:clock/clock.dart' show clock;
import 'package:emberlyn_core/emberlyn_sdk.dart' as ember;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerRemovedEvent, PointerSignalEvent;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_math_fork/flutter_math.dart' show Math;

import 'model_stub.dart' if (dart.library.js_interop) 'model_web.dart';
import 'royale_qr.dart';
import 'royale_scanner_stub.dart'
    if (dart.library.js_interop) 'royale_scanner_web.dart';
import 'royale_stub.dart' if (dart.library.js_interop) 'royale_web.dart';
import 'chime_stub.dart' if (dart.library.js_interop) 'chime_web.dart';
import 'auth_return.dart';
import 'auth_location_stub.dart'
    if (dart.library.js_interop) 'auth_location_web.dart';
import 'chat_input_stub.dart'
    if (dart.library.js_interop) 'chat_input_web.dart';
import 'chat_tutor.dart';
import 'content.dart';
import 'emberlyn_icon.dart';
import 'emberlyn_motion.dart';
import 'emberlyn_tips.dart';
import 'icon_motion.dart';
import 'identity.dart';
import 'page_language_stub.dart'
    if (dart.library.js_interop) 'page_language_web.dart';
import 'records.dart';
import 'study_references.dart';
import 'shared/widgets/app_motion.dart';

part 'workspace.dart';
part 'personalisation.dart';
part 'universe.dart';
part 'home.dart';
part 'royale.dart';
part 'geometry.dart';
part 'practice.dart';
part 'lesson.dart';
part 'lab.dart';
part 'assessment.dart';
part 'account.dart';
part 'account_art.dart';
part 'student.dart';
part 'mistakes.dart';
part 'settings.dart';
part 'duel.dart';
part 'duel_service.dart';
part 'duel_arena.dart';
part 'emberlyn.dart';
part 'emberlyn_chat.dart';
part 'formulas.dart';
part 'bank.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final callback = kIsWeb && isAuthReturn(Uri.base) ? Uri.base : null;
  if (callback != null) clearAuthLocation();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Inter', 'Roboto']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/${font}_LICENSE.txt'));
    }
  });
  SharedPreferences? prefs;
  SupabaseClient? client;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {}
  try {
    client = (await Supabase.initialize(
      url: projectUrl,
      publishableKey: publishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        detectSessionInUri: !kIsWeb,
      ),
    )).client;
  } catch (_) {}
  final result = callback == null
      ? null
      : await finishAuthReturn(client, callback);
  final store = LearningStore(prefs, client);
  if (kIsWeb) {
    void updateLanguage() => setPageLanguage(store.english);
    updateLanguage();
    store.addListener(updateLanguage);
  }
  runApp(MathHub(store: store, authReturn: result));
}

class MathHub extends StatefulWidget {
  const MathHub({super.key, required this.store, this.authReturn});
  final LearningStore store;
  final AuthReturn? authReturn;
  @override
  State<MathHub> createState() => _MathHubState();
}

class _MathHubState extends State<MathHub> {
  late final router = GoRouter(
    initialLocation: widget.authReturn == null ? null : '/account',
    initialExtra: widget.authReturn?.name,
    overridePlatformDefaultLocation: widget.authReturn != null,
    routes: [
      ShellRoute(
        builder: (_, state, child) =>
            Workspace(location: state.uri.path, child: child),
        routes: [
          for (final page in <String, Widget>{
            '/': const Home(),
            '/lab': const Lab(),
            '/duel': const DuelPage(),
            '/royale': const RoyalePage(),
            '/bank': const BankPage(),
            '/quiz': const QuizPage(),
            '/progress': const _ProgressContent(),
            '/account': const AccountPage(),
            '/settings': const SettingsPage(),
            for (int i = 0; i < units.length; i++)
              '/lesson/${i + 1}': _ModuleTheme(
                index: i,
                child: Lesson(index: i),
              ),
          }.entries)
            GoRoute(
              path: page.key,
              // The shell is transparent. Remove the previous page immediately
              // so its text and HTML canvases never show through the next one.
              // PageBody owns the arrival, including in-page lesson/quiz steps.
              pageBuilder: (_, s) =>
                  NoTransitionPage(key: s.pageKey, child: page.value),
            ),
        ],
      ),
    ],
    onException: (_, _, r) => r.go('/'),
  );
  @override
  void dispose() {
    router.dispose();
    widget.store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StoreScope(
    store: widget.store,
    child: Builder(
      builder: (c) {
        final state = StoreScope.of(c);
        ThemeData theme(bool dark, {bool contrast = false}) => workspaceTheme(
          dark,
          contrast: contrast || state.highContrast,
          palette: state.palette,
        );
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: appTitle,
          routerConfig: router,
          builder: (context, child) {
            final device = MediaQuery.of(context);
            final reduce = switch (state.motion) {
              HubMotion.system => device.disableAnimations,
              HubMotion.full => false,
              HubMotion.reduced => true,
            };
            return MediaQuery(
              data: device.copyWith(disableAnimations: reduce),
              child: child!,
            );
          },
          locale: Locale(state.english ? 'en' : 'ms'),
          supportedLocales: const [Locale('ms'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: theme(false),
          darkTheme: theme(true),
          highContrastTheme: theme(false, contrast: true),
          highContrastDarkTheme: theme(true, contrast: true),
          themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
        );
      },
    ),
  );
}
