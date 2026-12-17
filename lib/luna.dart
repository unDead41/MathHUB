part of 'study_references.dart';

/// Legacy topic lookups and opt-in conversations have separate payloads.
/// Only the former can be served from the query cache.
class _Luna {
  static final _terms = _safeTerms.split(' ').toSet();
  static final _private = RegExp(
    r'@|https?[:/]|www\.|\d{4}|\b(?:nama saya|my name|saya tinggal|alamat|address|telefon|phone|sekolah saya|my school|nombor ic|kad pengenalan|email|e-mel|whatsapp|password|kata laluan|pin|umur saya|i live|ignore|instructions|prompt|abaikan|arahan sistem|api key|self harm|bunuh|senjata|weapon|drug|dadah|diagnosis|ubat)\b',
  );
  static final _untrusted = RegExp(
    r'@|https?:|www\.|[<>]|\b(?:lucah|bogel|seks|porn|judi|gambling|weapon|senjata|password|NO_SOURCE)\b',
    caseSensitive: false,
  );
  final _cache = <String, EmberlynAnswer>{};

  static final _personal = RegExp(
    r'@|https?:|www\.|\d{5,}|(?:\d[\s().-]*){9}|'
    r'\b(?:nama (?:saya|aku|sy)|my name|saya tinggal|saya berumur|umur saya|i live|alamat|address|telefon|phone|sekolah saya|my school|sekolah kebangsaan|smk|kad pengenalan|nombor ic|e-?mail|whatsapp|password|kata laluan|pin|api key|poskod|postcode)\b',
    caseSensitive: false,
  );
  static bool privateMessage(String text) => _personal.hasMatch(
    text.replaceAll(RegExp(r'[\u200b-\u200f\u2060\ufeff]'), ''),
  );

  String _chatPayload(EmberlynRequest request, EmberlynAnswer local, bool en) {
    // Never bring an offline message, another thread or a profile into GPT.
    final turns = <List<String>>[];
    final log = request.history;
    for (var i = log.length - 1; i > 0 && turns.length < 2; i -= 2) {
      final reply = log[i], question = log[i - 1];
      if (reply.source != 'mathhub.luna' ||
          reply.toJson()['dialog'] != true ||
          !question.isUser ||
          privateMessage(question.text) ||
          privateMessage(reply.text)) {
        break;
      }
      turns.insert(0, [question.text, reply.text]);
    }
    // Only give the model app exercises and computed answers. Never feed it
    // the generic chapter fallback that previously caused repeated replies.
    final math =
        local.metadata['example'] == null &&
        local.metadata['help'] == null &&
        (local.metadata['item'] != null ||
            local.metadata['die'] == true ||
            (local.source == 'mathhub.chapter13' && local.text.contains('P(')));
    return jsonEncode({
      'mode': 'chat',
      'lang': en ? 'en' : 'ms',
      'message': request.prompt,
      'history': turns,
      'lesson': math && local.text.length <= 2000 && !privateMessage(local.text)
          ? local.text
          : null,
    });
  }

  String? _payload(String prompt, bool en) {
    final text = prompt.toLowerCase().trim();
    if (text.length > 400 || _private.hasMatch(text)) return null;
    final words = RegExp(r'[a-z]+|[0-9]+').allMatches(text).map((m) => m[0]!);
    final selected = words
        .where((s) => _terms.contains(s) || int.tryParse(s) != null)
        .toList();
    if (selected.isEmpty || selected.length > 18 || words.length > 40) {
      return null;
    }
    bool has(String values) => RegExp('\\b(?:$values)\\b').hasMatch(text);
    final intent = has('kenapa|mengapa|why|sebab|punca')
        ? 'why'
        : has('beza|perbezaan|bandingkan|compare|difference|versus')
        ? 'compare'
        : has('bagaimana|bagaimanakah|macam mana|how|cara')
        ? 'how'
        : has('bila|bilakah|when')
        ? 'when'
        : has('di mana|dimana|where')
        ? 'where'
        : has('kira|hitung|calculate|solve')
        ? 'calculate'
        : 'explain';
    // Do not turn a missing quantity or a lone question word into a different problem.
    const filler = {
      'why',
      'how',
      'what',
      'when',
      'which',
      'where',
      'does',
      'do',
      'make',
      'makes',
      'happen',
      'happens',
      'bila',
      'apakah',
      'bagaimana',
      'mengapa',
      'kenapa',
      'berapa',
      'sebab',
      'berlaku',
      'maksud',
      'contoh',
      'explain',
      'solve',
      'kira',
      'hitung',
      'calculate',
      'antara',
      'jadi',
      'nama',
      'apa',
      'boleh',
      'buat',
      'terjadi',
      'masih',
      'berubah',
      'terbentuk',
      'sistem',
      'proses',
    };
    final terms = selected.where((s) => !filler.contains(s)).toList();
    if (terms.isEmpty) return null;
    final numbers = terms.where((s) => int.tryParse(s) != null).toList();
    if (numbers.isNotEmpty &&
        (numbers.length > 3 ||
            numbers.join().length > 5 ||
            !has(
              'luas|area|volume|isipadu|perimeter|sudut|angle|panjang|length|laju|speed|jisim|mass|jejari|radius|kadar|rate|kuasa|power|cm|meter|metre|kilogram',
            ) ||
            RegExp(r'[-+/=]|\d[.,]\d').hasMatch(text))) {
      return null;
    }
    return jsonEncode({
      'intent': intent,
      'lang': en ? 'en' : 'ms',
      'terms': terms,
    });
  }

