import 'package:web/web.dart' as web;

// Remove one-time parameters before the router and the next browser reload.
void clearAuthLocation() {
  web.window.history.replaceState(null, '', '${Uri.base.path}#/account');
}
