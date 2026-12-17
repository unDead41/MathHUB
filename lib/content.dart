part 'checkpoint_variants.dart';

typedef Copy = (String, String);

extension LocalCopy on Copy {
  String inLanguage(bool english) => english ? $2 : $1;
}

class Unit {
  const Unit(
    this.title,
    this.standard,
    this.pages,
    this.minutes,
    this.idea,
    this.formula,
    this.example,
  );
  final Copy title, idea, formula, example;
  final String standard, pages;
  final int minutes;
}

const units = [
  Unit(
    ('Kebarangkalian Eksperimen', 'Experimental Probability'),
    '13.1.1 – 13.1.2',
    '278–279',
    5,
    (
      'Kebarangkalian mengukur kemungkinan sesuatu peristiwa berlaku. Nilai 0 bermaksud mustahil dan 1 bermaksud pasti. Dalam eksperimen, kita menganggarkan kemungkinan itu daripada hasil cubaan sebenar.',
      'Probability measures how likely an event is. Zero means impossible and one means certain. In an experiment, we estimate this likelihood from actual trials.',
    ),
    (
      'Kebarangkalian eksperimen = Kekerapan peristiwa ÷ Bilangan cubaan',
      'Experimental probability = Event frequency ÷ Number of trials',
    ),
    (
      'Syiling dilambung 25 kali dan gambar muncul 14 kali. Kebarangkalian eksperimen mendapat gambar ialah 14/25 = 0.56. Apabila bilangan lambungan bertambah, nisbah ini cenderung menghampiri 0.5 bagi syiling adil. Nisbah itu masih boleh turun naik.',
      'A coin is tossed 25 times and lands on heads 14 times. The experimental probability of heads is 14/25 = 0.56. With many tosses of a fair coin, the ratio tends towards 0.5, though it can still fluctuate.',
    ),
  ),
  Unit(
    ('Kebarangkalian Teori', 'Theoretical Probability'),
    '13.2.1 – 13.2.3',
    '280–286',
    8,
    (
      'Ruang sampel S mengandungi semua kesudahan yang mungkin. Peristiwa A ialah subset S yang memenuhi syarat tertentu. Apabila semua kesudahan sama boleh jadi, kita boleh mengira kebarangkalian dengan membilang unsur dalam kedua-dua set.',
      'The sample space S contains all possible outcomes. Event A is the subset of S that meets a condition. When outcomes are equally likely, we can calculate the probability by counting the elements of each set.',
    ),
    ('P(A) = n(A) / n(S)', 'P(A) = n(A) / n(S)'),
    (
      'Bagi sebiji dadu adil, S = {1, 2, 3, 4, 5, 6}. Untuk mendapat nombor genap, A = {2, 4, 6}. Maka P(A) = 3/6 = 1/2. Bandingkan nilai ini dengan nisbah yang diperoleh dalam simulasi.',
      'For a fair die, S = {1, 2, 3, 4, 5, 6}. For an even number, A = {2, 4, 6}. So P(A) = 3/6 = 1/2. Compare this with the ratio you observe in the simulation.',
    ),
  ),
  Unit(
    ('Peristiwa Pelengkap', 'Complementary Events'),
    '13.3.1 – 13.3.2',
    '287–289',
    6,
    (
      'Pelengkap bagi peristiwa A, ditulis A′, terdiri daripada semua kesudahan dalam ruang sampel (S) yang tidak termasuk dalam A. Setiap kesudahan berada dalam tepat satu daripada dua set ini.',
      'The complement of event A, written A′, contains all outcomes in the sample space (S) that are outside A. Each outcome belongs to exactly one of these two sets.',
    ),
    (
      'P(A) + P(A′) = 1      •      P(A′) = 1 − P(A)',
      'P(A) + P(A′) = 1      •      P(A′) = 1 − P(A)',
    ),
    (
      'Pilih satu kad secara rawak daripada S = {1, 2, 3, 4, 5}. Jika A ialah mendapat nombor kurang daripada 3, A = {1, 2} dan A′ = {3, 4, 5}. Jadi P(A′) = 1 − 2/5 = 3/5.',
      'Pick a card at random from S = {1, 2, 3, 4, 5}. If A means getting a number below 3, A = {1, 2} and A′ = {3, 4, 5}. Therefore P(A′) = 1 − 2/5 = 3/5.',
    ),
  ),
  Unit(
    ('Penyelesaian Masalah', 'Problem Solving'),
    '13.4.1',
    '290–291',
    7,
    (
      'Kenal pasti apa yang dipilih secara rawak dan peristiwa yang dikehendaki. Pastikan setiap pilihan sama boleh jadi. Bina nisbah dan semak sama ada jawapan berada antara 0 dengan 1.',
      'Identify what is selected at random and the event of interest. Check that each choice is equally likely. Form the ratio and check that your answer is between 0 and 1.',
    ),
    (
      'Bilangan yang memenuhi syarat = P(A) × n(S)',
      'Number of favourable outcomes = P(A) × n(S)',
    ),
    (
      'Daripada 60 tiket, 15 memenangi hadiah. Bagi satu tiket yang dipilih secara rawak, P(menang) = 15/60 = 1/4. Jika jumlah tiket menjadi 100 dan peluang menang dikekalkan, 25 tiket mesti memenangi hadiah.',
      'Of 60 tickets, 15 win a prize. For a randomly chosen ticket, P(win) = 15/60 = 1/4. If there are 100 tickets with the same chance of winning, 25 must be winning tickets.',
    ),
  ),
];

