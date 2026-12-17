/// Match a topic locally without transmitting the prompt. Use the longest
/// matching phrase so, for example, "solar eclipse" wins over "sun".
class StudyTopic {
  const StudyTopic(this.ms, this.en, {this.aliases = const [], this.note});
  final String ms, en;
  final List<String> aliases;
  final (String, String)? note;
  bool get chapter => ms == 'Kebarangkalian';
  String? explanation(bool english) => english ? note?.$2 : note?.$1;

  static String _clean(String text) =>
      text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();
  static final _terms = {
    for (final topic in topics)
      for (final key in [topic.ms, topic.en, ...topic.aliases]) ...{
        _clean(key): topic,
        if (key.contains(' (')) _clean(key.split(' (').first): topic,
      },
  };

  static StudyTopic? match(String prompt) {
    final words = ' ${_clean(prompt)} ';
    StudyTopic? best;
    var length = 0;
    for (final term in _terms.entries) {
      // A subject or request for a language is less specific than a concept.
      final score =
          const {
            'Matematik',
            'Bahasa Melayu',
            'Malaysia',
          }.contains(term.value.ms)
          ? 1
          : term.key.length;
      if (score > length && words.contains(' ${term.key} ')) {
        best = term.value;
        length = score;
      }
    }
    return best;
  }

