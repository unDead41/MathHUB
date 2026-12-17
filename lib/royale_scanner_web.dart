import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appBuildName;
import 'package:web/web.dart' as web;

import 'icon_motion.dart';
import 'royale_qr.dart';

extension type _ScanResult._(JSObject _) implements JSObject {
  external String get data;
}

@JS('jsQR')
external _ScanResult? _decode(JSUint8ClampedArray data, int width, int height);

Future<void>? _loading;

Future<void> _loadScanner() async {
  final ready = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = 'assets/royale-scanner.js?v=${appBuildName ?? "dev"}';
  script.onload = ((web.Event _) => ready.complete()).toJS;
  script.onerror = ((web.Event _) => ready.completeError(
    StateError('jsQR'),
  )).toJS;
  web.document.head!.append(script);
  try {
    await ready.future.timeout(const Duration(seconds: 12));
  } catch (_) {
    _loading = null;
    rethrow;
  } finally {
    script.remove();
  }
}

/// Frames and selected photos stay in the browser. Only the decoded
/// invitation identifier is handed to the room page.
class RoyaleScanner extends StatefulWidget {
  const RoyaleScanner({super.key, required this.english, required this.onScan});
  final bool english;
  final ValueChanged<String> onScan;

  @override
  State<RoyaleScanner> createState() => _RoyaleScannerState();
}

class _RoyaleScannerState extends State<RoyaleScanner>
    with WidgetsBindingObserver {
  final canvas = web.HTMLCanvasElement();
  final picker = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  web.HTMLVideoElement? video;
  web.MediaStream? stream;
  Timer? timer;
  int generation = 0;
  bool cameraError = false;
  bool invalid = false;
  bool done = false;

  String t(String ms, String en) => widget.english ? en : ms;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: .5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
    picker.onchange = ((web.Event _) {
      final file = picker.files?.item(0);
      if (file != null) unawaited(readPhoto(file));
      picker.value = '';
    }).toJS;
  }

  void stop() {
    generation++;
    timer?.cancel();
    for (final track
        in stream?.getTracks().toDart ?? <web.MediaStreamTrack>[]) {
      track.stop();
    }
    stream = null;
    video?.srcObject = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    picker.onchange = null;
    stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      stop();
      setState(() => cameraError = true);
    }
  }

  Future<void> start(web.HTMLVideoElement element) async {
    stop();
    final session = generation;
    video = element
      ..muted = true
      ..playsInline = true
      ..style.cssText =
          'object-fit:cover;width:100%;height:100%;pointer-events:none';
    try {
      await (_loading ??= _loadScanner());
      if (!mounted || session != generation) return;
      final camera = await web.window.navigator.mediaDevices
          .getUserMedia(
            web.MediaStreamConstraints(
              video: web.MediaTrackConstraints(facingMode: 'environment'.toJS),
              audio: false.toJS,
            ),
          )
          .toDart;
      if (!mounted || session != generation) {
        for (final track in camera.getTracks().toDart) {
          track.stop();
        }
        return;
      }
      stream = camera;
      element.srcObject = camera;
      await element.play().toDart;
      if (!mounted || session != generation) return;
      timer = Timer.periodic(const Duration(milliseconds: 220), (_) {
        if (element.readyState < 2) return;
        try {
          readFrame(
            element,
            element.videoWidth,
            element.videoHeight,
            photo: false,
          );
        } catch (_) {
          stop();
          setState(() => cameraError = true);
        }
      });
    } catch (_) {
      if (!mounted || session != generation) return;
      stop();
      setState(() => cameraError = true);
    }
  }

  Future<void> readPhoto(web.File file) async {
    try {
      await (_loading ??= _loadScanner());
      if (!mounted || done) return;
      final bitmap = await web.window.createImageBitmap(file).toDart;
      try {
        if (mounted && !done) {
          readFrame(bitmap, bitmap.width, bitmap.height, photo: true);
        }
      } finally {
        bitmap.close();
      }
    } catch (_) {
      if (mounted) setState(() => invalid = true);
    }
  }

  void readFrame(
    JSObject source,
    int width,
    int height, {
    required bool photo,
  }) {
    if (done || width <= 0 || height <= 0) return;
    final scale = math.min(1.0, (photo ? 1600 : 720) / math.max(width, height));
    final w = (width * scale).round(), h = (height * scale).round();
    if (canvas.width != w) canvas.width = w;
    if (canvas.height != h) canvas.height = h;
    final ctx = canvas.getContext(
      '2d',
      web.CanvasRenderingContext2DSettings(willReadFrequently: true),
    ) as web.CanvasRenderingContext2D;
    ctx.drawImage(source, 0, 0, w, h);
    final result = _decode(ctx.getImageData(0, 0, w, h).data, w, h);
    if (!photo && result == null) return;
    final invite = RoyaleQr.fromScan(result?.data ?? '');
    if (invite == null) {
      if (!invalid) setState(() => invalid = true);
      return;
    }
    done = true;
    stop();
    widget.onScan(invite.value);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (cameraError) ...[
        Text(
          t(
            'Kamera tidak tersedia. Benarkan akses kamera atau pilih gambar kod QR.',
            'Camera unavailable. Allow camera access or choose a QR image.',
          ),
        ),
        TextButton.icon(
          onPressed: () => setState(() {
            cameraError = invalid = false;
          }),
          icon: const MotionIcon(Icons.videocam_outlined),
          label: Text(t('Cuba kamera lagi', 'Retry camera')),
        ).withIconMotion(),
      ] else ...[
        Text(
          t(
            'Halakan kamera ke kod QR hos.',
            'Point the camera at the host’s QR code.',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox.square(
              dimension: 226,
              child: ColoredBox(
                color: const Color(0xff15213a),
                child: HtmlElementView.fromTagName(
                  tagName: 'video',
                  onElementCreated: (e) =>
                      unawaited(start(e as web.HTMLVideoElement)),
                ),
              ),
            ),
          ),
        ),
      ],
      if (invalid)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            t(
              'Kod QR bilik tidak ditemui. Cuba lagi.',
              'No room QR code found. Try again.',
            ),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => picker.click(),
        icon: const MotionIcon(Icons.image_outlined),
        label: Text(t('Pilih gambar QR', 'Choose QR image')),
      ).withIconMotion(),
    ],
  );
}
