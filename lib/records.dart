import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'content.dart';
import 'identity.dart';

part 'learning.dart';
part 'game_data.dart';

class Activity {
  final Map<String, List<int>> results = {};
  final Set<String> pending = {};
  final List<int> draft = [];
  final practice = <String, PracticeAnswer>{};
  final pendingPractice = <String>{};
  int? lastUnit;
  // The old local counters have no match IDs. Keep them separate so a
  // cloud refresh never counts the same finished match twice.
  int _legacyGames = 0, _legacyWins = 0;
  final duels = <String, DuelRecord>{};
  final pendingDuels = <String>{};
  int get games => _legacyGames + duels.length;
  int get wins =>
      _legacyWins +
      duels.values.where((d) => d.playerScore > d.botScore).length;
  bool finished(int i) => results.containsKey('lesson-${i + 1}');
  int get count => units.indexed.where((u) => finished(u.$1)).length;
  int get nextUnit {
    if (lastUnit != null && !finished(lastUnit!)) return lastUnit!;
    return List.generate(
      units.length,
      (i) => i,
    ).firstWhere((i) => !finished(i), orElse: () => 0);
  }

  Iterable<List<int>> get attempts => results.entries
      .where((e) => e.key.startsWith('quiz-'))
      .map((e) => e.value);
  int get best => attempts.map(score).fold(0, max);

  static List<int>? _answers(Object? value) {
    if (value is! List || value.any((i) => i is! int || i < 0 || i > 3)) {
      return null;
    }
    return List<int>.from(value);
  }

  void add(String id, dynamic value) {
    final answers = _answers(value);
    if (answers == null) return;
    if (id.startsWith('quiz-') && answers.length == quiz.length ||
        units.indexed.any(
          (u) =>
              id == 'lesson-${u.$1 + 1}' &&
              answers.length == 1 &&
              answers.single == checkpoints[u.$1].correct,
        )) {
      results[id] = answers;
    }
  }

  Activity();
  // A malformed entry must not discard the rest of this learner's cache.
  // Only enqueue keys that the database can accept in a batch.
  static final _quizId = RegExp(
    r'^quiz-[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  Activity.decode(String? raw) {
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final records = data['results'];
    if (records is Map<String, dynamic>) records.forEach(add);
    final queue = data['pending'];
    if (queue is List) {
      pending.addAll(
        queue.whereType<String>().where(
          (key) =>
              results.containsKey(key) &&
              (key.startsWith('lesson-') || _quizId.hasMatch(key)),
        ),
      );
    }
    final history = data['practice'];
    if (history is Map<String, dynamic>) {
      for (final entry in history.entries) {
        try {
          practice[entry.key] = PracticeAnswer.fromJson(entry.value);
        } on Object {
          // Discard only the malformed answer, keeping earlier lesson progress.
        }
      }
      final queue = data['pendingPractice'];
      if (queue is List) {
        pendingPractice.addAll(
          queue.whereType<String>().where(
            (key) =>
                practice.containsKey(key) && Uuid.isValidUUID(fromString: key),
          ),
        );
      }
    }
    final d = _answers(data['draft']);
    if (d != null && d.length < quiz.length) draft.addAll(d);
    final games = data['games'], wins = data['wins'];
    if (games is int && games >= 0) _legacyGames = games;
    if (wins is int && wins >= 0 && wins <= _legacyGames) _legacyWins = wins;
    final matches = data['duels'];
    if (matches is Map<String, dynamic>) {
      for (final entry in matches.entries) {
        try {
          if (!Uuid.isValidUUID(fromString: entry.key)) continue;
          duels[entry.key] = DuelRecord.fromJson(entry.value);
        } on Object {
          // Preserve the rest of the cache if one match is corrupt.
        }
      }
      final queue = data['pendingDuels'];
      if (queue is List) {
        pendingDuels.addAll(queue.whereType<String>().where(duels.containsKey));
      }
    }
    final unit = data['last'];
    if (unit is int && unit >= 0 && unit < units.length) lastUnit = unit;
  }
  String encode() => jsonEncode({
    'results': results,
    'draft': draft,
    'practice': practice.map((id, answer) => MapEntry(id, answer.toJson())),
    'pendingPractice': pendingPractice.toList(),
    'pending': pending.toList(),
    'last': lastUnit,
    'games': _legacyGames,
    'wins': _legacyWins,
    'duels': duels.map((id, duel) => MapEntry(id, duel.toJson())),
    'pendingDuels': pendingDuels.toList(),
  });
}

enum HubPalette { ocean, emerald, lavender, midnight }

enum HubMotion { system, full, reduced }

