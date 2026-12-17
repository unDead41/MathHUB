import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthReturn { verified, recovery, invalid }

bool isAuthReturn(Uri uri) {
  const keys = {
    'code',
    'error',
    'error_code',
    'error_description',
    'access_token',
    'refresh_token',
  };
  return uri.queryParameters.keys.any(keys.contains) ||
      uri.fragment
          .split('&')
          .any((pair) => keys.contains(pair.split('=').first));
}

// Exchange once. The recovery intent comes from the SDK's saved PKCE verifier,
// never from an action or a token supplied by the URL.
Future<AuthReturn> finishAuthReturn(SupabaseClient? client, Uri uri) async {
  final codes = uri.queryParametersAll['code'];
  if (client == null ||
      codes == null ||
      codes.length != 1 ||
      codes.single.isEmpty ||
      uri.queryParameters.keys.any((key) => key.startsWith('error')) ||
      uri.fragment.isNotEmpty && !uri.fragment.startsWith('/')) {
    return AuthReturn.invalid;
  }
  try {
    final result = await client.auth.exchangeCodeForSession(codes.single);
    return result.redirectType == AuthChangeEvent.passwordRecovery.name
        ? AuthReturn.recovery
        : AuthReturn.verified;
  } catch (_) {
    return AuthReturn.invalid;
  }
}
