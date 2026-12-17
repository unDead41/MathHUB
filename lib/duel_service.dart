part of 'main.dart';

// Resolve all bot moves before displaying the first question. The request has
// no learner answers, profile data or precomputed local bot choices.
Future<List<RoundData>?> simulateDuel(
  SupabaseClient client,
  int level,
  List<RoundData> rounds,
) async {
  try {
    final specs = [
      for (final r in rounds)
        {
          'total': r.pieces.labels.length,
          'event': r.favourable,
          'options': [
            for (final fraction in r.item.choices)
              int.parse(fraction.split('/').first),
          ],
        },
    ];
    final rows = await client
        .rpc(
          'mathhub_simulate_duel',
          params: {'p_level': level, 'p_rounds': specs},
        )
        .timeout(const Duration(seconds: 4));
    if (rows is! List || rows.length != rounds.length) return null;
    final resolved = <RoundData>[];
    for (final (i, r) in rounds.indexed) {
      final pick = rows[i]['choice'] as int;
      final hits = rows[i]['hits'] as int;
      if (rows[i]['trials'] != r.trials ||
          hits < 0 ||
          hits > r.trials ||
          pick < 0 ||
          pick > 3) {
        return null;
      }
      final options = specs[i]['options'] as List<int>;
      int error(int n) => (n * r.trials - hits * r.pieces.labels.length).abs();
      if (options.any((n) => error(n) < error(options[pick]))) return null;
      resolved.add(
        RoundData(r.item, pick, hits, r.trials, r.pieces, r.favourable),
      );
    }
    return resolved;
  } on Object {
    // Keep the existing independent local simulation for the entire match.
    return null;
  }
}

class _DuelHistory extends StatelessWidget {
  const _DuelHistory();
  @override
  Widget build(BuildContext c) {
    final store = c.state;
    final a = store.activity;
    final recent = a.duels.values.toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
    final status = store.localError && store.owner == null
        ? c.t('Storan peranti tidak tersedia.', 'Device storage unavailable.')
        : store.owner == null
        ? c.t(
            'Rekod perlawanan disimpan pada peranti ini.',
            'Match history is stored on this device.',
          )
        : a.pendingDuels.isNotEmpty
        ? c.t('Menunggu penyegerakan perlawanan.', 'Waiting to sync matches.')
        : c.t(
            'Perlawanan baharu disegerakkan dengan akaun anda.',
            'New matches sync with your account.',
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(status, style: style(14, color: c.p.onSurfaceVariant)),
        if (recent.isNotEmpty) ...[
          gap16,
          Text(
            c.t('Perlawanan terkini', 'Recent matches'),
            style: style(15, weight: 650),
          ),
          for (final d in recent.take(5)) ...[gap12, _MatchLine(duel: d)],
        ],
      ],
    );
  }
}

class _MatchLine extends StatelessWidget {
  const _MatchLine({required this.duel});
  final DuelRecord duel;
  @override
  Widget build(BuildContext c) {
    final d = duel;
    final date = MaterialLocalizations.of(c)
        .formatShortDate(d.playedAt.toLocal());
    final outcome = d.playerScore == d.botScore
        ? c.t('Seri', 'Draw')
        : d.playerScore > d.botScore
        ? c.t('Menang', 'Won')
        : c.t('Kalah', 'Lost');
    final size = d.answers.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${c.tr(_levels[d.difficulty])}  ·  $outcome',
                style: style(15, weight: 620),
              ),
              Text(
                '${c.t("Anda", "You")}  ${d.playerScore} – ${d.botScore}  AI',
                style: style(15, weight: 680, color: c.p.primary),
              ),
            ],
          ),
        ),
        Text(
          '$date  ·  ${c.t("$size pusingan", "$size rounds")}',
          style: style(13, color: c.p.onSurfaceVariant),
        ),
      ],
    );
  }
}
