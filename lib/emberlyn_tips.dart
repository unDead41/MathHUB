import 'package:emberlyn_core/emberlyn_sdk.dart';

import 'content.dart' show Copy, units;

enum _Role { guest, student }

/// The avatar can only request a numbered hint from a known page.
/// No free text, assessment data or account metadata is passed to the plugin.
abstract final class Chapter13Tips {
  /// Same reviewed tips used by the avatar and the chat tutor (zero-based unit).
  static List<Copy> lessonTips(int unit) => _tips['/lesson/${unit + 1}']!;

  static const _project = 'mathhub';
  static String _topic(String location) => switch (location) {
    '/lab' => '/lesson/1',
    '/bank' || '/quiz' => '/lesson/4',
    '/account' => '/settings',
    _ => _tips.containsKey(location) ? location : '/',
  };

  static String _id(String topic, int index) =>
      'f2-c13${topic == '/' ? '/home' : topic}/tip-${index + 1}';

  static String _title(String topic) {
    if (!topic.startsWith('/lesson/')) return 'MathHUB · Bab 13';
    final number = int.parse(topic.split('/').last);
    return '13.$number · ${units[number - 1].title.$1}';
  }

  static final _knowledge = EmberlynKnowledgePlugin(
    project: _project,
    version: 'f2-c13-v1',
    facts: [
      for (final topic in _tips.keys)
        for (final (index, copy) in _tips[topic]!.indexed)
          EmberlynFact(
            id: _id(topic, index),
            title: _title(topic),
            ms: copy.$1,
            en: copy.$2,
            questions: [_id(topic, index)],
            url: Uri.https(
              'undead41.github.io',
              '/MathHUB/',
            ).replace(fragment: topic),
            roles: _Role.values,
          ),
    ],
  );

  /// Each display is a one-off, in-memory lookup. The SDK session and its
  /// history never survive a lookup, including a language or learner switch.
  static Future<EmberlynMessage> lookup({
    required String location,
    required int sequence,
    required bool english,
    required String? owner,
  }) async {
    final topic = _topic(location);
    final index = sequence % _tips[topic]!.length;
    final session = EmberlynSession(
      scope: EmberlynScope(
        project: _project,
        account: owner ?? 'guest',
        role: owner == null ? _Role.guest : _Role.student,
        conversation: 'f2-c13-tips',
      ),
      plugin: _knowledge,
    );
    try {
      return await session.ask(
        _id(topic, index),
        language: english ? EmberlynLanguage.en : EmberlynLanguage.ms,
        depth: EmberlynDepth.brief,
      );
    } finally {
      session.close();
    }
  }
}

const _tips = <String, List<Copy>>{
  '/lesson/1': [
    (
      'Cuba tambah bilangan percubaan. Apa yang berlaku pada graf?',
      'Try more trials. What happens to the graph?',
    ),
    (
      'Bandingkan kekerapan relatif selepas 10 dan 100 percubaan.',
      'Compare the relative frequencies after 10 and 100 trials.',
    ),
    (
      'Untuk kekerapan relatif, kira berapa kali peristiwa itu berlaku dan bandingkan dengan jumlah percubaan.',
      'For relative frequency, compare the number of times the event occurs with the total number of trials.',
    ),
  ],
  '/lesson/2': [
    (
      'Senaraikan semua kesudahan sebelum mengira kebarangkalian.',
      'List all possible outcomes before calculating probability.',
    ),
    (
      'Adakah setiap kesudahan sama mungkin berlaku?',
      'Is each outcome equally likely?',
    ),
    (
      'Jika dua syiling dilambung, gunakan gambar rajah pokok supaya setiap pasangan dikira sekali.',
      'When tossing two coins, use a tree diagram to count each pair of outcomes once.',
    ),
  ],
  '/lesson/3': [
    (
      'Kadang-kadang lebih mudah kira kebarangkalian peristiwa pelengkap dahulu.',
      'Sometimes it’s easier to find the probability of the complement first.',
    ),
    (
      'Kebarangkalian peristiwa dan pelengkapnya berjumlah 1.',
      'An event and its complement have probabilities that add up to 1.',
    ),
    (
      'Untuk “sekurang-kurangnya satu”, fikirkan dahulu keadaan apabila tiada satu pun berlaku.',
      'For “at least one”, first consider what it would mean for none to occur.',
    ),
  ],
  '/lesson/4': [
    (
      'Cari perkataan seperti “bukan” atau “sekurang-kurangnya” dalam soalan.',
      'Look for words like “not” or “at least” in the question.',
    ),
    (
      'Semak semula. Adakah jawapan kamu antara 0 dan 1, termasuk kedua-duanya?',
      'Check your answer. Is it between 0 and 1, inclusive?',
    ),
    (
      'Tentukan sama ada soalan meminta kebarangkalian atau bilangan objek sebelum memilih cara pengiraan.',
      'Check whether the question asks for a probability or a number of objects before choosing a calculation.',
    ),
  ],
  '/duel': [
    (
      'Saya guna simulasi. Kamu boleh semak dengan mengira kesudahan yang memihak.',
      'I use a simulation. You can check by counting favourable outcomes.',
    ),
    (
      'Jangan tergesa-gesa. Baca soalan sampai habis sebelum memilih.',
      'Take your time. Read the whole question before choosing.',
    ),
  ],
  '/royale': [
    (
      'Sebelum memilih, bandingkan bilangan kesudahan yang memihak bagi setiap pilihan.',
      'Before choosing, compare the number of favourable outcomes for each option.',
    ),
    (
      'Satu pusingan belum cukup untuk menilai peluang. Perhatikan corak selepas beberapa pusingan.',
      'One round tells you very little about chance. Look for patterns over several rounds.',
    ),
  ],
  '/progress': [
    (
      'Pilih satu kemahiran untuk dilatih hari ini. Cuba lagi esok dan bandingkan.',
      'Pick one skill to practise today. Try again tomorrow and compare.',
    ),
    (
      'Semak jalan kerja bagi soalan yang susah dahulu.',
      'Start by reviewing the steps for questions you found difficult.',
    ),
  ],
  '/settings': [
    (
      'Tekan lama dan seret saya ke tempat yang kamu suka.',
      'Press and hold to drag me wherever you like.',
    ),
    (
      'Hidupkan kesan bunyi dalam Tetapan untuk dengar saya bersiul.',
      'Turn on sound effects in Settings to hear me whistle.',
    ),
  ],
  '/': [
    (
      'Cuba lambung syiling dalam Simulasi. Adakah gambar muncul tepat separuh masa?',
      'Try tossing a coin in Simulation. Do you get heads exactly half the time?',
    ),
    (
      'Nak cuba lagi? Selepas Semakan, pilih soalan lain dalam modul yang sama.',
      'Want another try? After the check, try a different question in the same module.',
    ),
    (
      'Tekan lama dan seret saya ke tempat yang kamu suka.',
      'Press and hold to drag me wherever you like.',
    ),
  ],
};
