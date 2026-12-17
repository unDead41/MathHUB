import 'package:flutter/material.dart';

class RoyaleScanner extends StatelessWidget {
  const RoyaleScanner({super.key, required this.english, required this.onScan});
  final bool english;
  final ValueChanged<String> onScan;

  @override
  Widget build(BuildContext context) => Text(
    english
        ? 'Open MathHUB in a browser to scan a QR code.'
        : 'Buka MathHUB dalam pelayar untuk mengimbas kod QR.',
    textAlign: TextAlign.center,
  );
}