class WorkStep {
  const WorkStep(this.ms, this.en, [this.calculation, this.tex]);
  final String ms, en;
  final String? calculation, tex;

  static const experimental = WorkStep(
    'Kebarangkalian eksperimen bagi peristiwa A ditulis P(A). Bahagikan kekerapan peristiwa itu, f(A), dengan jumlah cubaan, N.',
    'The experimental probability of event A is written P(A). Divide its frequency, f(A), by the total number of trials, N.',
    'P(A) = f(A) ÷ N',
    r'P(A)=\frac{f(A)}{N}',
  );
  static const probability = WorkStep(
    'Kebarangkalian peristiwa A ditulis P(A). Bahagikan bilangan kesudahan yang memenuhi syarat, n(A), dengan jumlah kesudahan dalam ruang sampel (S), iaitu n(S).',
    'The probability of event A is written P(A). Divide the number of favourable outcomes, n(A), by the total number of outcomes in the sample space (S), written n(S).',
    'P(A) = n(A) ÷ n(S)',
    r'P(A)=\frac{n(A)}{n(S)}',
  );
  static const complement = WorkStep(
    'Peristiwa A dan pelengkapnya (A′) merangkumi semua kemungkinan. Jumlah kebarangkalian peristiwa A, P(A), dan kebarangkalian pelengkapnya, P(A′), ialah 1.',
    'Event A and its complement (A′) cover all possible outcomes. The probability of A, P(A), and the probability of its complement, P(A′), add up to 1.',
    'P(A′) = 1 − P(A)',
    r"P(A')=1-P(A)",
  );
  static const remaining = WorkStep(
    'Untuk mencari pelengkap bagi peristiwa A (A′), keluarkan semua unsur A daripada ruang sampel (S). Simbol ∖ bermaksud mengeluarkan unsur tersebut.',
    'To find the complement of event A (A′), remove all elements of A from the sample space (S). The symbol ∖ means to remove those elements.',
    'A′ = S ∖ A',
    r"A'=S\setminus A",
  );
  static const count = WorkStep(
    'Untuk mencari bilangan kesudahan bagi peristiwa A, ditulis n(A), darabkan kebarangkalian peristiwa itu, P(A), dengan jumlah kesudahan dalam ruang sampel (S), iaitu n(S).',
    'To find the number of outcomes in event A, written n(A), multiply its probability, P(A), by the total number of outcomes in the sample space (S), written n(S).',
    'n(A) = P(A) × n(S)',
    r'n(A)=P(A)\times n(S)',
  );
  static const pairs = WorkStep(
    'Bilangan pasangan dalam ruang sampel (S) ditulis n(S). Darabkan bilangan pilihan pertama (a) dengan bilangan pilihan kedua (b).',
    'The number of pairs in the sample space (S) is written n(S). Multiply the number of first choices (a) by the number of second choices (b).',
    'n(S) = a × b',
    r'n(S)=a\times b',
  );

