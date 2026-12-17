part of 'content.dart';

// The first check stays compatible with the original lesson. Subsequent checks
// rotate within that skill, never consuming questions from the graded quiz.
Question lessonCheck(int module, int attempt) {
  RangeError.checkNotNegative(attempt, 'attempt');
  if (attempt == 0) return checkpoints[module];
  final variants = _retries[module];
  return variants[(attempt - 1) % variants.length];
}

final _retries = [
  [
    for (final (hits, trials, slot) in const [
      (6, 10, 0),
      (7, 20, 3),
      (16, 25, 1),
      (8, 20, 2),
      (13, 25, 1),
      (14, 20, 0),
      (24, 40, 3),
      (11, 20, 2),
      (38, 50, 0),
      (21, 50, 1),
      (22, 40, 2),
      (32, 40, 3),
    ])
      _experiment(hits, trials, slot),
  ],
  [
    for (final (total, limit, above, slot) in const [
      (6, 3, true, 3),
      (8, 3, false, 0),
      (10, 6, true, 2),
      (6, 5, false, 1),
      (12, 9, true, 0),
      (10, 7, false, 3),
      (8, 2, true, 1),
      (12, 5, false, 2),
      (6, 2, true, 3),
      (10, 9, false, 1),
      (8, 4, true, 0),
      (12, 11, false, 2),
    ])
      _outcomes(total, limit, above, slot),
  ],
  [
    for (final (hundredths, slot) in const [
      (30, 1),
      (65, 2),
      (42, 0),
      (75, 3),
      (16, 2),
      (52, 1),
      (24, 3),
      (83, 0),
      (38, 1),
      (57, 2),
      (72, 0),
      (34, 3),
    ])
      _complement(hundredths, slot),
  ],
  [
    for (final (total, numerator, denominator, slot) in const [
      (20, 1, 4, 2),
      (30, 2, 5, 0),
      (24, 3, 8, 3),
      (36, 2, 3, 1),
      (40, 3, 5, 0),
      (48, 1, 6, 3),
      (60, 7, 10, 2),
      (28, 3, 7, 1),
      (32, 5, 8, 3),
      (45, 2, 9, 0),
      (72, 5, 12, 1),
      (50, 3, 10, 2),
    ])
      _countItems(total, numerator, denominator, slot),
  ],
];

List<String> _options(String answer, int slot, List<String> distractors) {
  final choices = (distractors.toSet()..remove(answer)).take(3).toList();
  choices.insert(slot, answer);
  return choices;
}

String _decimal(int hundredths) => (hundredths / 100).toStringAsFixed(2);

Question _experiment(int hits, int trials, int slot) {
  final value = 100 * hits ~/ trials;
  final answer = _decimal(value);
  final Copy prompt = switch (trials) {
    10 || 40 => (
      'Roda diputar $trials kali dan berhenti pada warna biru $hits kali. Berapakah kebarangkalian eksperimen mendapat warna biru?',
      'A spinner lands on blue $hits times in $trials spins. What is the experimental probability of landing on blue?',
    ),
    20 => (
      'Dalam $trials lambungan syiling, angka muncul $hits kali. Berapakah kebarangkalian eksperimen mendapat angka?',
      'A coin lands on tails $hits times in $trials tosses. What is the experimental probability of tails?',
    ),
    _ => (
      'Mira berjaya menjaringkan $hits daripada $trials lontaran bola keranjang. Berapakah kebarangkalian eksperimen Mira menjaringkan bola?',
      'Mira scores on $hits of $trials basketball shots. What is her experimental probability of scoring?',
    ),
  };
  return Question(
    prompt,
    _options(answer, slot, [
      _decimal(100 - value),
      _decimal(value - 10),
      _decimal(value + 10),
      _decimal(hits),
    ]),
    slot,
    [
      WorkStep.experimental,
      WorkStep(
        'Peristiwa yang dikehendaki berlaku $hits kali dalam $trials cubaan.',
        'The event occurred $hits times in $trials trials.',
      ),
      WorkStep.frequency(hits, trials),
      WorkStep(
        'Bahagikan kekerapan dengan jumlah cubaan.',
        'Divide the frequency by the number of trials.',
        '$hits ÷ $trials = $answer',
      ),
    ],
    hint: (
      'Cari bilangan kali peristiwa yang diminta berlaku. Bahagikan bilangan itu dengan jumlah $trials cubaan.',
      'Count how often the requested event occurred. Divide that number by all $trials trials.',
    ),
  );
}

String _fraction(int n, int d) {
  final common = n.gcd(d);
  return '${n ~/ common}/${d ~/ common}';
}

