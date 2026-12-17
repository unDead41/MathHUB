import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:mathhub/main.dart';
import 'package:mathhub/records.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

List<Map<String, dynamic>> catalog({bool legacy = false}) {
  List<dynamic> release(String suffix) {
    final sql = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .singleWhere((f) => f.path.endsWith(suffix))
        .readAsStringSync();
    return jsonDecode(sql.split(r'$catalog$')[1]) as List;
  }

  final rows = release('_mathhub_games.sql');
  final updated = release('_mathhub_bank_terms.sql');
  return [
    for (final (i, row) in rows.indexed)
      {
        ...row as Map<String, dynamic>,
        if (!legacy) ...{
          ...updated[i] as Map<String, dynamic>,
          'content_revision': 2,
        },
        'module_no': i ~/ 6 + 1,
        'difficulty': i % 6 ~/ 2,
      },
  ];
}

SupabaseClient fixture(Object Function(Request) body) {
  final db = SupabaseClient(
    'https://mathhub.invalid',
    'public-fixture',
    httpClient: MockClient(
      (req) async => Response.bytes(
        utf8.encode(jsonEncode(body(req))),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
        request: req,
      ),
    ),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  addTearDown(db.dispose);
  return db;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('v1 keys stay fixed while bilingual content comes from the release', () {
    final rows = catalog();
    final loaded = decodeCatalog(rows, bank);
    expect(loaded, hasLength(24));
    for (final (i, q) in loaded.indexed) {
      final local = bank[i];
      final row = rows[i];
      expect(q.prompt, (row['prompt_ms'], row['prompt_en']));
      expect(q.prompt, local.prompt);
      expect(q.hint, (row['hint_ms'], row['hint_en']));
      expect(q.hint, local.hint);
      expect(row['correct'], local.correct);
      expect(q.correct, local.correct);
      expect(q.choices, local.choices);
      expect(
        q.steps.map((s) => (s.ms, s.en, s.calculation, s.tex)),
        local.steps.map((s) => (s.ms, s.en, s.calculation, s.tex)),
      );
    }
    for (final invalid in [
      catalog(legacy: true),
      catalog()..last['content_revision'] = 1,
      catalog()..removeLast(),
      catalog()..first['question_id'] = 2,
      catalog()..first['correct'] = 2,
      catalog()..first['choices'] = ['a', 'a', 'b', 'c'],
      catalog()..first['hint_en'] = '',
      catalog()..first['steps'] = [],
      catalog()
        ..first['steps'] = [
          {'ms': 'abc', 'en': ' '},
        ],
    ]) {
      expect(() => decodeCatalog(invalid, bank), throwsFormatException);
    }
  });

  test(
    'old cached or hosted wording cannot replace the current bank',
    () async {
      final old = catalog(legacy: true);
      SharedPreferences.setMockInitialValues({
        'mathhub.catalog.f2-c13-v1': jsonEncode(old),
      });
      final prefs = await SharedPreferences.getInstance();
      var rows = old;
      final store = LearningStore(prefs, fixture((_) => rows));
      addTearDown(store.dispose);
      await store.loadBank(bank);
      expect(
        (store.questions ?? bank)[6].prompt.$1,
        contains('ruang sampel (S)'),
      );
      rows = catalog()..first['prompt_ms'] = 'Versi baharu';
      await store.loadBank(bank);
      rows = old;
      await store.loadBank(bank);
      expect(store.questions?.first.prompt.$1, 'Versi baharu');
      final offline = LearningStore(prefs);
      addTearDown(offline.dispose);
      await offline.loadBank(bank);
      expect(offline.questions?.first.prompt.$1, 'Versi baharu');
      expect(offline.questions?[6].prompt.$2, contains('sample space (S)'));
    },
  );

  test(
    'a guest receives content updates and keeps the last complete bank offline',
    () async {
      SharedPreferences.setMockInitialValues({
        'mathhub.catalog.f2-c13-v1': 'malformed',
      });
      final prefs = await SharedPreferences.getInstance();
      final rows = catalog()..first['prompt_ms'] = 'Versi baharu';
      final db = fixture((req) {
        expect(req.method, 'GET');
        expect(req.url.path, '/rest/v1/mathhub_questions');
        expect(req.url.queryParameters['select'], contains('content_revision'));
        expect(req.url.queryParameters['published'], 'eq.true');
        expect(req.url.queryParameters['course'], 'eq.f2-c13-v1');
        expect(req.url.queryParameters['order'], startsWith('question_id.asc'));
        return rows;
      });
      final first = LearningStore(prefs, db);
      addTearDown(first.dispose);
      await first.loadBank(bank);
      expect(first.questions?.first.prompt.$1, 'Versi baharu');
      rows.removeLast();
      await first.loadBank(bank);
      expect(first.questions, hasLength(24));
      final offline = LearningStore(prefs);
      addTearDown(offline.dispose);
      await offline.loadBank(bank);
      expect(offline.questions?.first.prompt.$1, 'Versi baharu');
      expect(offline.activity.practice, isEmpty);
    },
  );

  test('the bot RPC uses only the event and options and rejects partial or impossible replies', () async {
    final random = Random(82);
    final rounds = List.generate(5, (i) => RoundData.generate(i, 100, random));
    final results = [
      for (final r in rounds)
        {'choice': r.botChoice, 'hits': r.hits, 'trials': r.trials},
    ];
    final db = fixture((req) {
      expect(req.url.path, '/rest/v1/rpc/mathhub_simulate_duel');
      final data = jsonDecode(req.body);
      expect(data.keys, unorderedEquals(['p_level', 'p_rounds']));
      expect(data['p_level'], 1);
      for (final spec in data['p_rounds']) {
        expect(spec.keys, unorderedEquals(['total', 'event', 'options']));
      }
      return results;
    });
    final got = await simulateDuel(db, 1, rounds);
    expect(got?.map((r) => r.botChoice), rounds.map((r) => r.botChoice));
    results.first['hits'] = 101;
    expect(await simulateDuel(db, 1, rounds), isNull);
    results.removeAt(0);
    expect(await simulateDuel(db, 1, rounds), isNull);
  });

  test(
    'legacy totals survive retries, a draw, a loss and a damaged cached match',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      store.matchFinished(true);
      store.matchFinished(false);
      final input = [1, 2, 3];
      for (final bot in [
        [0, 0, 0],
        [1, 2, 0],
        [1, 2, 3],
      ]) {
        store.recordDuel(
          DuelRecord(
            difficulty: 2,
            cloudBot: false,
            player: [1, 2, 0],
            bot: bot,
            answers: input,
          ),
        );
      }
      input.clear();
      final saved = jsonDecode(store.activity.encode());
      saved['duels']['aaaa1111-1111-4111-8111-111111111111'] = {};
      final restored = Activity.decode(jsonEncode(saved));
      expect(restored.duels, hasLength(3));
      expect(restored.games, 5);
      expect(restored.wins, 2);
      expect(restored.pendingDuels, isEmpty);
      expect(Activity.decode(restored.encode()).games, 5);
      expect(
        () => DuelRecord(
          difficulty: 2,
          cloudBot: false,
          player: [1, 2, 4],
          bot: [0, 1, 1],
          answers: [0, 1, 2],
        ),
        throwsFormatException,
      );
    },
  );
}