class LearningStore extends ChangeNotifier {
  LearningStore(this.preferences, [this.client]) {
    // Ignore just the affected preference when a saved type has changed.
    T? read<T>(String key) {
      final value = preferences?.get('mathhub.$key');
      return value is T ? value : null;
    }

    english = read<bool>('english') ?? false;
    dark = read<bool>('dark') ?? false;
    highContrast = read<bool>('highContrast') ?? false;
    final savedMotion = read<String>('motion');
    // Only an explicit choice is saved. Keep this in sync with the web splash.
    motion =
        HubMotion.values.asNameMap()[savedMotion] ??
        (defaultTargetPlatform == TargetPlatform.windows
            ? HubMotion.full
            : HubMotion.system);
    final savedPalette = read<String>('palette');
    palette = HubPalette.values.asNameMap()[savedPalette] ?? HubPalette.ocean;
    sounds = read<bool>('sounds') ?? false;
    showEmberlyn = read<bool>('showEmberlyn') ?? true;
    _open(client?.auth.currentUser?.id);
    authChanges = client?.auth.onAuthStateChange.listen(
      (change) {
        final id = change.session?.user.id;
        if (id != owner) {
          _open(id);
          notifyListeners();
        } else if (change.event == AuthChangeEvent.tokenRefreshed) {
          unawaited(sync());
        }
      },
      onError: (Object _) {
        failed = true;
        notifyListeners();
      },
    );
  }
  final SharedPreferences? preferences;
  final SupabaseClient? client;
  StreamSubscription<AuthState>? authChanges;
  late bool english, dark, highContrast;
  late HubMotion motion;
  late HubPalette palette;
  late bool sounds;
  late bool showEmberlyn;
  bool failed = false, syncing = false, localError = false;
  String? owner;
  StudentProfile? _profile;
  StudentProfile? get profile => _profile;
  bool _profilePending = false;
  String get _profileKey => 'mathhub.profile.v1.${owner ?? "guest"}';
  late Activity activity;
  Timer? _retry;
  bool _disposed = false;
  String get cacheKey => 'mathhub.$course.${owner ?? "guest"}';

  void _open(String? id) {
    _retry?.cancel();
    owner = id;
    failed = syncing = false;
    localError = preferences == null;
    try {
      activity = Activity.decode(preferences?.getString(cacheKey));
    } catch (_) {
      activity = Activity();
      localError = true;
    }
    _profile = null;
    _profilePending = false;
    try {
      final json = preferences?.getString(_profileKey);
      if (json != null) {
        final data = jsonDecode(json) as Map<String, dynamic>;
        _profile = StudentProfile.fromJson(data);
        _profilePending = id != null && data['pending'] == true;
      }
    } catch (_) {
      localError = true;
    }
    if (id != null) unawaited(sync());
  }

  void toggleEnglish(bool en) {
    english = en;
    _persist(preferences?.setBool('mathhub.english', en));
    notifyListeners();
  }

  void toggleDark() {
    dark = !dark;
    _persist(preferences?.setBool('mathhub.dark', dark));
    notifyListeners();
  }

  void setHighContrast(bool value) {
    highContrast = value;
    _persist(preferences?.setBool('mathhub.highContrast', value));
    notifyListeners();
  }

  void setMotion(HubMotion value) {
    if (motion == value) return;
    motion = value;
    _persist(preferences?.setString('mathhub.motion', value.name));
    notifyListeners();
  }

  void setPalette(HubPalette value) {
    if (palette == value) return;
    palette = value;
    _persist(preferences?.setString('mathhub.palette', value.name));
    notifyListeners();
  }

  void setSounds(bool value) {
    sounds = value;
    _persist(preferences?.setBool('mathhub.sounds', value));
    notifyListeners();
  }

  void setShowEmberlyn(bool value) {
    if (showEmberlyn == value) return;
    showEmberlyn = value;
    _persist(preferences?.setBool('mathhub.showEmberlyn', value));
    notifyListeners();
  }

  Future<void> _persist(Future<bool>? write) async {
    try {
      if (write != null && await write) return;
    } catch (_) {}
    if (!_disposed) {
      localError = true;
      notifyListeners();
    }
  }

  void _save() {
    _persist(preferences?.setString(cacheKey, activity.encode()));
    notifyListeners();
  }

  void _cacheProfile() {
    final value = _profile;
    if (value == null) return;
    _persist(
      preferences?.setString(
        _profileKey,
        jsonEncode({...value.toJson(), 'pending': _profilePending}),
      ),
    );
  }

  void saveProfile(StudentProfile value) {
    _profile = value;
    _profilePending = owner != null;
    _cacheProfile();
    notifyListeners();
    unawaited(sync(refresh: failed));
  }

  void recordPractice(int question, int choice) {
    final id = const Uuid().v4();
    activity.practice[id] = PracticeAnswer(question, choice);
    if (owner != null) activity.pendingPractice.add(id);
    _save();
    unawaited(sync(refresh: failed));
  }

  void visit(int index) {
    activity.lastUnit = index;
    _save();
  }

  void matchFinished(bool won) {
    activity._legacyGames++;
    if (won) activity._legacyWins++;
    _save();
  }

