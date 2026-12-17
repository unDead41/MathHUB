import 'package:emberlyn_core/emberlyn_sdk.dart';

import 'content.dart';
import 'emberlyn_tips.dart';
import 'study_references.dart';
import 'study_topics.dart';

enum _Role { learner }

const _lessonStrategies = <Copy>[
  (
    'Buat satu tanda setiap kali peristiwa yang ditanya berlaku. Selepas percubaan terakhir, bahagikan jumlah tanda dengan jumlah semua cubaan.',
    'Make a tally mark each time the event happens. After the last trial, divide the tally by the total number of trials.',
  ),
  (
    'Gariskan syarat dalam soalan, misalnya “nombor genap”. Senaraikan semua kesudahan dan bulatkan yang memenuhi syarat. Kalau setiap kesudahan sama mungkin, letak bilangan yang dibulatkan di atas dan jumlah kesudahan di bawah.',
    'Underline the condition, such as “even number”. List all outcomes and circle the ones that match. If each outcome is equally likely, put the number circled on top and the total number below.',
  ),
  (
    'Untuk cari pelengkap, tanya diri “Apa yang tinggal?” Senaraikan semua kesudahan dan potong yang termasuk dalam peristiwa asal. Yang tinggal itulah pelengkapnya.',
    'To find the complement, ask “What is left?” List every outcome and cross out those in the original event. The remaining outcomes form its complement.',
  ),
  (
    'Baca ayat terakhir dahulu. Jika soalan tanya “berapa banyak”, cari bilangan objek. Jika soalan tanya “berapa peluang”, cari nisbah. Kemudian tandakan nombor yang diperlukan sahaja.',
    'Read the last sentence first. “How many” asks for a count. “How likely” asks for a probability. Then mark just the numbers you need.',
  ),
];

const _studyTips = <Copy>[
  (
    'Pilih satu soalan yang pernah awak salah. Tutup jawapannya dan cuba semula. Bila semak, tandakan langkah pertama yang berbeza dan cari sebabnya.',
    'Choose a question you got wrong. Cover the answer and try again. When you check, mark the first step that differs and work out why.',
  ),
  (
    'Tutup nota dan cuba terangkan satu konsep dengan ayat sendiri. Bila tersekat, buka nota pada bahagian itu sahaja dan cuba terangkan semula.',
    'Close your notes and explain one idea in your own words. If you get stuck, check just that part and try explaining it again.',
  ),
  (
    'Esok, cuba satu soalan yang serupa tanpa tengok contoh. Lepas itu, ubah satu nombor dan ramalkan apa yang akan berubah pada jawapan.',
    'Tomorrow, try a similar question without looking at the example. Then change one number and predict how the answer will change.',
  ),
];

/// Local worked solutions stay authoritative even when references are enabled.
class ChapterTutor implements EmberlynPlugin {
  ChapterTutor(this.questions, {this.initialUnit = 1, this.references});

  final StudyReferences? references;
  final List<Question> Function() questions;
  final int initialUnit;

  // Before the local lesson resolver and any possible online fallback.
  static final _adultRequest = RegExp(
    r'\b(?:porn(?:o|ografi|graphy|ographic)?|lucah|cabul|seks|sex|erotik|erotica|nsfw|xxx|nudes?|bogel|hentai|sexting|judi|perjudian|gambling|kasino|casino)\b'
    r'|\b(?:adult|explicit|dewasa|sexual)\s+(?:content|videos?|movies?|sites?|images?|stories|chat|material)\b'
    r'|\b(?:kandungan|cerita|filem|video|gambar|laman|bahan|konten)\s+(?:dewasa|seksual|18\s*\+(?!\s*\d))'
    r'|\b18\s*\+\s*(?:content|videos?|movies?|sites?|images?|stories|chat)\b'
    r'|\b(?:p *[o0] *r *n|l *u *c *a *h|s *[e3] *x)\b',
  );
  static bool isRestricted(String prompt) {
    final clean = prompt
        .toLowerCase()
        .replaceAll(RegExp(r'[\u200b-\u200f\u2060\ufeff]'), '')
        .replaceAll(RegExp(r'[^\p{L}\p{N}+]+', unicode: true), ' ');
    return _adultRequest.hasMatch(clean);
  }