  static const topics = [
    StudyTopic(
      'Kebarangkalian',
      'Probability',
      aliases: [
        'ruang sampel',
        'sample space',
        'kebarangkalian teori',
        'kebarangkalian eksperimen',
        'pelengkap',
        'complementary event',
      ],
    ),
    StudyTopic(
      'Teorem Pythagoras',
      'Pythagorean theorem',
      aliases: ['pythagoras', 'pitagoras', 'pythagorean'],
      note: (
        'Dalam segi tiga bersudut tegak, a² + b² = c². Sisi c ialah hipotenus, iaitu sisi yang bertentangan dengan sudut tegak.\n\nJika a = 3 cm dan b = 4 cm, maka c = √(9 + 16) = 5 cm.',
        'In a right triangle, a² + b² = c². Side c is the hypotenuse, opposite the right angle.\n\nIf a = 3 cm and b = 4 cm, then c = √(9 + 16) = 5 cm.',
      ),
    ),
    StudyTopic(
      'Algebra',
      'Algebra',
      aliases: ['aljabar'],
      note: (
        'Dalam algebra, huruf boleh mewakili nombor. Untuk menyelesaikan 2x + 3 = 11, tolak 3 pada kedua-dua belah. Kita dapat 2x = 8. Bahagikan kedua-dua belah dengan 2, jadi x = 4.',
        'In algebra, letters can represent numbers. To solve 2x + 3 = 11, subtract 3 from both sides to get 2x = 8. Divide both sides by 2, so x = 4.',
      ),
    ),
    StudyTopic(
      'Pecahan',
      'Fraction (mathematics)',
      aliases: ['fractions'],
      note: (
        'Dalam 3/4, penyebut 4 menunjukkan empat bahagian sama besar. Pengangka 3 menunjukkan tiga bahagian yang diambil. Nilainya ialah 0.75 atau 75%.',
        'In 3/4, the denominator 4 tells us there are four equal parts. The numerator 3 tells us we take three of them. That is 0.75 or 75%.',
      ),
    ),
    StudyTopic(
      'Peratusan',
      'Percentage',
      aliases: ['peratus', 'percent'],
      note: (
        'Peratus bermaksud daripada setiap 100. Untuk mencari 15% daripada 80, kira 15/100 × 80 = 12.',
        'Percent means out of 100. To find 15% of 80, calculate 15/100 × 80 = 12.',
      ),
    ),
    StudyTopic(
      'Nombor perdana',
      'Prime number',
      aliases: ['prime numbers'],
      note: (
        'Nombor perdana mempunyai tepat dua faktor positif, iaitu 1 dan nombor itu sendiri. Contohnya 2, 3, 5 dan 7. Nombor 1 hanya ada satu faktor positif.',
        'A prime number has exactly two positive factors, 1 and itself. For example, 2, 3, 5 and 7 are prime. The number 1 has only one positive factor.',
      ),
    ),
    StudyTopic(
      'Bulatan',
      'Circle',
      note: (
        'Bagi bulatan berjejari r, luas ialah πr² dan lilitan ialah 2πr. Jika jejari 3 cm, luas ialah 9π cm² dan lilitan ialah 6π cm.',
        'For a circle of radius r, the area is πr² and the circumference is 2πr. For a radius of 3 cm, the area is 9π cm² and the circumference is 6π cm.',
      ),
    ),
    StudyTopic(
      'Segi tiga',
      'Triangle',
      aliases: ['segitiga'],
      note: (
        'Luas segi tiga ialah ½ × tapak × tinggi serenjang. Untuk tapak 8 cm dan tinggi 5 cm, luas ialah ½ × 8 × 5 = 20 cm².',
        'The area of a triangle is ½ × base × perpendicular height. For a base of 8 cm and a height of 5 cm, the area is ½ × 8 × 5 = 20 cm².',
      ),
    ),
    StudyTopic(
      'Persamaan linear',
      'Linear equation',
      aliases: ['linear equations'],
      note: (
        'Contoh persamaan linear ialah 3x − 5 = 10. Tambah 5 pada kedua-dua belah untuk dapatkan 3x = 15. Bahagi dengan 3, maka x = 5.',
        'One linear equation is 3x − 5 = 10. Add 5 to both sides to get 3x = 15. Divide by 3 to get x = 5.',
      ),
    ),
    StudyTopic(
      'Purata',
      'Arithmetic mean',
      aliases: ['average', 'min aritmetik'],
      note: (
        'Jumlahkan semua nilai dan bahagikan dengan bilangan nilai. Purata bagi 4, 6 dan 8 ialah (4 + 6 + 8) ÷ 3 = 6.',
        'Add all the values and divide by the count. The mean of 4, 6 and 8 is (4 + 6 + 8) ÷ 3 = 6.',
      ),
    ),
    StudyTopic(
      'Nisbah',
      'Ratio',
      note: (
        'Nisbah membandingkan dua kuantiti. Jika ada 6 guli merah dan 9 guli biru, bahagi kedua-duanya dengan 3 untuk mendapat nisbah 2 ∶ 3.',
        'A ratio compares quantities. For 6 red and 9 blue marbles, divide both counts by 3 to simplify 6 ∶ 9 to 2 ∶ 3.',
      ),
    ),
    StudyTopic(
      'Fotosintesis',
      'Photosynthesis',
      note: (
        'Tumbuhan hijau menggunakan tenaga cahaya untuk menghasilkan gula daripada air dan karbon dioksida. Oksigen dibebaskan. Klorofil pada daun membantu menyerap cahaya.',
        'Green plants use light energy to make sugar from water and carbon dioxide. Oxygen is released. Chlorophyll in the leaves helps absorb light.',
      ),
    ),
    StudyTopic(
      'Graviti',
      'Gravity',
      aliases: ['gravitation'],
      note: (
        'Graviti ialah tarikan antara objek yang mempunyai jisim. Apabila bola dilepaskan, tarikan graviti Bumi menyebabkan bola memecut ke arah tanah.',
        'Gravity is the attraction between objects with mass. When you release a ball, Earth’s gravity accelerates it towards the ground.',
      ),
    ),
    StudyTopic(
      'Sistem Suria',
      'Solar System',
      aliases: ['sistem solar'],
      note: (
        'Lapan planet mengorbit Matahari. Mengikut urutan dari Matahari, planet-planet itu ialah Utarid, Zuhrah, Bumi, Marikh, Musytari, Zuhal, Uranus dan Neptun.',
        'Eight planets orbit the Sun. In order from the Sun, they are Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus and Neptune.',
      ),
    ),
    StudyTopic(
      'Kitaran air',
      'Water cycle',
      note: (
        'Air menyejat, kemudian wap air menyejuk dan memeluwap menjadi titisan di awan. Air turun sebagai hujan dan mengalir semula ke sungai dan laut.',
        'Water evaporates, then water vapour cools and condenses into droplets in clouds. Rain falls and water flows back into rivers and the sea.',
      ),
    ),
    StudyTopic('Geometri', 'Geometry'),
    StudyTopic('Sudut', 'Angle'),
    StudyTopic('Poligon', 'Polygon'),
    StudyTopic('Segi empat sama', 'Square (geometry)'),
    StudyTopic('Segi empat tepat', 'Rectangle'),
    StudyTopic('Trigonometri', 'Trigonometry'),
    StudyTopic('Statistik', 'Statistics'),
    StudyTopic('Median', 'Median'),
    StudyTopic('Sisihan piawai', 'Standard deviation'),
    StudyTopic('Punca kuasa dua', 'Square root'),
    StudyTopic('Nombor bulat', 'Whole number'),
    StudyTopic('Integer', 'Integer'),
    StudyTopic('Perpuluhan', 'Decimal'),
    StudyTopic('Nombor nisbah', 'Rational number'),
    StudyTopic(
      'Kecerunan',
      'Slope',
      aliases: [
        'perubahan y bahagi perubahan x',
        'perubahan y dibahagi perubahan x',
        'perubahan y per perubahan x',
        'perubahan y perubahan x',
        'change in y over change in x',
        'rise over run',
        'gradient of a straight line',
      ],
    ),
    StudyTopic('Persamaan kuadratik', 'Quadratic equation'),
    StudyTopic('Kalkulus', 'Calculus'),
    StudyTopic('Logaritma', 'Logarithm'),
    StudyTopic('Teori set', 'Set theory'),
    StudyTopic(
      'Jujukan Fibonacci',
      'Fibonacci sequence',
      aliases: ['fibonacci'],
    ),
    StudyTopic('Matematik', 'Mathematics', aliases: ['maths']),
    StudyTopic('Gerhana matahari', 'Solar eclipse'),
    StudyTopic('Gerhana bulan', 'Lunar eclipse'),
    StudyTopic('Matahari', 'Sun'),
    StudyTopic('Bumi', 'Earth'),
    StudyTopic('Marikh', 'Mars'),
    StudyTopic('Galaksi', 'Galaxy'),
    StudyTopic('Bima Sakti', 'Milky Way'),
    StudyTopic('Lohong hitam', 'Black hole'),
    StudyTopic('Atom', 'Atom'),
    StudyTopic('Molekul', 'Molecule'),
    StudyTopic('Unsur kimia', 'Chemical element'),
    StudyTopic('Jadual berkala', 'Periodic table'),
    StudyTopic('Oksigen', 'Oxygen'),
    StudyTopic('Karbon dioksida', 'Carbon dioxide'),
    StudyTopic('Elektrik', 'Electricity'),
    StudyTopic('Tenaga boleh baharu', 'Renewable energy'),
    StudyTopic('Tenaga kinetik', 'Kinetic energy'),
    StudyTopic('Tenaga suria', 'Solar energy'),
    StudyTopic('Ketumpatan', 'Density'),
    StudyTopic('Halaju', 'Velocity'),
    StudyTopic('Pecutan', 'Acceleration'),
    StudyTopic('Geseran', 'Friction'),
    StudyTopic(
      'Hukum gerakan Newton',
      "Newton's laws of motion",
      aliases: ['hukum newton', 'newton laws'],
    ),
    StudyTopic('Pelangi', 'Rainbow'),
    StudyTopic('Cahaya', 'Light'),
    StudyTopic('Gelombang bunyi', 'Sound'),
    StudyTopic('Pemanasan global', 'Global warming'),
    StudyTopic('Perubahan iklim', 'Climate change'),
    StudyTopic('Gempa bumi', 'Earthquake'),
    StudyTopic('Gunung berapi', 'Volcano'),
    StudyTopic('Ekosistem', 'Ecosystem'),
    StudyTopic('Rantai makanan', 'Food chain'),
    StudyTopic('Biodiversiti', 'Biodiversity'),
    StudyTopic('Klorofil', 'Chlorophyll'),
    StudyTopic(
      'Sel (biologi)',
      'Cell (biology)',
      aliases: ['sel haiwan', 'sel tumbuhan'],
    ),
    StudyTopic('Respirasi sel', 'Cellular respiration'),
    StudyTopic('Sistem pencernaan', 'Digestive system'),
    StudyTopic('Sistem pernafasan', 'Respiratory system'),
    StudyTopic('DNA', 'DNA'),
    StudyTopic(
      'Kecerdasan buatan',
      'Artificial intelligence',
      aliases: ['ai', 'kecerdasan artifisial'],
    ),
    StudyTopic('Algoritma', 'Algorithm'),
    StudyTopic('Internet', 'Internet'),
    StudyTopic('Komputer', 'Computer'),
    StudyTopic('Bahasa Melayu', 'Malay language'),
    StudyTopic('Peribahasa', 'Proverb'),
    StudyTopic('Kata nama', 'Noun'),
    StudyTopic('Kata kerja', 'Verb'),
    StudyTopic('Kata adjektif', 'Adjective'),
    StudyTopic('Pantun', 'Pantun'),
    StudyTopic('Sejarah Malaysia', 'History of Malaysia'),
    StudyTopic('Kesultanan Melayu Melaka', 'Malacca Sultanate'),
    StudyTopic('Gunung Kinabalu', 'Mount Kinabalu'),
    StudyTopic('Kuala Lumpur', 'Kuala Lumpur'),
    StudyTopic('Malaysia', 'Malaysia'),
  ];
}
