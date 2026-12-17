import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// The QR carries a random rendezvous token, never the reusable room code.
/// Only the waiting host can resolve it. The timestamp also lets a phone
/// display an expired link immediately without opening a connection.
class RoyaleQr {
  const RoyaleQr._(this.token, this.until);
  static const lifetime = Duration(minutes: 2);
  static final _format = RegExp(r'^([a-f0-9]{32})\.([0-9]{13})$');
  static final _nonce = RegExp(r'^[a-f0-9]{32}$');
  final String token;
  final DateTime until;
  String get value => '$token.${until.millisecondsSinceEpoch}';
  bool get expired => !DateTime.now().isBefore(until);

  static String _id() => const Uuid().v4().replaceAll('-', '');
  static String _topic(String id) => 'mathhub-royale-invite-v1-$id';

  // Read only an invite. Never navigate to a URL supplied by a scanned image.
  static RoyaleQr? fromScan(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null || !['http', 'https'].contains(uri.scheme)) return null;
    final route = Uri.tryParse(uri.fragment);
    if (route == null || route.path != '/royale') return null;
    final params = route.queryParametersAll['invite'];
    if (params == null || params.length != 1) return null;
    return parse(params.single);
  }

  static RoyaleQr? parse(String value) {
    final match = _format.firstMatch(value);
    if (match == null) return null;
    return RoyaleQr._(
      match[1]!,
      DateTime.fromMillisecondsSinceEpoch(int.parse(match[2]!)),
    );
  }

  Future<String?> redeem(SupabaseClient db) async {
    if (expired) return null;
    final channel = db.channel(_topic(token));
    final nonce = _id();
    final answer = Completer<String?>();
    void finish(String? room) {
      if (!answer.isCompleted) answer.complete(room);
    }

    try {
      channel
          .onBroadcast(
            event: 'room',
            callback: (payload) {
              final code = payload['code'];
              if (payload['nonce'] == nonce &&
                  code is String &&
                  RegExp(r'^[A-HJ-NP-Z2-9]{8}$').hasMatch(code)) {
                finish(expired ? null : code);
              }
            },
          )
          .subscribe((status, error) async {
            if (status != RealtimeSubscribeStatus.subscribed || expired) {
              finish(null);
            } else if (!answer.isCompleted) {
              try {
                await channel.sendBroadcastMessage(
                  event: 'join',
                  payload: {'nonce': nonce},
                );
              } catch (_) {
                finish(null);
              }
            }
          });
      return await answer.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () => null,
      );
    } finally {
      unawaited(db.removeChannel(channel));
    }
  }
}

/// Owned by one host arena, independent of the manual room and match traffic.
class RoyaleQrHost {
  RoyaleQrHost(this.db, this.room);
  final SupabaseClient db;
  final String room;
  RealtimeChannel? _channel;
  Timer? _timer;

  Future<RoyaleQr?> issue() async {
    close();
    final id = RoyaleQr._id();
    final channel = _channel = db.channel(RoyaleQr._topic(id));
    final ready = Completer<bool>();
    final age = Stopwatch();
    RoyaleQr? invite;
    try {
      channel
          .onBroadcast(
            event: 'join',
            callback: (payload) async {
              final nonce = payload['nonce'];
              // Recheck on every request, including when timers were throttled in
              // a background tab. A changed timestamp on the phone cannot extend it.
              if (_channel != channel ||
                  invite == null ||
                  invite.expired ||
                  age.elapsed >= RoyaleQr.lifetime ||
                  nonce is! String ||
                  !RoyaleQr._nonce.hasMatch(nonce)) {
                return;
              }
              try {
                await channel.sendBroadcastMessage(
                  event: 'room',
                  payload: {'nonce': nonce, 'code': room},
                );
              } catch (_) {
                // A guest can retry while the invitation remains open.
              }
            },
          )
          .subscribe((status, error) {
            if (!ready.isCompleted) {
              ready.complete(status == RealtimeSubscribeStatus.subscribed);
            }
          });
      final connected = await ready.future.timeout(const Duration(seconds: 8));
      if (_channel != channel || !connected) return null;
      age.start();
      invite = RoyaleQr._(id, DateTime.now().add(RoyaleQr.lifetime));
      _timer = Timer(RoyaleQr.lifetime, close);
      return invite;
    } catch (_) {
      return null;
    } finally {
      if (invite == null && _channel == channel) close();
    }
  }

  void close() {
    _timer?.cancel();
    final old = _channel;
    _channel = null;
    if (old != null) unawaited(db.removeChannel(old));
  }
}