  static String? studentNotice(String prompt, {required bool english}) {
    if (!isRestricted(prompt)) return null;
    return english
        ? 'I can help with learning topics only. Try asking about probability or algebra.'
        : 'Saya boleh bantu dengan topik pembelajaran sahaja. Cuba tanya tentang kebarangkalian atau algebra.';
  }

  @override
  String get project => 'mathhub';

  EmberlynSession start(String learner, String conversation) => EmberlynSession(
    scope: EmberlynScope(
      project: project,
      account: learner,
      role: _Role.learner,
      conversation: conversation,
    ),
    responder: this,
  );

  @override
  Future<EmberlynAnswer> respond(EmberlynRequest request) async {
    final notice = studentNotice(
      request.prompt,
      english: request.language == EmberlynLanguage.en,
    );
    if (notice != null) {
      return EmberlynAnswer(text: notice, source: 'mathhub.restricted');
    }
    final local = _local(request);
    if (references == null) return local;
    return references!.reply(request, local);
  }

  // Only match a whole conversational opener. Extra topic words and numbers
  // must reach the solver even when the question starts with "hi, tolong".
  static final _helpWords =
      ('hai hi hey helo hello salam assalamualaikum '
              'tolong tolonglah bantu bantuan tanya bertanya ajar '
              'help ask assistance assist teach')
          .split(' ')
          .toSet();
  static final _politeWords =
      ('emberlyn awak kau saya sy sya aku kami boleh bolehkah tak x ke '
              'nak nk mahu minta mintak perlukan sedikit sikit sekejap kejap satu soalan ni ya '
              'can could would you u me i we us need some a question something please pls plz')
          .split(' ')
          .toSet();

  static bool _askingForHelp(String prompt) {
    final words = prompt
        .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
        .where((w) => w.isNotEmpty);
    return words.any(_helpWords.contains) &&
        words.every((w) => _helpWords.contains(w) || _politeWords.contains(w));
  }

