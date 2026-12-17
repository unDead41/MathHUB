import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'icon_motion.dart';

class RoyaleView extends StatelessWidget {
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
  Widget build(BuildContext context) => Center(
    child: FilledButton.icon(
      onPressed: onExit,
      icon: const MotionIcon(Icons.arrow_back),
      label: Text(
        english
            ? 'Open MathHUB in a browser to play'
            : 'Buka MathHUB dalam pelayar untuk bermain',
      ),
    ),
  );
}
