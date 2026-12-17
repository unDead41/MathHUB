part of 'records.dart';

// IDs are positions in saved attempts. Reject an incomplete or incompatible
// release as a whole so a refresh cannot silently re-grade a learner's work.
List<Question> decodeCatalog(List<dynamic> rows, List<Question> packaged) {
  if (rows.length != packaged.length || rows.isEmpty) {
    throw const FormatException('Incomplete question bank');
  }
  String label(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('Missing question text');
    }
    return value;
  }

  final result = <Question>[];
  for (final (i, row) in rows.indexed) {
    // The original cache and server release predate the expanded notation.
    // Keep using the bundled bank until an entire compatible release arrives.
    if (row['content_revision'] is! int || row['content_revision'] < 2) {
      throw const FormatException('Outdated question bank');
    }
    final choices = List<String>.unmodifiable(row['choices'] as List);
    if (row['question_id'] != i ||
        row['module_no'] != i ~/ 6 + 1 ||
        row['difficulty'] != i % 6 ~/ 2 ||
        row['correct'] != packaged[i].correct ||
        choices.length != 4 ||
        choices.toSet().length != 4 ||
        choices.indexed.any((e) {
          final parts = e.$2.split('|');
          final bilingual = packaged[i].choices[e.$1].contains('|');
          return parts.length != (bilingual ? 2 : 1) ||
              parts.any((part) => part.trim().isEmpty);
        })) {
      throw const FormatException('Invalid practice question');
    }
    final steps = (row['steps'] as List).cast<Map<String, dynamic>>();
    if (steps.length < 3 || steps.length > 20) {
      throw const FormatException('Invalid worked solution');
    }
    result.add(
      Question(
        (label(row['prompt_ms']), label(row['prompt_en'])),
        choices,
        packaged[i].correct,
        [
          for (final step in steps)
            WorkStep(
              label(step['ms']),
              label(step['en']),
              step['calculation'] as String?,
              step['tex'] as String?,
            ),
        ],
        hint: (label(row['hint_ms']), label(row['hint_en'])),
      ),
    );
  }
  return List.unmodifiable(result);
}

class DuelRecord {
  DuelRecord({
    required this.difficulty,
    required this.cloudBot,
    required List<int> player,
    required List<int> bot,
    required List<int> answers,
    DateTime? playedAt,
  }) : playedAt = (playedAt ?? DateTime.now()).toUtc(),
       player = List.unmodifiable(player),
       bot = List.unmodifiable(bot),
       answers = List.unmodifiable(answers) {
    if (difficulty < 0 ||
        difficulty > 2 ||
        !const [3, 5, 10].contains(answers.length) ||
        player.length != answers.length ||
        bot.length != answers.length ||
        [player, bot, answers].expand((v) => v).any((n) => n < 0 || n > 3)) {
      throw const FormatException('Invalid duel');
    }
  }
  final DateTime playedAt;
  final int difficulty;
  final bool cloudBot;
  final List<int> player, bot, answers;

  int _points(List<int> picks) =>
      answers.indexed.where((e) => picks[e.$1] == e.$2).length;
  int get playerScore => _points(player);
  int get botScore => _points(bot);

  factory DuelRecord.fromJson(Map<String, dynamic> row) => DuelRecord(
    playedAt: DateTime.parse(row['played_at'] as String),
    difficulty: row['difficulty'] as int,
    cloudBot: row['cloud_bot'] as bool,
    player: List<int>.from(row['player_choices']),
    bot: List<int>.from(row['bot_choices']),
    answers: List<int>.from(row['answer_keys']),
  );

  Map<String, dynamic> toJson() => {
    'played_at': playedAt.toIso8601String(),
    'difficulty': difficulty,
    'cloud_bot': cloudBot,
    'player_choices': player,
    'bot_choices': bot,
    'answer_keys': answers,
  };
}

extension _DuelSync on LearningStore {
  Future<void> _uploadDuels(
    SupabaseClient db,
    String id,
    Activity current,
    bool Function() active,
  ) async {
    while (active() && current.pendingDuels.isNotEmpty) {
      final batch = current.pendingDuels.take(50).toList();
      await db
          .from('mathhub_duels')
          .upsert(
            [
              for (final key in batch)
                {
                  'learner_id': id,
                  'course': course,
                  'match_id': key,
                  ...current.duels[key]!.toJson(),
                },
            ],
            onConflict: 'learner_id,course,match_id',
            ignoreDuplicates: true,
          )
          .timeout(const Duration(seconds: 12));
      if (!active()) return;
      current.pendingDuels.removeAll(batch);
      _save();
    }
  }

  Future<void> _readDuels(
    SupabaseClient db,
    String id,
    Activity current,
    bool Function() active,
  ) async {
    for (int start = 0; active(); start += 500) {
      final rows = await db
          .from('mathhub_duels')
          .select(
            'match_id,played_at,difficulty,cloud_bot,player_choices,bot_choices,answer_keys',
          )
          .eq('learner_id', id)
          .eq('course', course)
          .order('match_id')
          .range(start, start + 499)
          .timeout(const Duration(seconds: 12));
      if (!active()) return;
      for (final row in rows) {
        current.duels[row['match_id'] as String] = DuelRecord.fromJson(row);
      }
      if (rows.length < 500) break;
    }
  }
}