  EmberlynAnswer _local(EmberlynRequest request) {
    final en = request.language == EmberlynLanguage.en;
    String t(String ms, String english) => en ? english : ms;
    final prompt = request.prompt
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    bool has(String pattern) => RegExp('\\b(?:$pattern)\\b').hasMatch(prompt);
    final last = request.history.isEmpty ? null : request.history.last.toJson();
    final previous = last?['unit'] as int? ?? initialUnit;
    final explicit = switch (prompt) {
      _
          when has(
            r'13\.1|eksperimen|experimental|kekerapan|frequency|cubaan|trials?|tosses|lambungan',
          ) =>
        0,
      _
          when has(r'13\.3|pelengkap|complements?|complementary') ||
              RegExp(r"a[′']").hasMatch(prompt) =>
        2,
      _ when has(r'13\.4|penyelesaian masalah|problem solving|aplikasi') => 3,
      _
          when has(
            r'13\.2|teori|theoretical|ruang sampel|sample space|dadu|die|dice|syiling|coins?|kesudahan|outcomes?|peristiwa|events?',
          ) =>
        1,
      _ => null,
    };
    var unit = explicit ?? previous;
    EmberlynAnswer answer(
      String text, {
      int? item,
      int? step,
      bool pending = false,
      bool die = false,
      bool help = false,
      int? tip,
      String? tipTopic,
      int? example,
    }) => EmberlynAnswer(
      text: text,
      source: 'mathhub.chapter13',
      metadata: {
        'unit': unit,
        'item': ?item,
        'step': ?step,
        if (pending) 'pending': true,
        if (die) 'die': true,
        if (help) 'help': true,
        'tip': ?tip,
        'tipTopic': ?tipTopic,
        'example': ?example,
      },
    );

    final catalog = questions();
    final number = RegExp(
      r'\b(?:soalan|question|latihan|practice|q)\s*#?\s*(\d+)\b',
    ).firstMatch(prompt);
    final step = RegExp(r'\b(?:langkah|step)\s*(\d+)\b').firstMatch(prompt);
    final more = RegExp(
      r'^(?:lagi|satu lagi|lagi satu|yang lain|more|another|another one|one more)(?: please| pls)?[!?.]*$',
    ).hasMatch(prompt);
    final wantsHint =
        has(
          'hints?|petunjuk|clues?|tips?|petua|panduan|strategi|trik|tricks?|advice',
        ) ||
        (more && last?['tip'] != null);
    final wantsSteps = has(
      'jalan kerja|langkah|steps?|working|solution|penyelesaian|jawapan|answer',
    );
    final practice = has(
      'uji saya|cuba soalan|soalan lain|soalan baru|soalan baharu|latihan|test me|quiz me|practice|another question',
    );
    final choice = RegExp(
      r'^(?:(?:jawapan(?: saya)?|my answer|i choose|saya pilih)\s*)?([abcd])[.!\)]?$',
    ).firstMatch(prompt);
    final current = last?['item'] as int?;
    final pending = last?['pending'] == true;
    final help = _askingForHelp(prompt);
    final again = last?['help'] == true;
    if (help && !(again && pending)) {
      final askForQuestion = t(
        'Kita mula sikit-sikit. Taip soalan awak di sini, walaupun belum lengkap. Bahagian mana yang buat awak keliru?',
        'Let’s start small. Type your question here, even if it’s incomplete. Which part is confusing?',
      );
      return answer(
        pending && current != null
            ? t(
                'Boleh! Untuk soalan ${current + 1}, awak nak petunjuk dulu atau nak saya tunjuk jalan kerja?',
                'Of course! For question ${current + 1}, would you like a hint or the full working?',
              )
            : again && last?['text'] != askForQuestion
            ? askForQuestion
            : t(
                'Boleh! Awak nak saya bantu dengan apa? Hantar soalan atau beritahu topik yang awak tengah belajar.',
                'Of course! What would you like help with? Send me a question or tell me what you’re studying.',
              ),
        help: true,
        item: current,
        pending: pending,
        die: last?['die'] == true,
      );
    }
    if ((wantsHint || help) && number == null) {
      final named = StudyTopic.match(prompt);
      final study = has(
        'belajar|ulang kaji|ulangkaji|peperiksaan|exam|exams|study|studying|revision',
      );
      final topic = named != null && !named.chapter
          ? named.ms
          : study
          ? 'study'
          : explicit == null && named == null
          ? (last?['tipTopic'] ?? last?['studyTopic']) as String?
          : null;
      final same = unit == previous && topic == last?['tipTopic'];
      final next = same ? ((last?['tip'] as int?) ?? -1) + 1 : 0;
      if (topic != null) {
        final subject = StudyTopic.match(topic);
        final title = subject == null
            ? ''
            : en
            ? subject.en
            : subject.ms;
        final advice = _studyTips[next % _studyTips.length].inLanguage(en);
        return answer(
          title.isEmpty ? advice : '$title\n\n$advice',
          tip: next,
          tipTopic: topic,
        );
      }
      final item = current != null && current ~/ 6 == unit ? current : null;
      final tips = Chapter13Tips.lessonTips(unit);
      final first = item == null ? _lessonStrategies[unit] : catalog[item].hint;
      final sequence = [first, ...tips];
      return answer(
        sequence[next % sequence.length].inLanguage(en),
        tip: next,
        item: item,
        pending: item != null && pending,
        die: same && last?['die'] == true,
      );
    }
    final choiceText = pending && current != null
        ? catalog[current].choices.indexWhere(
            (s) => s
                .split('|')
                .any(
                  (part) =>
                      part.toLowerCase().replaceAll(' ', '') ==
                      prompt.replaceAll(' ', ''),
                ),
          )
        : -1;

    if (number != null ||
        practice ||
        (current != null &&
            (wantsSteps || (pending && (choice != null || choiceText >= 0))))) {
      final index = number != null
          ? (int.tryParse(number[1]!) ?? 0) - 1
          : practice
          ? unit * 6 +
                (current != null && current ~/ 6 == unit
                    ? (current + 1) % 6
                    : 0)
          : current!;
      if (index < 0 || index >= catalog.length) {
        return answer(
          t(
            'Pilih nombor soalan antara 1 hingga ${catalog.length}.',
            'Choose a question number from 1 to ${catalog.length}.',
          ),
        );
      }
      unit = index ~/ 6;
      final question = catalog[index];
      final title = question.prompt.inLanguage(en);
      final pick = choice == null ? choiceText : 'abcd'.indexOf(choice[1]!);
      if (wantsHint) {
        return answer(
          question.hint.inLanguage(en),
          item: index,
          tip: 0,
          pending: pending && index == current,
        );
      }
      if (step != null) {
        final i = (int.tryParse(step[1]!) ?? 0) - 1;
        if (i < 0 || i >= question.steps.length) {
          return answer(
            t(
              'Pilih langkah 1 hingga ${question.steps.length}.',
              'Choose a step from 1 to ${question.steps.length}.',
            ),
            item: index,
          );
        }
        return answer(
          _working(question, en, only: i),
          item: index,
          step: i + 1,
        );
      }
      if (wantsSteps || (pending && pick >= 0 && number == null && !practice)) {
        final feedback = pick < 0
            ? title
            : pick == question.correct
            ? t(
                'Betul! Mari semak caranya.',
                'Correct! Let’s check how it works.',
              )
            : t(
                'Belum tepat. Mari kita kira bersama.',
                'Not quite. Let’s work through it together.',
              );
        return answer('$feedback\n\n${_working(question, en)}', item: index);
      }
      return answer(
        [
          title,
          '',
          for (var i = 0; i < 4; i++) '${"ABCD"[i]}. ${question.choice(i, en)}',
          '',
          t(
            'Balas A, B, C atau D. Latihan ini tidak diberi markah.',
            'Reply with A, B, C or D. This practice is ungraded.',
          ),
        ].join('\n'),
        item: index,
        pending: true,
      );
    }

    if (has('teori|theoretical') && has('eksperimen|experimental')) {
      return answer(
        t(
          'Kebarangkalian teori dikira daripada semua kesudahan yang sama mungkin. Bagi syiling adil, peluang mendapat gambar ialah 1/2.\n\nKebarangkalian eksperimen pula berdasarkan keputusan sebenar. Jika gambar muncul 9 kali daripada 20 lambungan, nilainya ialah 9/20 = 0.45.\n\nKedua-dua nilai boleh berbeza kerana keputusan setiap lambungan adalah rawak.',
          'Theoretical probability uses equally likely outcomes. For a fair coin, the probability of heads is 1/2.\n\nExperimental probability uses actual results. If 9 out of 20 tosses land on heads, it is 9/20 = 0.45.\n\nThe values can differ because each toss is random.',
        ),
      );
    }
    final sample =
        has('ruang sampel|sample space') ||
        RegExp(r'\bn\s*\(\s*s\s*\)').hasMatch(prompt) ||
        has('maksud s|what is s|apa itu s');
    final counts = RegExp(
      r'\b(\d{1,6})\s*(?:kali\s+|times\s+)?(?:daripada|dari|dalam|out of|in|/)\s*(\d{1,6})\b',
    ).firstMatch(prompt);
    if (has('syiling|coins?') &&
        (sample ||
            unit == 1 && counts == null && !has('contoh|example|formula'))) {
      if (has('dua|two|twice|2')) {
        return answer(
          t(
            'Untuk dua lambungan syiling, tulis gambar sebagai G dan angka sebagai A. Urutan penting kerana GA dan AG ialah kesudahan berbeza.\n\nRuang sampel (S) ialah {GG, GA, AG, AA}. Bilangan kesudahan ialah n(S) = 2 × 2 = 4.',
            'For two coin tosses, write heads as H and tails as T. Order matters because HT and TH are different outcomes.\n\nThe sample space (S) is {HH, HT, TH, TT}. The number of outcomes is n(S) = 2 × 2 = 4.',
          ),
        );
      }
      return answer(
        t(
          'Syiling adil mempunyai dua kesudahan yang sama mungkin, iaitu gambar dan angka. Ruang sampel (S) ialah {gambar, angka}.\n\nKebarangkalian mendapat gambar ialah 1/2. Kebarangkalian mendapat angka juga 1/2.',
          'A fair coin has two equally likely outcomes, heads and tails. Its sample space (S) is {heads, tails}.\n\nThe probability of heads is 1/2. The probability of tails is also 1/2.',
        ),
      );
    }
    final dice = has('dadu|die|dice');
    final twoDice =
        dice &&
        has(r'(?:dua|2|two) (?:biji )?(?:dadu|dice)|dua kali|twice|2 kali');
    if (twoDice && sample) {
      return answer(
        t(
          'Tulis keputusan dua dadu sebagai pasangan tertib. Contohnya, (1, 2) berbeza daripada (2, 1).\n\nSetiap satu daripada 6 kesudahan dadu pertama boleh dipadankan dengan 6 kesudahan dadu kedua. Jadi bilangan unsur dalam ruang sampel (S) ialah n(S) = 6 × 6 = 36.',
          'Write the result of two dice as an ordered pair. For example, (1, 2) differs from (2, 1).\n\nEach of the 6 outcomes of the first die pairs with 6 outcomes of the second die. The number of elements in the sample space (S) is n(S) = 6 × 6 = 36.',
        ),
      );
    }
    if (sample) {
      unit = 1;
      return answer(
        t(
          'Ruang sampel (S) ialah set semua kesudahan yang mungkin.\n\nUntuk satu lambungan dadu biasa,\nS = {1, 2, 3, 4, 5, 6}.\n\nBilangan unsur dalam ruang sampel ditulis sebagai n(S). Di sini, n(S) = 6.',
          'The sample space (S) is the set of all possible outcomes.\n\nFor one roll of a standard die,\nS = {1, 2, 3, 4, 5, 6}.\n\nThe number of elements in the sample space is written as n(S). Here, n(S) = 6.',
        ),
      );
    }
    if (unit == 1 &&
        !twoDice &&
        counts == null &&
        (dice || (last?['die'] == true && explicit == null))) {
      final roll = _die(prompt, en);
      if (roll != null) {
        unit = 1;
        return answer(roll, die: true);
      }
    }
    if (counts != null &&
        (unit != 2 || (explicit == null && !counts[0]!.contains('/')))) {
      final hits = int.parse(counts[1]!);
      final total = int.parse(counts[2]!);
      if (total == 0 || hits > total) {
        return answer(
          t(
            'Jumlah cubaan mesti lebih daripada sifar. Bilangan kejayaan pula tidak boleh melebihi jumlah cubaan.',
            'The trial count must be positive. The number of successes cannot exceed the number of trials.',
          ),
        );
      }
      unit = 0;
      return answer(_ratio(hits, total, en, experimental: true));
    }
    if (unit == 2 && !has('formula')) {
      final value = RegExp(r'(?:^|[ =])(-?\d+(?:[.,]\d+)?)(%?)(?:$|[ ?.])')
          .firstMatch(prompt);
      final reverse = RegExp(r"a[′']\)\s*=").hasMatch(prompt);
      final given = counts == null
          ? double.tryParse(value?[1]?.replaceAll(',', '.') ?? '')
          : null;
      final fraction = counts != null
          ? int.parse(counts[1]!) / int.parse(counts[2]!)
          : given == null
          ? null
          : given / (value?[2] == '%' ? 100 : 1);
      if (fraction != null && !prompt.contains('13.3')) {
        if (!fraction.isFinite || fraction < 0 || fraction > 1) {
          return answer(
            t(
              'Kebarangkalian mesti antara 0 dan 1.',
              'A probability must be between 0 and 1.',
            ),
          );
        }
        final from = reverse ? 'A′' : 'A', to = reverse ? 'A' : 'A′';
        final result = counts == null
            ? _decimal(1 - fraction)
            : _fraction(
                int.parse(counts[2]!) - int.parse(counts[1]!),
                int.parse(counts[2]!),
              );
        final original = counts == null
            ? _decimal(fraction)
            : '${counts[1]}/${counts[2]}';
        return answer(
          [
            en ? WorkStep.complement.en : WorkStep.complement.ms,
            '',
            'P($to) = 1 − P($from)',
            'P($to) = 1 − $original = $result',
          ].join('\n'),
        );
      }
    }
    if (has('formula|rumus|equation') ||
        prompt.contains('p(a)') ||
        prompt.contains('n(a)')) {
      final formula = [
        WorkStep.experimental,
        WorkStep.probability,
        WorkStep.complement,
        WorkStep.count,
      ][unit];
      return answer(
        '${en ? formula.en : formula.ms}\n\n${formula.calculation}',
      );
    }
    if (has('contoh|examples?|contohnya') ||
        (more && last?['example'] != null)) {
      // Keep a short, per-conversation trail so an intervening tip does not
      // reset "contoh lain" back to the same worked example.
      final prior = request.history.reversed
          .where((m) => !m.isUser)
          .map((m) => m.toJson())
          .where((m) => m['unit'] == unit && m['example'] != null)
          .firstOrNull;
      final choices = catalog.skip(unit * 6).take(6).length;
      final index = ((prior?['example'] as int? ?? -1) + 1) % (choices + 1);
      if (index == 0) {
        return answer(units[unit].example.inLanguage(en), example: 0);
      }
      // The first bank question in 13.2 uses the same die as the lesson.
      final item = unit * 6 + index % choices;
      final question = catalog[item];
      return answer(
        '${question.prompt.inLanguage(en)}\n\n${_working(question, en)}',
        item: item,
        example: index,
      );
    }
    if (explicit != null ||
        has('kebarangkalian|probability|peluang') ||
        (last?['unit'] != null &&
            RegExp(r'^(apa maksudnya|why|kenapa|terangkan|explain)[?.!]*$')
                .hasMatch(prompt))) {
      if (explicit == null && has('kebarangkalian|probability|peluang')) {
        unit = 0;
      }
      return answer(units[unit].idea.inLanguage(en));
    }
    if (RegExp(r'^(?:siapa awak|who are you)(?: emberlyn)?[.!?]*$')
        .hasMatch(prompt)) {
      return answer(
        t(
          'Hai! Saya Emberlyn (AI Assistant MathHUB). Saya boleh terangkan konsep, tunjuk contoh dan semak latihan Bab 13. Nak mulakan dengan apa?',
          'Hi! I’m Emberlyn (AI Assistant MathHUB). I can explain concepts, work through examples and check Chapter 13 exercises. What would you like to start with?',
        ),
      );
    }
    if (has('terima kasih|thanks|thank you')) {
      return answer(
        t(
          'Sama-sama! Nak cuba satu soalan?',
          'You’re welcome! Want to try a question?',
        ),
      );
    }
    if (references != null) {
      final rephrase = t(
        'Bahagian mana yang awak nak saya bantu? Cuba tulis “Saya tak faham …” dan sambung dengan topik atau satu langkah dalam soalan awak.',
        'Which part would you like help with? Try starting with “I don’t understand …” and add the topic or one step from your question.',
      );
      return EmberlynAnswer(
        source: 'mathhub.unmatched',
        metadata: const {'noSuggestions': true},
        text:
            last?['source'] == 'mathhub.unmatched' && last?['text'] != rephrase
            ? rephrase
            : t(
                'Saya belum dapat padankan soalan ini dengan rujukan yang sesuai. Cuba nyatakan satu topik seperti “Teorem Pythagoras”, “Fotosintesis” atau “Ruang sampel”.',
                'I couldn’t match this question to a suitable reference. Try naming one topic such as “Pythagorean theorem”, “Photosynthesis” or “Sample space”.',
              ),
      );
    }
    return answer(
      t(
        'Saya boleh bantu dengan kebarangkalian Bab 13. Cuba tanya “Apa itu ruang sampel?” atau “Berapakah peluang mendapat nombor genap pada dadu?”',
        'I can help with Chapter 13 probability. Try “What is a sample space?” or “What is the probability of rolling an even number on a die?”',
      ),
    );
  }