  void recordDuel(DuelRecord duel) {
    final key = const Uuid().v4();
    activity.duels[key] = duel;
    if (owner != null) activity.pendingDuels.add(key);
    _save();
    unawaited(sync(refresh: failed));
  }

  List<Question>? _questions;
  List<Question>? get questions => _questions;
  bool _loadingBank = false;

  // Public content is shared across profiles. Never wait on it at startup.
  Future<void> loadBank(List<Question> packaged) async {
    if (_loadingBank || _disposed) return;
    _loadingBank = true;
    const key = 'mathhub.catalog.$course';
    try {
      if (_questions == null) {
        try {
          final cached = preferences?.getString(key);
          if (cached != null) {
            _questions = decodeCatalog(jsonDecode(cached), packaged);
          }
        } on Object {
          // Fall back to the bundled questions until a valid refresh arrives.
        }
      }
      final db = client;
      if (db == null) return;
      final rows = await db
          .from('mathhub_questions')
          .select(
            'question_id,module_no,difficulty,content_revision,prompt_ms,'
            'prompt_en,choices,correct,hint_ms,hint_en,steps',
          )
          .eq('course', course)
          .eq('published', true)
          .order('question_id', ascending: true)
          .timeout(const Duration(seconds: 6));
      if (_disposed) return;
      _questions = decodeCatalog(rows, packaged);
      notifyListeners();
      await preferences?.setString(key, jsonEncode(rows));
    } on Object {
      // A failed content refresh must not block progress sync or offline play.
    } finally {
      _loadingBank = false;
    }
  }

  void complete(int index, int answer, {int attempt = 0}) {
    if (activity.finished(index) ||
        answer != lessonCheck(index, attempt).correct) {
      return;
    }
    // f2-c13-v1 stores one fixed completion key per lesson, independent of
    // the choice positions in the follow-up questions.
    _record('lesson-${index + 1}', [checkpoints[index].correct]);
  }

  void _record(String id, List<int> answers) {
    activity.add(id, answers);
    if (owner != null) activity.pending.add(id);
    _save();
    unawaited(sync(refresh: failed));
  }

  List<int>? answerQuiz(int number, int answer) {
    if (number != activity.draft.length || answer < 0 || answer > 3) {
      return null;
    }
    activity.draft.add(answer);
    if (activity.draft.length < quiz.length) {
      _save();
      return null;
    }
    final answers = List<int>.of(activity.draft);
    activity.draft.clear();
    _record('quiz-${const Uuid().v4()}', answers);
    return answers;
  }

  // Rows are immutable. Retrying a batch after a network failure is safe.
  Future<void> sync({bool refresh = true}) async {
    final db = client;
    final id = owner;
    final current = activity;
    bool active() =>
        !_disposed && activity == current && db?.auth.currentUser?.id == id;
    if (db == null || id == null || syncing || !active()) return;
    _retry?.cancel();
    syncing = true;
    failed = false;
    notifyListeners();
    try {
      do {
        while (current.pending.isNotEmpty && active()) {
          final batch = current.pending.take(50).toList();
          await db
              .from('mathhub_results')
              .upsert(
                [
                  for (final key in batch)
                    {
                      'learner_id': id,
                      'course': course,
                      'entry_id': key,
                      'answers': current.results[key],
                    },
                ],
                onConflict: 'learner_id,course,entry_id',
                ignoreDuplicates: true,
              )
              .timeout(const Duration(seconds: 12));
          if (!active()) return;
          current.pending.removeAll(batch);
          _save();
        }
        await _uploadLearner(db, id, current, active);
        if (active()) await _uploadDuels(db, id, current, active);
        if (!active()) return;
        if (!refresh) continue;
        for (int i = 0; active(); i += 500) {
          final rows = await db
              .from('mathhub_results')
              .select('entry_id,answers')
              .eq('learner_id', id)
              .eq('course', course)
              .order('entry_id')
              .range(i, i + 499)
              .timeout(const Duration(seconds: 12));
          if (!active()) return;
          for (final row in rows) {
            current.add(row['entry_id'] as String, row['answers']);
          }
          if (rows.length < 500) break;
        }
        if (active()) await _readLearner(db, id, current, active);
        if (active()) await _readDuels(db, id, current, active);
        refresh = false;
      } while (active() &&
          (current.pending.isNotEmpty ||
              current.pendingPractice.isNotEmpty ||
              current.pendingDuels.isNotEmpty ||
              _profilePending));
    } catch (_) {
      if (active()) {
        failed = true;
        _retry = Timer(const Duration(minutes: 2), sync);
      }
    } finally {
      if (active()) {
        syncing = false;
        _save();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    authChanges?.cancel();
    super.dispose();
  }
}

class StoreScope extends InheritedNotifier<LearningStore> {
  const StoreScope({
    super.key,
    required LearningStore store,
    required super.child,
  }) : super(notifier: store);
  static LearningStore of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
