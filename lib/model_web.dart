import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

final hasModels = web.window.customElements.get('mathhub-model') != null;

Widget modelView(String data) => IgnorePointer(child: _Model(data));

class _Model extends StatefulWidget {
  const _Model(this.data);
  final String data;
  @override
  State<_Model> createState() => _ModelState();
}

class _ModelState extends State<_Model> {
  web.HTMLElement? element;
  bool? reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = MediaQuery.disableAnimationsOf(context);
    if (next == reduced) return;
    reduced = next;
    element?.setAttribute('data-reduce', '$next');
  }

  @override
  void didUpdateWidget(_Model oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      element?.setAttribute('data-scene', widget.data);
    }
  }

  @override
  Widget build(BuildContext c) => HtmlElementView.fromTagName(
    tagName: 'mathhub-model',
    onElementCreated: (e) {
      element = e as web.HTMLElement;
      element!.style.cssText =
          'display:block;width:100%;height:100%;pointer-events:none;';
      element!.setAttribute('data-reduce', '$reduced');
      element!.setAttribute('data-scene', widget.data);
    },
  );
}