  String _working(Question question, bool en, {int? only}) => [
    for (final (i, s) in question.steps.indexed)
      if (only == null || only == i)
        '${i + 1}. ${en ? s.en : s.ms}${s.calculation == null ? "" : "\n${s.calculation}"}',
    if (only == null)
      '${en ? "Answer" : "Jawapan"}  •  ${question.choice(question.correct, en)}',
  ].join('\n\n');

  String _decimal(double v) =>
      v.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');

  String _fraction(int n, int d) {
    final gcd = n.gcd(d);
    return d == gcd ? '${n ~/ gcd}' : '${n ~/ gcd}/${d ~/ gcd}';
  }

  String _ratio(int hits, int total, bool en, {bool experimental = false}) {
    final step = experimental ? WorkStep.experimental : WorkStep.probability;
    final simple = _fraction(hits, total);
    final decimal = hits / total;
    final text = _decimal(decimal);
    return [
      en ? step.en : step.ms,
      step.calculation!,
      'P(A) = $hits/$total${simple == "$hits/$total" ? "" : " = $simple"}',
      if (text != simple)
        'P(A) ${double.parse(text) == decimal ? "=" : "≈"} $text',
    ].join('\n');
  }

  String? _die(String prompt, bool en) {
    final criterion = RegExp(
      r'\b(genap|even|ganjil|odd|perdana|prime|gandaan|multiple of|lebih (?:besar )?(?:daripada|dari)|greater than|more than|kurang (?:daripada|dari)|less than|below)\b(?:\s+(\d+))?',
    ).allMatches(prompt).toList();
    if (criterion.length != 1 ||
        RegExp(r'\b(bukan|not|atau|or|and|dan)\b').hasMatch(prompt)) {
      return null;
    }
    final limit = int.tryParse(criterion.single[2] ?? '');
    bool? qualifies(int n) => switch (criterion.single[1]) {
      'genap' || 'even' => n.isEven,
      'ganjil' || 'odd' => n.isOdd,
      'perdana' || 'prime' => const [2, 3, 5].contains(n),
      'gandaan' ||
      'multiple of' => limit == null || limit == 0 ? null : n % limit == 0,
      'less than' ||
      'below' ||
      'kurang daripada' ||
      'kurang dari' => limit == null ? null : n < limit,
      _ => limit == null ? null : n > limit,
    };
    if (qualifies(1) == null) return null;
    final faces = [
      for (var n = 1; n <= 6; n++)
        if (qualifies(n)!) n,
    ];
    final list = '{${faces.join(", ")}}';
    return [
      en
          ? 'For one fair six-sided die, the sample space (S) is {1, 2, 3, 4, 5, 6}.'
          : 'Bagi satu lambungan dadu adil, ruang sampel (S) ialah {1, 2, 3, 4, 5, 6}.',
      en
          ? 'The matching outcomes form event A = $list.'
          : 'Kesudahan yang memenuhi syarat membentuk peristiwa A = $list.',
      _ratio(faces.length, 6, en),
    ].join('\n\n');
  }
}
