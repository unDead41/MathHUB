import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:web/web.dart' as web;

// iPadOS can request the desktop site and identify as a Mac.
bool get _appleTouch {
  final nav = web.window.navigator;
  return RegExp(r'iPhone|iPad|iPod').hasMatch(nav.userAgent) ||
      (nav.userAgent.contains('Macintosh') && nav.maxTouchPoints > 1);
}

Widget chatInput(TextField field, ValueChanged<Rect?> onViewport) =>
    _appleTouch ? _AppleComposer(field, onViewport) : field;

/// Keep a real, visible edit control under the finger so Safari handles the
/// original tap and keyboard activation itself. Never transfer focus on a timer.
class _AppleComposer extends StatefulWidget {
  const _AppleComposer(this.field, this.onViewport);
  final TextField field;
  final ValueChanged<Rect?> onViewport;

  @override
  State<_AppleComposer> createState() => _AppleComposerState();
}

class _AppleComposerState extends State<_AppleComposer> {
  web.HTMLTextAreaElement? _area;
  final _viewport = web.window.visualViewport;
  late final JSFunction _resize = ((web.Event _) => _updateViewport()).toJS;
  double _height = 48;
  bool _focused = false;
  TextEditingController get _text => widget.field.controller!;

  @override
  void initState() {
    super.initState();
    _text.addListener(_syncText);
    _viewport?.addEventListener('resize', _resize);
    _viewport?.addEventListener('scroll', _resize);
  }

  // Flutter's web text editor isn't active while a platform view is editing.
  // Account for the visible viewport, including Safari's automatic panning.
  void _updateViewport() {
    final view = _viewport;
    if (!_focused || view == null || view.scale != 1) {
      widget.onViewport(null);
      return;
    }
    widget.onViewport(
      Rect.fromLTWH(view.offsetLeft, view.offsetTop, view.width, view.height),
    );
  }

  void _syncText() {
    final el = _area;
    if (el == null || el.value == _text.text) return;
    el.value = _text.text;
    _measure();
  }

  void _measure() {
    final el = _area;
    if (el == null || !el.isConnected) return;
    final scroll = el.scrollTop;
    el.style.height = 'auto';
    final h = el.scrollHeight.toDouble().clamp(48.0, 114.0);
    el.style.height = '100%';
    el.scrollTop = scroll;
    if (_height != h && mounted) setState(() => _height = h);
  }

  void _submit(web.Event event) {
    event.preventDefault();
    if (_text.text.trim().isNotEmpty) {
      widget.field.onSubmitted?.call(_text.text);
    }
  }

  void _attach(Object element) {
    final el = _area = element as web.HTMLTextAreaElement;
    el
      ..rows = 1
      ..value = _text.text
      ..maxLength = widget.field.maxLength!
      ..setAttribute('enterkeyhint', 'send')
      ..inputMode = 'text'
      ..autocomplete = 'off'
      ..onfocus = ((web.Event _) {
        _focused = true;
        // Safari focuses the textarea independently of Flutter. Otherwise
        // Space or Enter can activate the last focused dialog button.
        widget.field.focusNode!.requestFocus();
        _updateViewport();
      }).toJS
      ..onblur = ((web.Event _) {
        _focused = false;
        final focus = widget.field.focusNode!;
        if (focus.hasPrimaryFocus) focus.unfocus();
        _updateViewport();
      }).toJS
      ..oninput = ((web.Event _) {
        final value = el.value;
        _text.value = TextEditingValue(
          text: value,
          selection: TextSelection(
            baseOffset: el.selectionStart,
            extentOffset: el.selectionEnd,
          ),
        );
        widget.field.onChanged?.call(value);
        _measure();
      }).toJS
      ..onkeydown = ((web.KeyboardEvent e) {
        if (e.key == 'Enter' && !e.shiftKey && !e.isComposing) _submit(e);
      }).toJS
      ..onbeforeinput = ((web.InputEvent e) {
        if (!e.isComposing &&
            e.inputType == 'insertLineBreak' &&
            e.cancelable) {
          _submit(e);
        }
      }).toJS;
    el.style.cssText = '''
      display:block; pointer-events:auto; touch-action:auto;
      -webkit-user-select:text; user-select:text; -webkit-appearance:none;
      background:transparent; border:0; outline:0; resize:none;
      box-sizing:border-box; width:100%; height:100%; margin:0;
      padding:13px 14px; font: 400 16px/22px -apple-system, sans-serif;
      overflow-y:auto;''';
    _style();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _style() {
    final el = _area;
    if (el == null) return;
    final hint = widget.field.decoration!.hintText!;
    el.placeholder = hint;
    el.setAttribute('aria-label', hint);
    final colors = Theme.of(context).colorScheme;
    String hex(Color color) =>
        '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
    el.style.color = hex(colors.onSurface);
    el.style.setProperty('caret-color', hex(colors.primary));
    el.style.setProperty('color-scheme', colors.brightness.name);
  }

  @override
  Widget build(BuildContext context) {
    _style();
    return Focus(
      focusNode: widget.field.focusNode,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (!focused && _focused) _area?.blur();
      },
      onKeyEvent: (_, event) {
        // Keep dialog navigation, but let Safari perform native text edits.
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.tab || key == LogicalKeyboardKey.escape) {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.skipRemainingHandlers;
      },
      child: SizedBox(
        height: widget.field.maxLines == 1 ? 48 : _height,
        child: HtmlElementView.fromTagName(
          tagName: 'textarea',
          onElementCreated: _attach,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _text.removeListener(_syncText);
    _viewport?.removeEventListener('resize', _resize);
    _viewport?.removeEventListener('scroll', _resize);
    final el = _area;
    _area = null;
    if (el != null) {
      el.onfocus = el.onblur = el.oninput = el.onkeydown = el.onbeforeinput =
          null;
      el.blur();
    }
    super.dispose();
  }
}