  const WorkStep.ratio(int hits, int total)
    : this(
        'Masukkan n(A) = $hits dan n(S) = $total.',
        'Substitute n(A) = $hits and n(S) = $total.',
        'P(A) = $hits/$total',
      );

  const WorkStep.frequency(int hits, int total)
    : this(
        'Masukkan f(A) = $hits dan N = $total.',
        'Substitute f(A) = $hits and N = $total.',
        'P(A) = $hits/$total',
      );

  const WorkStep.reduce(int a, int b, int divisor)
    : this(
        'Bahagikan pengangka dan penyebut dengan $divisor.',
        'Divide the numerator and denominator by $divisor.',
        '($a ÷ $divisor) / ($b ÷ $divisor) = ${a ~/ divisor}/${b ~/ divisor}',
        '\\frac{$a \\div $divisor}{$b \\div $divisor} = \\frac{${a ~/ divisor}}{${b ~/ divisor}}',
      );
}

class Question {
  const Question(
    this.prompt,
    this.choices,
    this.correct,
    this.steps, {
    required this.hint,
  });
  final Copy prompt, hint;
  final List<WorkStep> steps;
  final List<String> choices;
  final int correct;
  String choice(int i, bool en) {
    final parts = choices[i].split('|');
    return en ? parts.last : parts.first;
  }
}

