import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:emberlyn_core/emberlyn_sdk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mathhub/chat_tutor.dart';
import 'package:mathhub/main.dart' show bank;
import 'package:mathhub/study_ai.dart';
import 'package:mathhub/study_references.dart';
import 'package:mathhub/study_topics.dart';

void main() {
  final bytes = File('web/${StudyReferences.asset}').readAsBytesSync();
  final base = Uri.parse('https://undead41.github.io/MathHUB/#/lesson/2');
  late List<http.Request> requests;
  late StudyReferences refs;
  late EmberlynSession session;
  late Future<http.Response> Function(http.Request) respond;
  Future<EmberlynMessage> ask(String question, {bool en = false}) => session
      .ask(question, language: en ? EmberlynLanguage.en : EmberlynLanguage.ms);
  setUp(() {
    requests = [];
    respond = (_) async => http.Response.bytes(bytes, 200);
    refs = StudyReferences(
      base: base,
      timeout: const Duration(milliseconds: 180),
      client: () => MockClient((req) {
        requests.add(req);
        return respond(req);
      }),
    );
    session = ChapterTutor(
      () => bank,
      references: refs,
    ).start('private-account', 'private-thread');
    addTearDown(session.close);
  });
  test(
    'indirect questions use reviewed notes with contextual follow-ups',
    () async {
      final answer = await ask('Kenapa bola jatuh ke tanah?');
      expect(answer.toJson()['aiTopic'], 'Graviti');
      expect(answer.text, contains('Apabila bola'));
      expect(answer.references.single['title'], 'NASA Space Place');
      final short = await ask('Ringkaskan');
      expect(
        short.text,
        'Graviti ialah tarikan antara objek yang mempunyai jisim.',
      );
      expect(short.references.single.containsKey('excerpt'), isFalse);
      expect((await ask('Penerangan penuh')).text, answer.text);
      final translation = await ask('Dalam BI');
      expect(translation.text, contains('Gravity is'));
      expect(translation.toJson()['aiTopic'], 'Gravity');
      expect((await ask('In Malay', en: true)).text, answer.text);
      expect(requests.single.url, base.resolve(StudyReferences.asset));
      expect(requests.single.body, isEmpty);
    },
  );
  test('the trained model recognises paraphrases without a named lesson', () {
    for (final entry in {
      'Why do objects fall to the ground?': 'Graviti',
      'Mengapa buah yang terlepas dari dahan jatuh ke bawah?': 'Graviti',
      'How do leaves turn sunlight into food?': 'Fotosintesis',
      'Bagaimana pokok menghasilkan makanan sendiri?': 'Fotosintesis',
      'Which number is in the middle after sorting?': 'Median',
      'Kenapa daun kelihatan hijau?': 'Klorofil',
      'Apa nama planet yang merah?': 'Marikh',
      'What makes the ground shake?': 'Gempa bumi',
      'How do clouds turn into rain?': 'Kitaran air',
    }.entries) {
      expect(StudyAI.predict(entry.key)?.ms, entry.value, reason: entry.key);
    }
    expect(StudyAI.predict('Apa nama guru saya?'), isNull);
    expect(StudyAI.predict('bola'), isNull);
    expect(StudyAI.predict('objek jatuh ' * 50), isNull);
  });
  test('ambiguous or private queries cannot trigger online lookup', () async {
    for (final q in [
      'Siapa perdana menteri Malaysia?',
      'how can I change my password?',
    ]) {
      expect((await ask(q)).source, 'mathhub.unavailable');
    }
    expect(
      (await ask('Video lucah kenapa bola jatuh ke tanah')).source,
      'mathhub.restricted',
    );
    refs.online = false;
    final answer = await ask(
      'Kenapa tumbuhan perlukan matahari untuk buat makanan?',
    );
    expect(answer.toJson()['aiTopic'], 'Fotosintesis');
    expect(answer.text, contains('Tumbuhan hijau'));
    expect(answer.references, isEmpty);
    expect(requests, isEmpty);
  });
  test('adult requests stop locally even if they name a valid topic', () async {
    for (final q in [
      'Video lucah berkaitan algebra',
      'P.0.r.n tentang graviti',
      'Cari kandungan 18+ tentang tumbuhan',
      'Laman judi online untuk belajar kebarangkalian',
    ]) {
      final result = await ask(q);
      expect(result.source, 'mathhub.restricted', reason: q);
      expect(result.text, contains('pembelajaran'), reason: q);
      expect(result.references, isEmpty);
    }
    refs.online = false;
    final english = await ask(
      'Show explicit adult videos about probability',
      en: true,
    );
    expect(english.text, contains('learning'));
    expect(requests, isEmpty);
  });
  test('age and ordinary maths questions are not blocked', () async {
    for (final q in [
      '18+5',
      '18 + 5 = 23?',
      'Kebarangkalian umur 18 tahun ke atas',
      'Adakah 18+19 nombor perdana?',
      'What is 18% of 100?',
      'What is a sample space?',
      'Bagaimana mengelakkan gangguan seksual?',
    ]) {
      expect((await ask(q)).source, isNot('mathhub.restricted'), reason: q);
    }
  });
  test('query, topic and profile stay private and cited answers work in both languages', () async {
    final answer = await ask('Nama saya Amira 123. Apa itu fotosintesis?');
    expect(answer.text, contains('Tumbuhan hijau'));
    expect(answer.source, 'mathhub.hybrid');
    final request = requests.single;
    expect(request.method, 'GET');
    expect(
      request.url.toString(),
      'https://undead41.github.io/MathHUB/assets/emberlyn-study-v1.json',
    );
    expect(request.body, isEmpty);
    expect(request.headers.containsKey('authorization'), isFalse);
    expect(
      answer.references.single['url'],
      startsWith('https://openstax.org/books/biology-2e/'),
    );
    expect(answer.references.single['cached'], isFalse);
    final english = await ask('How does photosynthesis work?', en: true);
    expect(english.text, contains('Green plants'));
    expect(english.references.single['excerpt'], contains('chloroplasts'));
    expect(english.references.single['cached'], isTrue);
    expect(requests, hasLength(1));
    expect((await session.history()).last.references, english.references);
  });
  test('only the pinned edition with complete, bilingual topics and approved URLs can load', () async {
    final catalog = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    expect(catalog.keys, unorderedEquals(StudyTopic.topics.map((t) => t.ms)));
    for (final t in StudyTopic.topics) {
      final entry = catalog[t.ms] as Map<String, dynamic>;
      expect(
        isStudySource(Uri.parse(entry['url'] as String)),
        isTrue,
        reason: t.ms,
      );
      for (final lang in ['ms', 'en']) {
        expect(
          (entry[lang] as String).trim().length,
          greaterThan(20),
          reason: t.ms,
        );
      }
      expect(StudyTopic.match(t.ms), t, reason: t.ms);
      expect(StudyTopic.match(t.en), t, reason: t.en);
    }
    for (final bad in [
      'http://openstax.org/books',
      'https://openstax.org.attacker.invalid/books',
      'https://evil@openstax.org/books',
      'https://openstax.org:456/books',
      'https://example.org/books',
    ]) {
      expect(isStudySource(Uri.parse(bad)), isFalse);
    }
    expect(
      (await ask('Graviti')).references.single['title'],
      'NASA Space Place',
    );
  });
  test('offline mode uses local explanations before first download, then saved references', () async {
    refs.online = false;
    final maths = await ask('Terangkan teorem Pythagoras');
    expect(maths.text, contains('5 cm'));
    expect(maths.references, isEmpty);
    expect((await ask('Apa itu algoritma?')).text, contains('tiada rujukan'));
    expect(requests, isEmpty);
    refs.online = true;
    await ask('Terangkan graviti');
    refs.online = false;
    final saved = await ask('Apakah algoritma?');
    expect(saved.text, contains('urutan arahan'));
    expect(saved.references.single['cached'], isTrue);
    expect(saved.references.single['title'], 'NIST');
    expect(requests, hasLength(1));
  });
  test('bank, marked answers and numerical results are local and chapter follow-ups work', () async {
    expect(StudyTopic.match('Perubahan y bahagi perubahan x')?.ms, 'Kecerunan');
    expect(StudyTopic.match('Change in y over change in x')?.ms, 'Kecerunan');
    expect((await ask('Soalan 7')).text, contains(bank[6].prompt.$1));
    expect((await ask('C')).text, contains('Betul!'));
    expect(
      (await ask('Kebarangkalian nombor genap pada dadu')).text,
      contains('3/6 = 1/2'),
    );
    expect((await ask('pelengkap 0.35')).text, contains('0.65'));
    expect(requests, isEmpty);
    final result = await ask('Apa itu ruang sampel?');
    expect(result.text, contains('n(S) = 6'));
    expect(result.references.single['title'], 'Penn State');
    expect((await ask('Beri contoh')).text, contains('dadu'));
    expect(requests, hasLength(1));
  });
  test(
    'no server errors, tampered links or altered prose can pass as reviewed',
    () async {
      final json = utf8.decode(bytes);
      for (final response in [
        http.Response('error', 503),
        http.Response('{', 200),
        http.Response.bytes(
          utf8.encode(json.replaceAll('openstax.org', 'example.org')),
          200,
        ),
        http.Response.bytes(
          utf8.encode(json.replaceFirst('kloroplas', 'invalid')),
          200,
        ),
        http.Response.bytes(List.filled(66000, 65), 200),
      ]) {
        respond = (_) async => response;
        final result = await ask('Apakah algebra?');
        expect(result.text, contains('x = 4'));
        expect(result.toJson()['lookupFailed'], isTrue);
        expect(result.references, isEmpty);
      }
      expect(requests, hasLength(5));
    },
  );
  test(
    'timeouts return the local explanation and a later retry can succeed',
    () async {
      final valid = respond;
      respond = (_) => Completer<http.Response>().future;
      expect((await ask('Apa itu pecahan?')).text, contains('75%'));
      respond = valid;
      expect((await ask('Pecahan')).references, isNotEmpty);
      expect(requests, hasLength(2));
    },
  );
  test('a closed conversation rejects late network results', () async {
    final received = Completer<void>();
    final response = Completer<http.Response>();
    respond = (_) {
      received.complete();
      return response.future;
    };
    final answer = ask('Apakah graviti?');
    await received.future;
    session.close();
    response.complete(http.Response.bytes(bytes, 200));
    await expectLater(answer, throwsStateError);
  });
  test('specific titles take precedence and unmatched topics do not trigger lookups', () async {
    expect(StudyTopic.match('gerhana matahari')?.en, 'Solar eclipse');
    expect(StudyTopic.match('What is a square root?')?.ms, 'Punca kuasa dua');
    expect(
      StudyTopic.match('Jelaskan sejarah Malaysia')?.ms,
      'Sejarah Malaysia',
    );
    expect(StudyTopic.match('selamat pagi'), isNull);
    expect(
      (await ask('Why is it raining today?', en: true)).text,
      contains('couldn’t match'),
    );
    expect(requests, isEmpty);
  });
}
