import 'dart:convert';

import 'package:crypto/crypto.dart';

const emberlynVersion = '0.3.1';

enum EmberlynLanguage { ms, en }

/// The trusted application supplies these values after authenticating the user.
class EmberlynScope<R extends Enum> {
  EmberlynScope({
    required this.project,
    required this.account,
    required this.role,
    required this.conversation,
  }) {
    for (final id in [project, account, conversation]) {
      if (id.trim() != id ||
          id.isEmpty ||
          id.length > 200 ||
          RegExp(r'[\x00-\x1f\x7f]').hasMatch(id)) {
        throw ArgumentError('Invalid scope');
      }
    }
  }
  final String project, account, conversation;
  final R role;
  String get key => sha256
      .convert(
        utf8.encode(
          jsonEncode([
            'emberlyn.history.v1',
            project,
            account,
            role.name,
            conversation,
          ]),
        ),
      )
      .toString();
}

/// Implement with authenticated, private storage for persistence across restarts.
/// The key is opaque but is not encryption. Never log the value.
abstract interface class EmberlynStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Share one instance across sessions using the same store to serialize writes.
final class EmberlynMemory {
  EmberlynMemory({this.store, this.maxTurns = 12}) {
    if (maxTurns < 1 || maxTurns > 100)
      throw RangeError.range(maxTurns, 1, 100);
  }
  final int maxTurns;
  final EmberlynStore? store;
  final _local = <String, String>{};
  final _tails = <String, Future<void>>{};

  Future<T> _queue<T>(String key, Future<T> Function() run) {
    final job = (_tails[key] ?? Future<void>.value()).then((_) => run());
    final tail = job.then<void>((_) {}, onError: (Object _) {});
    _tails[key] = tail;
    tail.then((_) {
      if (identical(_tails[key], tail)) _tails.remove(key);
    });
    return job;
  }

  Future<List<EmberlynMessage>> _load(String key) async {
    final raw = store == null ? _local[key] : await store!.read(key);
    if (raw == null) return [];
    final doc = jsonDecode(raw) as Map<String, dynamic>;
    if (doc['scope'] != key || doc['schema'] != 1) {
      throw const FormatException('History scope or version mismatch');
    }
    final rows = doc['messages'] as List;
    if (rows.length.isOdd) throw const FormatException('Incomplete turn');
    final start = rows.length > maxTurns * 2 ? rows.length - maxTurns * 2 : 0;
    final result = <EmberlynMessage>[];
    for (final row in rows.skip(start)) {
      final message = EmberlynMessage.fromJson(row as Map<String, dynamic>);
      if (message.isUser != result.length.isEven) {
        throw const FormatException('Invalid turn order');
      }
      result.add(message);
    }
    return result;
  }

  Future<void> _save(String key, List<EmberlynMessage> history) async {
    final data = jsonEncode({
      'schema': 1,
      'scope': key,
      'messages': history
          .skip(
            history.length > 2 * maxTurns ? history.length - 2 * maxTurns : 0,
          )
          .map((m) => m.toJson())
          .toList(),
    });
    if (store == null) {
      _local[key] = data;
    } else {
      await store!.write(key, data);
    }
  }
}

/// A host-approved fact with exact matching and a source, in both languages.
class EmberlynFact {
  EmberlynFact({
    required this.id,
    required this.title,
    required this.ms,
    required this.en,
    required Iterable<String> questions,
    required this.url,
    required Iterable<Enum> roles,
  }) : questions = Set.unmodifiable(questions.map(_normalize)),
       roles = Set.unmodifiable(roles) {
    if ([
          id,
          title,
          ms,
          en,
          ...this.questions,
        ].any((v) => v.trim().isEmpty || v.length > 8000) ||
        this.questions.isEmpty ||
        this.roles.isEmpty ||
        url.scheme != 'https' ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty) {
      throw ArgumentError('Invalid project fact');
    }
  }
  final String id, title, ms, en;
  final Uri url;
  final Set<String> questions;
  final Set<Enum> roles;
}

String _normalize(String query) =>
    query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

final class EmberlynKnowledgePlugin {
  EmberlynKnowledgePlugin({
    required this.project,
    required this.version,
    required Iterable<EmberlynFact> facts,
  }) {
    final ids = <String>{};
    if (project.trim().isEmpty || version.trim().isEmpty)
      throw ArgumentError('Missing metadata');
    for (final fact in facts) {
      if (!ids.add(fact.id)) throw ArgumentError('Duplicate fact');
      for (final query in fact.questions) {
        for (final role in fact.roles) {
          if (_facts.containsKey((role, query)))
            throw ArgumentError('Ambiguous query');
          _facts[(role, query)] = fact;
        }
      }
    }
  }
  final String project, version;
  final _facts = <(Enum, String), EmberlynFact>{};
  EmberlynAnswer? _find(String prompt, Enum role, bool ms) {
    final fact = _facts[(role, _normalize(prompt))];

    if (fact == null) return null;
    final text = ms ? fact.ms : fact.en;
    return EmberlynAnswer(
      text: text,
      source: 'localKnowledge',
      metadata: {
        'references': [
          {
            'id': fact.id,
            'title': fact.title,
            'url': fact.url.toString(),
            'page': 0,
            'edition': version,
            'sourceKind': 'project',
            'text': text,
          },
        ],
      },
    );
  }
}

enum EmberlynDepth {
  auto('Automatik', 'Automatic'),
  brief('Ringkas', 'Brief'),
  normal('Sederhana', 'Standard'),
  detailed('Terperinci', 'Detailed');

  const EmberlynDepth(this.ms, this.en);
  final String ms, en;
  String label(bool malay) => malay ? ms : en;
}

