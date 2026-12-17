import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appBuildName;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:web/web.dart' as web;

import 'royale_qr.dart';

const _tag = 'mathhub-royale';

Future<void> _loadArena() async {
  if (web.window.customElements.get(_tag) != null) return;
  final script = web.HTMLScriptElement()
    ..src = 'assets/royale.js?v=${appBuildName ?? "dev"}';
  final loaded = Completer<void>();
  script.onload = ((web.Event _) => loaded.complete()).toJS;
  script.onerror = ((web.Event _) => loaded.completeError(
    StateError('royale.js'),
  )).toJS;
  web.document.head!.append(script);
  try {
    await loaded.future.timeout(const Duration(seconds: 15));
    if (web.window.customElements.get(_tag) == null) throw StateError(_tag);
  } finally {
    script.remove();
  }
}

class RoyaleView extends StatefulWidget {
  const RoyaleView({
    super.key,
    required this.options,
    required this.client,
    required this.room,
    required this.english,
    required this.onExit,
  });
  final String options;
  final SupabaseClient? client;
  final String room;
  final bool english;
  final VoidCallback onExit;

  @override
  State<RoyaleView> createState() => _RoyaleViewState();
}

class _RoyaleViewState extends State<RoyaleView> {
  late Future<void> load = connect();
  RealtimeChannel? channel;
  RoyaleQrHost? qr;
  web.HTMLElement? view;
  late final bool isHost = jsonDecode(widget.options)['host'] == true;
  late final String peerId = const Uuid()
      .v4()
      .replaceAll('-', '')
      .substring(0, 24);
  String get topic => 'mathhub-royale-v2-${widget.room}';

  Future<void> connect() async {
    await _loadArena();
    if (!mounted || widget.room.isEmpty) return;
    final db = widget.client;
    if (db == null) throw StateError('Offline');
    final ready = Completer<void>();
    // A single inbox per participant. Only the host sees offers. Answers
    // are addressed to one guest, never fanned out to the entire lobby.
    final room = db.channel(isHost ? topic : '$topic-$peerId');
    channel = room;
    room
        .onBroadcast(
          event: 'signal',
          callback: (payload) {
            // REST batch broadcasts wrap the message in a payload field.
            final body = payload['payload'];
            final data = body is Map ? body['data'] : payload['data'];
            if (mounted &&
                channel == room &&
                data is String &&
                data.length < 24000) {
              view?.dispatchEvent(
                web.CustomEvent(
                  'royale-signal-in',
                  web.CustomEventInit(detail: data.toJS),
                ),
              );
            }
          },
        )
        .subscribe((status, error) {
          if (!mounted || channel != room) return;
          if (status == RealtimeSubscribeStatus.subscribed) {
            if (!ready.isCompleted) ready.complete();
          } else if (!ready.isCompleted) {
            ready.completeError(StateError('Room offline'));
          } else {
            view?.dispatchEvent(web.Event('royale-signal-error'));
          }
        });
    try {
      await ready.future.timeout(const Duration(seconds: 10));
    } catch (_) {
      disconnect();
      rethrow;
    }
  }

  void disconnect() {
    qr?.close();
    qr = null;
    final room = channel;
    view = null;
    channel = null;
    if (room != null) unawaited(widget.client!.removeChannel(room));
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }

  Future<void> sendSignal(String data) async {
    final db = widget.client;
    final current = channel;
    if (db == null || current == null || data.length >= 24000) return;
    RealtimeChannel? outbox;
    try {
      final msg = jsonDecode(data);
      if (msg is! Map || msg['from'] != peerId) return;
      final to = msg['to'];
      if (isHost) {
        if (to is! String ||
            !RegExp(r'^[a-f0-9]{24}$').hasMatch(to) ||
            !const ['answer', 'reject'].contains(msg['kind'])) {
          return;
        }
      } else if (msg['kind'] != 'offer' || to != null) {
        return;
      }
      // A non-subscribed channel uses the JSON batch endpoint in the
      // pinned realtime_client. httpSend emits a binary WebSocket message
      // that this client's onBroadcast listener cannot decode.
      outbox = db.channel(isHost ? '$topic-$to' : topic);
      final response = await outbox
          .sendBroadcastMessage(event: 'signal', payload: {'data': data})
          .timeout(const Duration(seconds: 5));
      if (response != ChannelResponse.ok) throw StateError('Signal failed');
    } catch (_) {
      if (!isHost && mounted && channel == current) {
        view?.dispatchEvent(web.Event('royale-signal-error'));
      }
    } finally {
      if (outbox != null) unawaited(db.removeChannel(outbox));
    }
  }

  void attach(Object element) {
    final arena = element as web.HTMLElement;
    view = arena;
    arena.setAttribute('peer-id', peerId);
    void openInvite(web.Event event) async {
      final db = widget.client;
      if (!mounted || view != arena || db == null || widget.room.isEmpty) {
        return;
      }
      final host = qr ??= RoyaleQrHost(db, widget.room);
      final invite = await host.issue();
      if (mounted && view == arena && qr == host) {
        arena.dispatchEvent(
          web.CustomEvent(
            'royale-qr-ready',
            web.CustomEventInit(detail: (invite?.value ?? '').toJS),
          ),
        );
      }
    }

    arena.addEventListener('royale-qr-open', openInvite.toJS);
    arena.addEventListener(
      'royale-qr-close',
      ((web.Event _) {
        qr?.close();
        qr = null;
      }).toJS,
    );
    arena.addEventListener(
      'royale-signal-out',
      ((web.CustomEvent event) {
        if (mounted && view == arena) {
          unawaited(sendSignal((event.detail as JSString).toDart));
        }
      }).toJS,
    );
    arena.style.cssText =
        'display:block;width:100%;height:100%;pointer-events:auto;';
    arena.setAttribute('config', widget.options);
    arena.addEventListener(
      'royale-exit',
      ((web.Event event) {
        if (mounted) widget.onExit();
      }).toJS,
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: load,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.english
                    ? 'Could not connect. Check your connection.'
                    : 'Gagal menyambung. Semak sambungan internet.',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() => load = connect()),
                child: Text(widget.english ? 'Try again' : 'Cuba lagi'),
              ),
              TextButton(
                onPressed: widget.onExit,
                child: Text(
                  widget.english ? 'Back to lobby' : 'Kembali ke lobi',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }
      return HtmlElementView.fromTagName(
        tagName: _tag,
        onElementCreated: attach,
      );
    },
  );
}