// Choice indices are part of the immutable f2-c13-v1 result format.
const checkpoints = [
  Question(
    (
      'Gambar muncul 18 kali dalam 40 lambungan. Berapakah kebarangkalian eksperimen mendapat gambar?',
      'A coin lands on heads 18 times in 40 tosses. What is the experimental probability of heads?',
    ),
    ['0.18', '0.40', '0.45', '0.50'],
    2,
    [
      WorkStep.experimental,
      WorkStep(
        'Gambar muncul 18 kali dalam 40 lambungan.',
        'There are 18 heads in 40 tosses.',
      ),
      WorkStep.frequency(18, 40),
      WorkStep(
        'Tukar pecahan kepada perpuluhan.',
        'Convert the fraction to a decimal.',
        '18 ÷ 40 = 0.45',
      ),
    ],
    hint: (
      'Letakkan kekerapan gambar di atas bilangan semua lambungan, kemudian lakukan pembahagian.',
      'Put the heads count over all tosses, then divide.',
    ),
  ),
  Question(
    (
      'Sebiji dadu adil dilambung sekali. Berapakah kebarangkalian mendapat nombor yang lebih besar daripada 4?',
      'A fair die is rolled once. What is the probability of rolling a number greater than 4?',
    ),
    ['1/6', '1/3', '1/2', '2/3'],
    1,
    [
      WorkStep.probability,
      WorkStep(
        'Senaraikan semua muka dadu.',
        'List all faces of the die.',
        'S = {1, 2, 3, 4, 5, 6}',
      ),
      WorkStep(
        'Hanya 5 dan 6 melebihi 4. Ada 2 kesudahan yang sesuai.',
        'Only 5 and 6 exceed 4. There are 2 matching outcomes.',
      ),
      WorkStep.ratio(2, 6),
      WorkStep.reduce(2, 6, 2),
    ],
    hint: (
      'Senaraikan semua muka dadu. Tandakan nombor yang melebihi had dalam soalan, kemudian bandingkan bilangannya dengan jumlah muka.',
      'List all the faces of the die. Mark those above the given limit and compare their count with the total number of faces.',
    ),
  ),
  Question(
    (
      'Kebarangkalian peristiwa A berlaku ialah 0.28. Berapakah kebarangkalian peristiwa pelengkapnya (A′)?',
      'The probability of event A is 0.28. What is the probability of its complement (A′)?',
    ),
    ['0.28', '0.82', '0.62', '0.72'],
    3,
    [
      WorkStep.complement,
      WorkStep(
        'Masukkan P(A) = 0.28.',
        'Substitute P(A) = 0.28.',
        'P(A′) = 1 − 0.28',
      ),
      WorkStep(
        'Tulis 1 sebagai 1.00 dan tolak.',
        'Write 1 as 1.00 and subtract.',
        '1.00 − 0.28 = 0.72',
      ),
    ],
    hint: (
      'Lukis satu jalur untuk semua kemungkinan dan tandakan bahagian A. Bahagian yang belum ditandakan mewakili pelengkap.',
      'Draw a whole strip and shade the part representing A. The unshaded part represents its complement.',
    ),
  ),
  Question(
    (
      'Dalam sebuah kotak ada 80 pen. Kebarangkalian memilih pen hitam secara rawak ialah 3/8. Berapa batang pen hitam di dalam kotak?',
      'A box contains 80 pens. The probability of picking a black pen at random is 3/8. How many black pens are there?',
    ),
    ['30', '24', '50', '60'],
    0,
    [
      WorkStep.count,
      WorkStep(
        'Masukkan peluang memilih pen hitam dan jumlah pen.',
        'Substitute the probability of black and the total number of pens.',
        'n(A) = 3/8 × 80',
      ),
      WorkStep(
        'Cari bilangan pen dalam satu bahagian.',
        'Find the number of pens in one group.',
        '80 ÷ 8 = 10',
      ),
      WorkStep(
        'Ambil 3 bahagian untuk mendapatkan bilangan pen hitam.',
        'Count 3 groups to find the number of black pens.',
        '3 × 10 = 30',
      ),
    ],
    hint: (
      'Penyebut menunjukkan bilangan bahagian sama besar. Cari bilangan pen bagi satu bahagian sebelum menggunakan pengangka.',
      'The denominator counts equal groups. Find the number of pens per group before using the numerator.',
    ),
  ),
];
const quiz = [
  Question(
    (
      'Nombor genap muncul 24 kali dalam 60 lambungan dadu. Tentukan kebarangkalian eksperimen mendapat nombor genap.',
      'Even numbers appear 24 times in 60 rolls. Find the experimental probability of an even number.',
    ),
    ['0.24', '0.40', '0.50', '0.60'],
    1,
    [
      WorkStep.experimental,
      WorkStep(
        'Nombor genap muncul 24 kali dalam 60 lambungan.',
        'Even numbers appeared 24 times in 60 rolls.',
      ),
      WorkStep.frequency(24, 60),
      WorkStep(
        'Tukar pecahan kepada perpuluhan.',
        'Convert the fraction to a decimal.',
        '24 ÷ 60 = 0.40',
      ),
    ],
    hint: (
      'Bezakan bilangan kejadian yang diperhatikan dengan bilangan semua cubaan. Gunakan data sebenar untuk membina nisbah.',
      'Distinguish the observed event count from the total trials. Form the ratio using the recorded data.',
    ),
  ),
  Question(
    (
      'Apakah yang cenderung berlaku kepada nisbah gambar apabila syiling adil dilambung berkali-kali?',
      'What tends to happen to the proportion of heads over many tosses of a fair coin?',
    ),
    [
      'Sentiasa meningkat|Always increases',
      'Tepat 0.5 setiap masa|Always equals 0.5',
      'Menghampiri 0.5|Approaches 0.5',
      'Menghampiri 1|Approaches 1',
    ],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Syiling adil mempunyai 2 muka yang sama mungkin muncul.',
        'A fair coin has 2 equally likely sides.',
      ),
      WorkStep(
        'Hanya satu muka menunjukkan gambar.',
        'Only one side shows heads.',
        'P(A) = 1/2',
      ),
      WorkStep(
        'Tukar pecahan kepada perpuluhan.',
        'Convert the fraction to a decimal.',
        '1 ÷ 2 = 0.5',
      ),
      WorkStep(
        'Apabila lambungan bertambah, nisbah gambar cenderung menghampiri 0.5 walaupun masih boleh turun naik.',
        'As the number of tosses grows, the proportion of heads tends towards 0.5 but can still fluctuate.',
      ),
    ],
    hint: (
      'Bayangkan dua muka syiling yang sama mungkin muncul. Bezakan kecenderungan jangka panjang dengan keputusan yang dijamin setiap kali.',
      'Imagine two equally likely faces. Distinguish a long-run tendency from a guaranteed result on every toss.',
    ),
  ),
  Question(
    (
      'Satu syiling dilambung dan satu dadu dilambung. Berapakah bilangan unsur dalam ruang sampel?',
      'A coin is tossed and a die is rolled. How many elements are in the sample space?',
    ),
    ['12', '8', '6', '4'],
    0,
    [
      WorkStep.pairs,
      WorkStep(
        'Masukkan 2 pilihan syiling dan 6 pilihan dadu.',
        'Substitute 2 coin outcomes and 6 die outcomes.',
        'n(S) = 2 × 6',
      ),
      WorkStep(
        'Setiap muka syiling memberi 6 pasangan. Jumlahkan kedua-dua kumpulan.',
        'Each coin face gives 6 pairs. Add the two groups.',
        '6 + 6 = 12',
      ),
    ],
    hint: (
      'Lukis rajah pokok dengan cabang syiling dahulu. Dari setiap cabang, tambahkan semua kemungkinan bagi dadu.',
      'Draw a tree starting with the coin outcomes. From each branch, add every possible die roll.',
    ),
  ),
  Question(
    (
      'Satu nombor dipilih secara rawak daripada 1 hingga 10. Berapakah kebarangkalian mendapat nombor perdana?',
      'One number is chosen at random from 1 to 10. What is the probability of a prime number?',
    ),
    ['1/10', '1/5', '1/2', '2/5'],
    3,
    [
      WorkStep.probability,
      WorkStep(
        'Ada 10 nombor dari 1 hingga 10.',
        'There are 10 numbers from 1 to 10.',
      ),
      WorkStep(
        'Cari nombor yang mempunyai tepat dua faktor positif. Ada 4 nombor perdana.',
        'Find numbers with exactly two positive factors. There are 4 primes.',
        'A = {2, 3, 5, 7}',
      ),
      WorkStep.ratio(4, 10),
      WorkStep.reduce(4, 10, 2),
    ],
    hint: (
      'Nombor perdana mempunyai tepat dua faktor positif yang berbeza. Semak setiap calon dan ringkaskan pecahan yang diperoleh.',
      'A prime has exactly two distinct positive factors. Test each candidate and simplify the resulting fraction.',
    ),
  ),
  Question(
    (
      'Diberi ruang sampel S = {1, 2, 3, 4, 5, 6} dan peristiwa A = {2, 3, 5}. Apakah pelengkap bagi peristiwa A (A′)?',
      'Given the sample space S = {1, 2, 3, 4, 5, 6} and event A = {2, 3, 5}, what is the complement of event A (A′)?',
    ),
    ['{1, 6}', '{1, 4, 6}', '{2, 3, 5}', '{4, 6}'],
    1,
    [
      WorkStep.remaining,
      WorkStep(
        'Mulakan dengan semua unsur ruang sampel.',
        'Start with the entire sample space.',
        'S = {1, 2, 3, 4, 5, 6}',
      ),
      WorkStep(
        'Masukkan unsur A yang perlu dikeluarkan.',
        'Substitute the elements to remove.',
        'A′ = S ∖ {2, 3, 5}',
      ),
      WorkStep(
        'Unsur yang tinggal membentuk pelengkap A.',
        'The remaining elements form the complement of A.',
        'A′ = {1, 4, 6}',
      ),
    ],
    hint: (
      'Salin unsur S dan potong unsur yang juga terdapat dalam A. Semak baki tanpa mengulang unsur.',
      'Copy the elements of S. Cross out the ones also in A. Check what remains without repeating any element.',
    ),
  ),
  Question(
    (
      'Kebarangkalian hujan esok ialah 0.35. Berapakah kebarangkalian esok tidak hujan?',
      'The probability of rain tomorrow is 0.35. What is the probability of no rain tomorrow?',
    ),
    ['0.65', '0.35', '0.75', '0.55'],
    0,
    [
      WorkStep.complement,
      WorkStep(
        'A ialah peristiwa hujan. Masukkan P(A) = 0.35.',
        'A means rain. Substitute P(A) = 0.35.',
        'P(A′) = 1 − 0.35',
      ),
      WorkStep(
        'Tolak untuk mencari peluang tidak hujan.',
        'Subtract to find the chance of no rain.',
        '1.00 − 0.35 = 0.65',
      ),
    ],
    hint: (
      'Hujan dan tidak hujan meliputi semua kemungkinan. Fikirkan cara mencari bahagian yang belum diambil kira.',
      'Rain and no rain cover all possibilities. How can you find the part still unaccounted for?',
    ),
  ),
  Question(
    (
      'Koperasi menjual 36 daripada 48 buku. Jika satu daripada 48 buku asal dipilih secara rawak, berapakah kebarangkalian buku itu belum terjual?',
      'A school shop sold 36 of 48 books. If one of the original 48 books is chosen at random, what is the probability it is unsold?',
    ),
    ['3/4', '1/3', '1/4', '1/2'],
    2,
    [
      WorkStep.probability,
      WorkStep(
        'Tolak buku yang terjual daripada jumlah asal.',
        'Subtract the books sold from the original total.',
        '48 − 36 = 12',
      ),
      WorkStep.ratio(12, 48),
      WorkStep.reduce(12, 48, 12),
    ],
    hint: (
      'Cari baki buku selepas jualan. Pemilihan dibuat daripada koleksi asal, jadi fikirkan jumlah yang betul untuk penyebut.',
      'Find the remaining stock after sales. The draw is from the original collection, so consider the correct denominator.',
    ),
  ),
  Question(
    (
      'Beg mengandungi 6 guli biru dan 4 guli merah. Berapa guli merah perlu ditambah supaya peluang memilih guli merah secara rawak menjadi 1/2?',
      'A bag has 6 blue and 4 red marbles. How many red marbles must be added for a random draw to have a 1/2 chance of red?',
    ),
    ['1', '4', '6', '2'],
    3,
    [
      WorkStep.probability,
      WorkStep(
        'Masukkan pecahan sasaran untuk guli merah.',
        'Substitute the target fraction for red marbles.',
        'n(A) / n(S) = 1/2',
        r"\frac{n(A)}{n(S)}=\frac{1}{2}",
      ),
      WorkStep(
        'Untuk peluang 1/2, bilangan guli merah mesti sama dengan bilangan guli biru, iaitu 6.',
        'For a probability of 1/2, the red count must match the 6 blue marbles.',
      ),
      WorkStep(
        'Sudah ada 4 guli merah. Cari bilangan yang perlu ditambah.',
        'There are already 4 red marbles. Find how many to add.',
        '6 − 4 = 2',
      ),
      WorkStep(
        'Tambah 2 guli merah, kemudian kira jumlah guli baharu.',
        'Add 2 red marbles, then find the new total.',
        '6 + 6 = 12',
      ),
      WorkStep(
        'Semak selepas menambah 2 guli. Kini ada 6 merah daripada 12 guli.',
        'Check after adding 2 marbles. Now 6 of the 12 are red.',
        'P(A) = 6/12 = 1/2',
      ),
    ],
    hint: (
      'Untuk peluang sama rata, bandingkan bilangan kedua-dua warna. Warna manakah yang bilangannya kekal apabila guli merah ditambah?',
      'For equal chances, compare the counts of the two colours. Which colour stays fixed when more red marbles are added?',
    ),
  ),
];

int score(List<int> answers) =>
    answers.indexed.where((a) => quiz[a.$1].correct == a.$2).length;
