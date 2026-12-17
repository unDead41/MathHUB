import 'dart:js_interop';

import 'package:web/web.dart' as web;

web.AudioContext? _context;

// Two short pitch glides. Browsers may block audio until the first gesture.
Future<void> playWhistle() async {
  try {
    final audio = _context ??= web.AudioContext();
    if (audio.state == 'suspended') await audio.resume().toDart;
    if (audio.state != 'running' || web.document.hidden) return;
    final now = audio.currentTime;
    for (final (offset, from, to) in [(0.0, 990, 1320), (.32, 1320, 1175)]) {
      final start = now + offset;
      final note = audio.createOscillator();
      final gain = audio.createGain();
      note.frequency
        ..setValueAtTime(from.toDouble(), start)
        ..linearRampToValueAtTime(to.toDouble(), start + .16);
      gain.gain
        ..setValueAtTime(0, start)
        ..linearRampToValueAtTime(.019, start + .06)
        ..linearRampToValueAtTime(0, start + .28);
      note.connect(gain);
      gain.connect(audio.destination);
      note.start(start);
      note.stop(start + .29);
    }
  } catch (_) {
    // The visual notes also work without sound.
  }
}

/// Short, low-volume notes generated locally in response to a user gesture.
Future<void> playChime({bool success = false}) async {
  try {
    final audio = _context ??= web.AudioContext();
    if (audio.state == 'suspended') await audio.resume().toDart;
    if (audio.state != 'running') return;
    final now = audio.currentTime;
    void note(double pitch, double start) {
      final oscillator = audio.createOscillator();
      final level = audio.createGain();
      oscillator.frequency.value = pitch;
      level.gain
        ..setValueAtTime(0, start)
        ..linearRampToValueAtTime(.045, start + .012)
        ..exponentialRampToValueAtTime(.0001, start + .22);
      oscillator.connect(level);
      level.connect(audio.destination);
      oscillator.start(start);
      oscillator.stop(start + .23);
    }

    note(success ? 523.25 : 392, now);
    if (success) note(783.99, now + .09);
  } catch (_) {
    // Lessons still work if this browser blocks Web Audio.
  }
}