Question _outcomes(int total, int limit, bool above, int slot) {
  final numbers = [
    for (int i = 1; i <= total; i++)
      if (above ? i > limit : i < limit) i,
  ];
  final count = numbers.length;
  final divisor = count.gcd(total);
  final ms = above ? 'lebih besar daripada' : 'kurang daripada';
  final en = above ? 'greater than' : 'less than';
  final Copy context = total == 6
      ? ('Sebiji dadu adil dilambung sekali.', 'A fair die is rolled once.')
      : (
          'Sekeping kad dipilih secara rawak daripada $total kad bernombor 1 hingga $total.',
          'One card is drawn at random from $total cards numbered 1 to $total.',
        );
  return Question(
    (
      '${context.$1} Berapakah kebarangkalian mendapat nombor $ms $limit?',
      '${context.$2} What is the probability of getting a number $en $limit?',
    ),
    _options(_fraction(count, total), slot, [
      for (final n in [count + 1, total - count, count - 1, 1, 2, 3])
        _fraction(n, total),
    ]),
    slot,
    [
      WorkStep.probability,
      WorkStep(
        'Senaraikan nombor yang $ms $limit. Jangan sertakan $limit.',
        'List the numbers $en $limit. Exclude $limit.',
        'A = {${numbers.join(", ")}}',
      ),
      WorkStep.ratio(count, total),
      WorkStep.reduce(count, total, divisor),
    ],
    hint: (
      'Senaraikan nombor dari 1 hingga $total. Tandakan hanya nombor yang $ms $limit dan bilang tanda itu.',
      'List the numbers from 1 to $total. Mark only those $en $limit and count the marks.',
    ),
  );
}

Question _complement(int value, int slot) {
  final given = _decimal(value);
  final answer = _decimal(100 - value);
  final Copy prompt = value.isEven
      ? (
          'Kebarangkalian memilih guli merah ialah $given. Berapakah kebarangkalian memilih guli yang bukan merah?',
          'The probability of drawing a red marble is $given. What is the probability of drawing a marble that is not red?',
        )
      : (
          'Kebarangkalian bas tiba tepat pada waktunya ialah $given. Berapakah kebarangkalian bas itu tidak tiba tepat pada waktunya?',
          'The probability that a bus arrives on time is $given. What is the probability that it does not arrive on time?',
        );
  return Question(
    prompt,
    _options(answer, slot, [
      given,
      _decimal(90 - value),
      _decimal(110 - value),
      '0.50',
    ]),
    slot,
    [
      WorkStep.complement,
      WorkStep(
        'Ambil A sebagai peristiwa yang diberi. Soalan meminta pelengkapnya.',
        'Let A be the given event. We need its complement.',
        'P(A′) = 1 − $given',
      ),
      WorkStep(
        'Sejajarkan titik perpuluhan dan tolak.',
        'Line up the decimal points and subtract.',
        '1.00 − $given = $answer',
      ),
    ],
    hint: (
      'Jumlah kebarangkalian dua peristiwa yang saling melengkapi ialah satu. Berapakah baki selepas menolak $given?',
      'An event and its complement have probabilities that add to one. What remains after subtracting $given?',
    ),
  );
}

Question _countItems(int total, int n, int d, int slot) {
  final group = total ~/ d;
  final count = group * n;
  final Copy prompt = total % 3 == 0
      ? (
          'Sebuah kotak mengandungi $total tiket. Kebarangkalian memilih tiket bertuah secara rawak ialah $n/$d. Berapa keping tiket bertuah di dalam kotak?',
          'A box contains $total tickets. The probability of drawing a winning ticket at random is $n/$d. How many winning tickets are in the box?',
        )
      : (
          'Sebuah beg mengandungi $total biji guli. Kebarangkalian memilih guli hijau secara rawak ialah $n/$d. Berapa biji guli hijau di dalam beg?',
          'A bag contains $total marbles. The probability of drawing a green marble at random is $n/$d. How many green marbles are in the bag?',
        );
  return Question(
    prompt,
    _options('$count', slot, [
      '${total - count}',
      '$group',
      '${count + group}',
      '${count - 1}',
      '${count + 1}',
    ]),
    slot,
    [
      WorkStep.count,
      WorkStep(
        'Masukkan kebarangkalian dan jumlah objek.',
        'Substitute the probability and the total number of objects.',
        'n(A) = $n/$d × $total',
      ),
      WorkStep(
        'Bahagikan $total objek kepada $d kumpulan sama besar.',
        'Divide $total objects into $d equal groups.',
        '$total ÷ $d = $group',
      ),
      WorkStep(
        'Ambil $n kumpulan untuk mendapatkan bilangan yang dicari.',
        'Take $n groups to find the required count.',
        '$n × $group = $count',
      ),
    ],
    hint: (
      'Bahagikan jumlah objek kepada kumpulan sama besar mengikut penyebut. Pengangka menunjukkan bilangan kumpulan yang diperlukan.',
      'Divide the objects into equal groups using the denominator. The numerator tells you how many groups to take.',
    ),
  );
}
