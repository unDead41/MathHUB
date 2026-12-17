import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:emberlyn_core/emberlyn_sdk.dart';
import 'package:http/http.dart' as http;

import 'identity.dart';
import 'study_ai.dart';
import 'study_topics.dart';

part 'study_bundle.g.dart';
part 'luna.dart';

/// The app supplies the publisher name, never the network response.
const studyPublishers = {
  'online.stat.psu.edu': 'Penn State',
  'openstax.org': 'OpenStax · Rice University',
  'spaceplace.nasa.gov': 'NASA Space Place',
  'science.nasa.gov': 'NASA Science',
  'www.usgs.gov': 'USGS',
  'mathworld.wolfram.com': 'Wolfram MathWorld',
  'periodic-table.rsc.org': 'Royal Society of Chemistry',
  'www.eia.gov': 'U.S. Energy Information Administration',
  'csrc.nist.gov': 'NIST',
  'xlinux.nist.gov': 'NIST',
  'www.malaysia.gov.my': 'MyGovernment Malaysia',
  'prpm.dbp.gov.my': 'Dewan Bahasa dan Pustaka',
  'whc.unesco.org': 'UNESCO',
  'www.kln.gov.my': 'Wisma Putra',
  'www.nasa.gov': 'NASA',
  'www.noaa.gov': 'NOAA',
  'oceanservice.noaa.gov': 'NOAA Ocean Service',
  'scijinks.gov': 'NOAA SciJinks',
  'www.britannica.com': 'Encyclopaedia Britannica',
  'kids.britannica.com': 'Britannica Kids',
  'www.britishcouncil.org': 'British Council',
  'learnenglish.britishcouncil.org': 'British Council',
  'www.moe.gov.my': 'Kementerian Pendidikan Malaysia',
  'www.khanacademy.org': 'Khan Academy',
  'www.physicsclassroom.com': 'The Physics Classroom',
};

bool isStudySource(Uri uri) =>
    uri.scheme == 'https' &&
    uri.userInfo.isEmpty &&
    uri.port == 443 &&
    studyPublishers.containsKey(uri.host) &&
    uri.path.length > 1;

/// The app uses the bundled edition. The standalone constructor also supports
/// downloading and checking the pinned edition for catalogue verification.
class StudyReferences {
  StudyReferences.device({
    this.online = true,
    this.fullChat = false,
    this.client = http.Client.new,
  }) : _uri = Uri(),
       timeout = const Duration(seconds: 25),
       _catalog = jsonDecode(_localEdition) as Map<String, dynamic>,
       _luna = _Luna();

  StudyReferences({
    this.online = true,
    this.timeout = const Duration(seconds: 4),
    this.client = http.Client.new,
    Uri? base,
  }) : fullChat = false,
       _uri = (base ?? Uri.base).resolve(asset),
       _luna = null;

  final _Luna? _luna;
  final bool fullChat;
  static bool privateMessage(String text) => _Luna.privateMessage(text);

  static const asset = 'assets/emberlyn-study-v1.json';
  // Pin the reviewed content, including each source URL. Re-review before
  // changing this digest and version the filename when updating the collection.
  static const _digest =
      '9e23bcd24e7d9fda3a49ac79c82f01673fdbc7581c1182fda78fd7f109d14ec8';
  bool online;
  final Duration timeout;
  final http.Client Function() client;
  final Uri _uri;
  Map<String, dynamic>? _catalog;
  Future<Map<String, dynamic>?>? _pending;

  Future<Map<String, dynamic>?> _fetch() async {
    if (_uri.scheme != 'https' && _uri.scheme != 'http') return null;
    final transport = client();
    try {
      final response = await transport.get(_uri).timeout(timeout);
      if (response.statusCode != 200 || response.bodyBytes.length > 65536) {
        return null;
      }
      final bytes = response.bodyBytes;
      if (sha256.convert(bytes).toString() != _digest) return null;
      final data = jsonDecode(utf8.decode(bytes));
      return data is Map<String, dynamic> ? data : null;
    } on Exception {
      return null;
    } finally {
      transport.close();
    }
  }

  Future<Map<String, dynamic>?> _load() async {
    final pending = _pending ??= _fetch();
    try {
      return _catalog = await pending;
    } finally {
      if (identical(pending, _pending)) _pending = null;
    }
  }

  Future<EmberlynAnswer> reply(
    EmberlynRequest request,
    EmberlynAnswer local,
  ) async {
    if (fullChat && online) {
      final result = await _luna!.reply(request, this, local);
      if (result.metadata['fallback'] != true) return result;
      final backup = await _onDevice(request, local);
      if (backup.source == 'mathhub.unmatched') return result;
      return EmberlynAnswer(
        text: backup.text,
        source: backup.source,
        metadata: {...backup.metadata, 'fallbackNotice': result.text},
      );
    }
    return _onDevice(request, local);
  }