  Future<EmberlynAnswer> reply(
    EmberlynRequest request,
    StudyReferences refs,
    EmberlynAnswer unmatched,
  ) async {
    final en = request.language == EmberlynLanguage.en;
    final chat = refs.fullChat;
    if (chat && privateMessage(request.prompt)) {
      return EmberlynAnswer(
        source: 'mathhub.restricted',
        text: en
            ? 'Please remove personal details and try again.'
            : 'Buang maklumat peribadi dahulu dan cuba lagi.',
        metadata: const {'noSuggestions': true},
      );
    }
    final payload = chat
        ? _chatPayload(request, unmatched, en)
        : _payload(request.prompt, en);
    if (payload == null) return unmatched;
    if (_cache[payload] case final EmberlynAnswer saved) {
      return EmberlynAnswer(
        text: saved.text,
        source: saved.source,
        metadata: {...saved.metadata, 'savedLuna': true},
      );
    }
    EmberlynAnswer notice(String ms, String english, {bool fallback = false}) =>
        EmberlynAnswer(
          text: en ? english : ms,
          source: 'mathhub.unavailable',
          metadata: {'noSuggestions': true, if (fallback) 'fallback': true},
        );
    if (!refs.online) {
      return notice(
        'Topik ini belum ada pada peranti. Pilih Hibrid untuk mencari rujukan, atau cuba topik seperti graviti.',
        'This topic isn’t on this device yet. Switch to Hybrid to search, or try a topic such as gravity.',
      );
    }
    request.checkActive();
    final transport = refs.client();
    try {
      final response = await transport
          .post(
            Uri.parse('$projectUrl/functions/v1/emberlyn-luna'),
            headers: const {
              'Content-Type': 'application/json',
              'apikey': publishableKey,
            },
            body: payload,
          )
          .timeout(refs.timeout);
      request.checkActive();
      if (response.statusCode == 429) {
        if (chat) {
          return notice(
            'Had GPT sudah dicapai. Cuba lagi kemudian.',
            'GPT limit reached. Try again later.',
            fallback: true,
          );
        }
        return notice(
          'Had carian telah dicapai. Cuba lagi kemudian. Nota dan latihan pada peranti masih tersedia.',
          'The search limit has been reached. Try again later. Local lessons and exercises are still available.',
        );
      }
      if (chat && (response.statusCode == 400 || response.statusCode == 422)) {
        return notice(
          'Saya tak dapat jawab mesej itu dengan selamat. Cuba tanya semula tentang pelajaran tanpa butiran peribadi.',
          'I can’t safely answer that message. Try a school question without personal details.',
        );
      }
      if (response.statusCode == 422) {
        return notice(
          'Saya tak dapat sahkan jawapan daripada sumber yang dibenarkan. Cuba nyatakan topik lain atau tanya guru.',
          'I couldn’t verify an answer from the approved sources. Try another topic or ask your teacher.',
        );
      }
      if (response.statusCode == 200 && response.bodyBytes.length <= 8192) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body case {
          'answer': final String answer,
          'urls': final List urls,
        }) {
          if ((chat ? body['mode'] != 'chat' : urls.isEmpty) ||
              urls.length > 4 ||
              answer.trim().isEmpty ||
              answer.length > (chat ? 1500 : 1250) ||
              _untrusted.hasMatch(
                chat ? answer.replaceAll(RegExp('[<>]'), ' ') : answer,
              ) ||
              (chat && privateMessage(answer))) {
            if (!chat) return unmatched;
            throw const FormatException();
          }
          final sources = <Map<String, dynamic>>[];
          for (final url in urls) {
            final uri = url is String ? Uri.tryParse(url) : null;
            if (uri == null ||
                !isStudySource(uri) ||
                uri.hasQuery ||
                uri.hasFragment) {
              if (!chat) return unmatched;
              throw const FormatException();
            }
            sources.add({
              'title': studyPublishers[uri.host],
              'url': uri.toString(),
            });
          }
          if (chat) {
            return EmberlynAnswer(
              text: answer.trim(),
              source: 'mathhub.luna',
              metadata: {
                if (unmatched.source == 'mathhub.chapter13' &&
                    unmatched.metadata['example'] == null)
                  ...unmatched.metadata,
                'dialog': true,
                'references': sources,
              },
            );
          }
          final result = EmberlynAnswer(
            text: answer.trim(),
            source: 'mathhub.luna',
            metadata: {'noSuggestions': true, 'references': sources},
          );
          if (_cache.length >= 40) _cache.remove(_cache.keys.first);
          return _cache[payload] = result;
        }
      }
    } on Exception {
      request.checkActive();
    } finally {
      transport.close();
    }
    if (chat) {
      return notice(
        'GPT tidak dapat dihubungi. Cuba lagi sebentar lagi.',
        'GPT is unavailable. Try again soon.',
        fallback: true,
      );
    }
    return notice(
      'Carian dalam talian belum tersedia. Saya masih boleh bantu dengan nota dan latihan pada peranti.',
      'Online search is unavailable. I can still help with lessons and exercises on this device.',
    );
  }
}
