import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mathhub/records.dart';
import 'package:mathhub/content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Supabase client isolates learners, retries failed writes, and recovers cloud history', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final rows = <String, dynamic>{};
    final profiles = <String, dynamic>{};
    final practice = <String, dynamic>{};
    final matches = <String, dynamic>{};
    final duel = DuelRecord(
      difficulty: 1,
      cloudBot: true,
      player: [0, 1, 3],
      bot: [1, 2, 2],
      answers: [0, 1, 2],
    );
    var reject = false;
    int requests = 0;
    String sessionId = 'learner-a';
    final http = MockClient((req) async {
      Response json(Object value, [int status = 200]) => Response(
        jsonEncode(value),
        status,
        request: req,
        headers: {'content-type': 'application/json'},
      );

      requests++;
      if (req.url.path.endsWith('/token')) {
        final expiry = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
        final payload = base64Url.encode(
          utf8.encode(jsonEncode({'sub': sessionId, 'exp': expiry})),
        );
        return json({
          'access_token': 'e30.$payload.local',
          'expires_in': 3600,
          'expires_at': expiry,
          'token_type': 'bearer',
          'refresh_token': 'local',
          'user': {
            'id': sessionId,
            'aud': 'authenticated',
            'app_metadata': {},
            'user_metadata': {},
            'created_at': '2026-01-01T00:00:00Z',
          },
        });
      }
      if (req.url.path.endsWith('/logout')) {
        return Response('', 204, request: req);
      }
      if (req.url.path.endsWith('/mathhub_profiles')) {
        if (req.method == 'POST') {
          if (reject) return json({'message': 'offline', 'code': 'TEST'}, 400);
          final data = jsonDecode(req.body);
          expect(data['learner_id'], sessionId);
          expect(req.headers['Prefer'], contains('merge-duplicates'));
          profiles[sessionId] = data;
          return Response('', 201, request: req);
        }
        expect(req.url.queryParameters['learner_id'], 'eq.$sessionId');
        return json([if (profiles.containsKey(sessionId)) profiles[sessionId]]);
      }
      if (req.url.path.endsWith('/mathhub_duels')) {
        if (req.method == 'POST') {
          expect(req.headers['Prefer'], contains('ignore-duplicates'));
          for (final row in jsonDecode(req.body)) {
            expect(row['learner_id'], sessionId);
            expect(row.containsKey('player_score'), isFalse);
            matches.putIfAbsent(row['match_id'], () => row);
          }
          // Simulate a lost response after the first successful insert.
          if (reject) return json({'message': 'retry', 'code': 'TEST'}, 400);
          return Response('', 201, request: req);
        }
        expect(req.url.queryParameters['learner_id'], 'eq.$sessionId');
        expect(req.url.queryParameters['course'], 'eq.f2-c13-v1');
        return json(
          matches.values.where((r) => r['learner_id'] == sessionId).toList(),
        );
      }
      if (req.url.path.endsWith('/mathhub_practice')) {
        if (req.method == 'POST') {
          if (reject) return json({'message': 'offline', 'code': 'TEST'}, 400);
          expect(req.headers['Prefer'], contains('ignore-duplicates'));
          for (final row in jsonDecode(req.body)) {
            expect(row['learner_id'], sessionId);
            practice[row['attempt_id']] = row;
          }
          return Response('', 201, request: req);
        }
        expect(req.url.queryParameters['learner_id'], 'eq.$sessionId');
        expect(req.url.queryParameters['course'], 'eq.f2-c13-v1');
        return json(
          practice.values.where((r) => r['learner_id'] == sessionId).toList(),
        );
      }
      expect(req.url.path, '/rest/v1/mathhub_results');
      if (req.method == 'POST') {
        if (reject) return json({'message': 'offline', 'code': 'TEST'}, 400);
        expect(req.headers['Prefer'], contains('ignore-duplicates'));
        for (final row in jsonDecode(req.body)) {
          expect(row['learner_id'], sessionId);
          rows['$sessionId.${row["entry_id"]}'] = row;
        }
        return Response('', 201, request: req);
      }
      expect(req.url.queryParameters['learner_id'], 'eq.$sessionId');
      return json(
        rows.values.where((row) => row['learner_id'] == sessionId).toList(),
      );
    });
    final db = SupabaseClient(
      'https://mathhub.invalid',
      'public-fixture',
      httpClient: http,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(db.dispose);
    final s = LearningStore(prefs, db);
    addTearDown(s.dispose);
    Future<void> settled() async {
      for (int i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        if (!s.syncing) return;
      }
      fail('Sync did not finish');
    }

    Future<void> login() async {
      await db.auth.signInWithPassword(
        email: 'test@example.invalid',
        password: 'fixture',
      );
      await settled();
      expect(s.owner, sessionId);
    }

    s.complete(0, 2);
    s.saveProfile(
      StudentProfile(displayName: 'Guest', schoolForm: 3, avatar: 0),
    );
    s.recordPractice(0, 2);
    s.recordDuel(duel);
    expect(s.activity.wins, 1);
    expect(s.activity.pendingDuels, isEmpty);
    expect(requests, 0);
    await login();
    expect(s.activity.count, 0);
    expect(s.profile, isNull);
    expect(s.activity.practice, isEmpty);
    expect(s.activity.games, 0);
    reject = true;
    s.recordDuel(duel);
    await settled();
    expect(s.failed, isTrue);
    expect(s.activity.pendingDuels, hasLength(1));
    expect(matches, hasLength(1));
    s.saveProfile(
      StudentProfile(displayName: 'Learner A', schoolForm: 5, avatar: 2),
    );
    s.recordPractice(11, 3);
    s.complete(1, 1);
    await settled();
    expect(s.failed, isTrue);
    expect(s.activity.pending, {'lesson-2'});
    reject = false;
    await s.sync();
    expect(s.failed, isFalse);
    expect(s.activity.pending, isEmpty);
    expect(s.activity.pendingPractice, isEmpty);
    expect(s.activity.pendingDuels, isEmpty);
    expect(matches, hasLength(1));
    expect(s.activity.games, 1);
    expect(practice.length, 1);
    expect(profiles[sessionId]['school_form'], 5);
    s.saveProfile(
      StudentProfile(displayName: 'Renamed', schoolForm: 2, avatar: 4),
    );
    await settled();
    expect(profiles[sessionId]['avatar'], 4);
    expect(rows.length, 1);
    for (final (i, q) in quiz.indexed) {
      s.answerQuiz(i, q.correct);
    }
    await settled();
    expect(rows.length, 2);
    final key = s.cacheKey;
    await db.auth.signOut(scope: SignOutScope.local);
    await settled();
    expect(s.activity.finished(0), isTrue);
    expect(s.profile?.displayName, 'Guest');
    expect(s.activity.games, 1);
    expect(s.activity.duels.keys.single, isNot(matches.keys.single));
    expect(s.activity.practice.values.single.question, 0);
    expect(s.activity.finished(1), isFalse);
    await prefs.remove(key);
    await prefs.remove('mathhub.profile.v1.learner-a');
    sessionId = 'learner-b';
    await login();
    expect(s.activity.games, 0);
    expect(s.activity.count, 0);
    expect(s.activity.attempts, isEmpty);
    expect(s.profile, isNull);
    expect(s.activity.practice, isEmpty);
    await db.auth.signOut(scope: SignOutScope.local);
    await settled();
    sessionId = 'learner-a';
    await login();
    expect(s.activity.finished(1), isTrue);
    expect(s.activity.best, 8);
    expect(s.activity.wins, 1);
    expect(s.activity.duels.values.single.toJson(), duel.toJson());
    expect(s.profile?.displayName, 'Renamed');
    expect(s.activity.practice.values.single.choice, 3);
    expect(s.activity.practice.values.single.question, 11);
    expect(practice.length, 1);
  });
}