  Future<EmberlynAnswer> _onDevice(
    EmberlynRequest request,
    EmberlynAnswer local,
  ) async {
    if (local.metadata['help'] == true || local.metadata['tip'] != null) {
      return local;
    }
    final prompt = request.prompt.trim().toLowerCase();
    final previous = request.history.lastOrNull?.toJson();
    final follow = prompt.replaceAll(RegExp(r'[.?!]+$'), '').trim();
    final shorter = const {
      'ringkaskan',
      'pendekkan',
      'lebih ringkas',
      'simplify',
      'summarise',
      'summarize',
      'shorter',
      'short answer',
    }.contains(follow);
    final translate = switch (follow) {
      'in english' ||
      'dalam bi' ||
      'bahasa inggeris' ||
      'english please' => true,
      'dalam bm' || 'in malay' || 'dalam bahasa melayu' => false,
      _ => null,
    };
    final continued =
        shorter ||
        translate != null ||
        const {
          'terangkan lagi',
          'penerangan penuh',
          'jelaskan lagi',
          'explain more',
          'full explanation',
          'tell me more',
          'explain that',
          'more detail',
        }.contains(follow);
    final contextTopic = continued
        ? StudyTopic.topics
              .where((t) => t.ms == previous?['studyTopic'])
              .firstOrNull
        : null;
    final en = translate ?? request.language == EmberlynLanguage.en;
    String t(String ms, String english) => en ? english : ms;
    if (local.metadata['item'] != null ||
        local.metadata['die'] == true ||
        RegExp(
          r'\b(?:soalan|question|latihan|practice|q)\s*#?\s*\d+|\b(?:syiling|coins?|dadu|dice|die|quiz|kuiz)\b',
        ).hasMatch(prompt)) {
      return local;
    }
    // No current-affairs or personal information is in this fixed edition.
    if (RegExp(
      r'\b(?:perdana menteri|prime minister|cuaca hari ini|weather today|berita terkini|latest news|kata laluan|password)\b',
    ).hasMatch(prompt)) {
      return EmberlynAnswer(
        text: t(
          'Saya tidak dapat menyemak maklumat itu. Cuba tanya tentang topik pembelajaran seperti graviti.',
          'I can’t verify that information. Try asking about a study topic such as gravity.',
        ),
        source: 'mathhub.unavailable',
        metadata: const {'noSuggestions': true},
      );
    }
    final direct = StudyTopic.match(prompt);
    // Keep explicit lesson names. A single broad word such as "Earth" in
    // "Why does Earth pull things down?" can instead be evidence for gravity.
    final infer =
        contextTopic == null &&
        (direct == null ||
            const {
              'Bumi',
              'Matahari',
              'Cahaya',
              'Oksigen',
              'Atom',
              'Sudut',
              'Malaysia',
              'Matematik',
              'Bahasa Melayu',
              'Sel (biologi)',
            }.contains(direct.ms));
    // Blue marbles occur in the ratio lesson. Sky colours and capitals of
    // other countries are outside those examples, even at a high score.
    final prediction = infer ? StudyAI.predict(prompt) : null;
    final learned = switch (prediction?.ms) {
      'Nisbah' when RegExp(r'\b(langit|sky)\b').hasMatch(prompt) => null,
      'Kuala Lumpur' when !RegExp(r'\bmalaysia(n)?\b').hasMatch(prompt) => null,
      _ => prediction,
    };
    final topic = contextTopic ?? learned ?? direct;
    if (topic == null) {
      if (fullChat || _luna == null || local.source != 'mathhub.unmatched') {
        return local;
      }
      return _luna.reply(request, this, local);
    }
    if (topic.chapter &&
        RegExp(r'\d|p\(|formula|rumus|contoh|example').hasMatch(prompt)) {
      return local;
    }

    final saved = _catalog;
    final lookup = saved == null && online ? _load() : null;
    final inferredChapter = topic.chapter && direct == null;
    final note = inferredChapter
        ? t(
            'Kebarangkalian mengukur kemungkinan sesuatu peristiwa berlaku. Nilainya antara 0 dan 1. Peristiwa mustahil mempunyai kebarangkalian 0 dan peristiwa pasti mempunyai kebarangkalian 1.',
            'Probability describes how likely an event is. It ranges from 0 for an impossible event to 1 for a certain event.',
          )
        : topic.chapter
        ? local.text
        : topic.explanation(en);
    final catalog = saved ?? await lookup;
    request.checkActive();
    final meta = <String, dynamic>{
      if (topic.chapter) ...local.metadata else 'studyTopic': topic.ms,
      if (learned != null ||
          (contextTopic != null && previous?['aiTopic'] != null))
        'aiTopic': en ? topic.en.split(' (').first : topic.ms.split(' (').first,
      if (!topic.chapter) 'shortAnswer': shorter,
      'studyEnglish': en,
    };
    String present(String text) => shorter
        ? text.split(RegExp(r'\.\s+')).first.replaceFirst(RegExp(r'\.?$'), '.')
        : text;
    if (catalog?[topic.ms] case {
      'url': String url,
      'ms': String ms,
      'en': String english,
    }) {
      final link = Uri.tryParse(url);
      final summary = t(ms, english);
      if (link != null && isStudySource(link) && summary.trim().isNotEmpty) {
        return EmberlynAnswer(
          text: present(note ?? summary),
          source: 'mathhub.hybrid',
          metadata: {
            ...meta,
            'references': [
              {
                'title': studyPublishers[link.host],
                'url': url,
                'cached': saved != null,
                if (note != null && !shorter) 'excerpt': summary,
              },
            ],
          },
        );
      }
    }
    return EmberlynAnswer(
      text: note != null
          ? present(note)
          : t(
              'Saya tiada rujukan yang dapat disahkan untuk “${topic.ms}” sekarang. Cuba lagi dalam mod hibrid apabila ada internet.',
              'I have no verified reference for “${topic.en}” right now. Try again in hybrid mode when connected.',
            ),
      source: 'mathhub.local',
      metadata: {
        ...meta,
        if (lookup != null && note != null) 'lookupFailed': true,
      },
    );
  }
}
