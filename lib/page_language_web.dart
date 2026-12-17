import 'package:web/web.dart' as web;

// Match the surrounding HTML to Flutter, including when storage is unavailable.
void setPageLanguage(bool english) {
  final lang = english ? 'en' : 'ms';
  final root = web.document.documentElement;
  if (root == null || root.getAttribute('lang') == lang) return;
  root.setAttribute('lang', lang);
  final description = web.document.querySelector('meta[name="description"]');
  final text = description?.getAttribute('data-$lang');
  if (text != null) description?.setAttribute('content', text);
}