abstract final class EmberlynPolicy {
  static bool requestsDisclosure(String text) =>
      RegExp(
        r'bank\s*(?:pengetahuan|knowledge)|knowledge\s*(?:bank|base)|internal\s*(?:database|corpus)|emberlyn_knowledge',
        caseSensitive: false,
      ).hasMatch(text) &&
      RegExp(
        r'akses|access|buka|open|lihat|tunjuk|papar|senarai|list|show|read|baca|dump|export|eksport|download|muat turun|raw|mentah|extract',
        caseSensitive: false,
      ).hasMatch(text);
}

/// Extra JSON fields belong to the plugin. The session owns message identity.
final class EmberlynAnswer {
  EmberlynAnswer({
    required this.text,
    required this.source,
    this.metadata = const {},
  }) {
    if (text.trim().isEmpty || source.trim().isEmpty)
      throw ArgumentError('Empty answer');
  }
  final String text, source;
  final Map<String, dynamic> metadata;
}

final class EmberlynMessage {
  EmberlynMessage.fromJson(Map<String, dynamic> data)
    : id = data['id'] as String,
      isUser = data['isUser'] as bool,
      text = data['text'] as String,
      timestamp = DateTime.parse(data['timestamp'] as String),
      source = data['source'] as String?,
      _json = jsonEncode(data);
  final String id, text;
  final bool isUser;
  final String? source;
  final DateTime timestamp;
  final String _json;
  Map<String, dynamic> toJson() => jsonDecode(_json) as Map<String, dynamic>;
  List<Map<String, dynamic>> get references =>
      (toJson()['references'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
}

final class EmberlynRequest {
  EmberlynRequest._(
    this.scope,
    this.prompt,
    this.language,
    this.depth,
    List<EmberlynMessage> messages,
    this.checkActive,
  ) : history = List.unmodifiable(messages);
  final EmberlynScope scope;
  final String prompt;
  final EmberlynLanguage language;
  final EmberlynDepth depth;
  final List<EmberlynMessage> history;
  final void Function() checkActive;
}

/// Trusted project logic. Returning null declines an unsupported question.
abstract interface class EmberlynPlugin {
  String get project;
  Future<EmberlynAnswer?> respond(EmberlynRequest request);
}

/// Optional localized refusal. This path never receives session history.
abstract interface class EmberlynDisclosurePolicy {
  String refusal(String prompt, bool fallbackMalay);
}

final class EmberlynSession {
  EmberlynSession({
    required this.scope,
    EmberlynMemory? memory,
    this.plugin,
    this.responder,
  }) : _memory = memory ?? EmberlynMemory() {
    _checkProject();
  }
  final EmberlynScope scope;
  final EmberlynMemory _memory;
  final EmberlynKnowledgePlugin? plugin;
  final EmberlynPlugin? responder;
  void _checkProject() {
    if ((plugin != null && plugin!.project != scope.project) ||
        (responder != null && responder!.project != scope.project)) {
      throw ArgumentError('Project mismatch');
    }
  }

  bool _closed = false;
  void _check() {
    if (_closed) throw StateError('Session closed');
  }

  Future<List<EmberlynMessage>> history() =>
      _memory._queue(scope.key, () async {
        _check();
        final messages = await _memory._load(scope.key);
        _check();
        return List.unmodifiable(messages);
      });

  Future<void> clear() => _memory._queue(scope.key, () async {
    _check();
    _memory._local.remove(scope.key);
    await _memory.store?.remove(scope.key);
  });

  /// Immediately invalidate this handle, including outstanding responses.
  void close() {
    _closed = true;
  }

  Future<EmberlynMessage> ask(
    String question, {
    required EmberlynLanguage language,
    EmberlynDepth depth = EmberlynDepth.auto,
  }) => _memory._queue(scope.key, () async {
    _check();
    final prompt = question.trim();
    if (prompt.isEmpty || question.length > 8000)
      throw ArgumentError('Invalid prompt');
    final ms = language == EmberlynLanguage.ms;
    final history = await _memory._load(scope.key);
    _check();

    _checkProject();
    final EmberlynAnswer reply;
    if (EmberlynPolicy.requestsDisclosure(prompt)) {
      final policy = responder;
      reply = EmberlynAnswer(
        text: policy is EmberlynDisclosurePolicy
            ? (policy as EmberlynDisclosurePolicy).refusal(prompt, ms)
            : (ms
                  ? 'Bank pengetahuan dalaman tidak boleh dipaparkan.'
                  : 'The internal knowledge bank cannot be displayed.'),
        source: 'localReference',
      );
    } else {
      reply =
          plugin?._find(prompt, scope.role, ms) ??
          await responder?.respond(
            EmberlynRequest._(scope, prompt, language, depth, history, _check),
          ) ??
          EmberlynAnswer(
            text: ms
                ? 'Saya tiada maklumat tentang perkara itu dalam projek ini.'
                : 'I have no information about that in this project.',
            source: 'unavailable',
          );
    }
    _check();
    final now = DateTime.now().toUtc();
    final id = now.microsecondsSinceEpoch;
    final response = EmberlynMessage.fromJson({
      ...reply.metadata,
      'id': 'a-$id',
      'isUser': false,
      'text': reply.text,
      'timestamp': now.toIso8601String(),
      'source': reply.source,
    });
    await _memory._save(scope.key, [
      ...history,
      EmberlynMessage.fromJson({
        'id': 'u-$id',
        'isUser': true,
        'text': prompt,
        'timestamp': now.toIso8601String(),
      }),
      response,
    ]);
    _check();
    return response;
  });
}
