part of 'records.dart';

class StudentProfile {
  StudentProfile({
    required String displayName,
    required this.schoolForm,
    required this.avatar,
  }) : displayName = displayName.trim() {
    if (!validName(this.displayName) ||
        schoolForm < 1 ||
        schoolForm > 5 ||
        avatar < 0 ||
        avatar >= 6) {
      throw const FormatException('Invalid student profile');
    }
  }
  final String displayName;
  final int schoolForm, avatar;

  static bool validName(String value) =>
      value.trim().isNotEmpty &&
      value.trim().runes.length <= 32 &&
      !RegExp(r'[\x00-\x1F\x7F-\x9F]').hasMatch(value);

  factory StudentProfile.fromJson(Map<String, dynamic> row) => StudentProfile(
    displayName: row['display_name'] as String,
    schoolForm: row['school_form'] as int,
    avatar: row['avatar'] as int,
  );
  Map<String, dynamic> toJson() => {
    'display_name': displayName,
    'school_form': schoolForm,
    'avatar': avatar,
  };
}

class PracticeAnswer {
  PracticeAnswer(this.question, this.choice) {
    if (question < 0 || question >= 24 || choice < 0 || choice > 3) {
      throw const FormatException('Invalid practice answer');
    }
  }
  final int question, choice;
  factory PracticeAnswer.fromJson(Map<String, dynamic> row) =>
      PracticeAnswer(row['question_id'] as int, row['choice'] as int);
  Map<String, int> toJson() => {'question_id': question, 'choice': choice};
}

enum AnswerSource { all, quizOnly, practiceOnly }

class Accuracy {
  int correct = 0, total = 0;
  int get errors => total - correct;
  double? get rate => total == 0 ? null : correct / total;
  double? get errorRate => total == 0 ? null : errors / total;
  void _record(bool right) {
    total++;
    if (right) correct++;
  }
}

// Course f2-c13-v1: one primary skill per question. A retry counts once,
// even when the question also draws on other skills.
enum StudySkill {
  frequency(
    0,
    ('Kekerapan dan nisbah', 'Frequency and ratios'),
    (
      'Cari jumlah cubaan dahulu. Bahagikan kekerapan peristiwa dengan jumlah itu.',
      'Find the total number of trials first. Divide the event count by that total.',
    ),
  ),
  combining(
    0,
    ('Gabungan cubaan', 'Combining trials'),
    (
      'Tambah kekerapan dan jumlah cubaan secara berasingan sebelum membahagi.',
      'Add the event counts and trial counts separately before dividing.',
    ),
  ),
  changingTrials(
    0,
    ('Cubaan tambahan', 'Additional trials'),
    (
      'Tambah cubaan baharu pada jumlah asal dan kemas kini bilangan kejayaan sebelum menyemak nisbah.',
      'Add new trials to the original total and update the number of successes before checking the ratio.',
    ),
  ),
  sampleSize(
    0,
    ('Kesan saiz sampel', 'Sample size'),
    (
      'Bandingkan nisbah selepas 25 dan 100 lambungan dalam Simulasi.',
      'Compare the ratios after 25 and 100 tosses in Simulation.',
    ),
  ),
  sampleSpace(
    1,
    ('Ruang sampel', 'Sample space'),
    (
      'Senaraikan semua kesudahan. Untuk dua percubaan, gunakan gambar rajah pokok.',
      'List all possible outcomes. For two trials, use a tree diagram.',
    ),
  ),
  favourable(
    1,
    ('Kesudahan yang memenuhi syarat', 'Favourable outcomes'),
    (
      'Tandakan nombor yang memenuhi syarat. Bahagikan bilangannya dengan jumlah kesudahan.',
      'Mark the numbers that match the condition. Divide their count by the total number of outcomes.',
    ),
  ),
  overlap(
    1,
    ('Pertindihan peristiwa', 'Overlapping events'),
    (
      'Bina dua senarai. Kira nombor yang muncul dalam kedua-duanya sekali sahaja.',
      'Make two lists. Count numbers that appear in both lists only once.',
    ),
  ),
  complementSet(
    2,
    ('Unsur pelengkap', 'Complement sets'),
    (
      'Potong unsur peristiwa A daripada ruang sampel. Unsur yang tinggal membentuk pelengkap A.',
      'Cross out the members of event A from the sample space. The remaining members form its complement.',
    ),
  ),
  complement(
    2,
    ('Kebarangkalian pelengkap', 'Complement probability'),
    (
      'Cari peristiwa yang bertentangan. Tolak kebarangkaliannya daripada 1.',
      'Identify the opposite event. Subtract its probability from 1.',
    ),
  ),
  exclusions(
    2,
    ('Pengecualian dua syarat', 'Excluding two conditions'),
    (
      'Potong nombor yang memenuhi salah satu syarat. Kira nombor yang tinggal.',
      'Cross out any number that meets either condition. Count the remaining numbers.',
    ),
  ),
  selection(
    3,
    ('Pemilihan rawak', 'Random selection'),
    (
      'Kira semua objek yang boleh dipilih, kemudian asingkan objek yang diminta.',
      'Count all the objects that can be chosen, then separate the ones you need.',
    ),
  ),
  quantities(
    3,
    ('Mencari bilangan objek', 'Finding quantities'),
    (
      'Tulis hubungan antara bilangan objek, jumlah dan kebarangkalian. Kenal pasti nilai yang belum diketahui.',
      'Write the relationship between the favourable count, total and probability. Identify the missing value.',
    ),
  ),
  changing(
    3,
    ('Perubahan nisbah', 'Changing ratios'),
    (
      'Apabila objek ditambah atau dikeluarkan, semak semula pengangka dan penyebut.',
      'When objects are added or removed, check both the numerator and denominator.',
    ),
  );

  const StudySkill(this.unit, this.label, this.tip);
  final int unit;
  final Copy label, tip;

  static const practiceSkills = [
    frequency,
    frequency,
    frequency,
    combining,
    combining,
    changingTrials,
    sampleSpace,
    favourable,
    sampleSpace,
    favourable,
    sampleSpace,
    overlap,
    complement,
    complementSet,
    complement,
    complement,
    complement,
    exclusions,
    selection,
    selection,
    quantities,
    quantities,
    changing,
    selection,
  ];
  static const quizSkills = [
    frequency,
    sampleSize,
    sampleSpace,
    favourable,
    complementSet,
    complement,
    selection,
    changing,
  ];
}

class QuestionStats extends Accuracy {
  QuestionStats(this.question, this.index, this.isQuiz);
  final Question question;
  final int index;
  final bool isQuiz;
  final picks = List.filled(4, 0);
  StudySkill get skill =>
      (isQuiz ? StudySkill.quizSkills : StudySkill.practiceSkills)[index];
}

class SkillStats extends Accuracy {
  SkillStats(this.skill);
  final StudySkill skill;
  final questions = <QuestionStats>[];
}

class StudyReport {
  final overall = Accuracy();
  final byUnit = List.generate(4, (_) => Accuracy());
  final byLevel = List.generate(3, (_) => Accuracy());
  final Set<int> questionsTried = {};
  final bySkill = {
    for (final skill in StudySkill.values) skill: SkillStats(skill),
  };
  final int quizzes;

  StudyReport(
    Activity activity,
    List<Question> questions, {
    AnswerSource source = AnswerSource.all,
  }) : quizzes = activity.attempts.length {
    final items = <(bool, int), QuestionStats>{};
    void record(bool isQuiz, int index, int choice) {
      final item = items.putIfAbsent((isQuiz, index), () {
        final entry = QuestionStats(
          (isQuiz ? quiz : questions)[index],
          index,
          isQuiz,
        );
        bySkill[entry.skill]!.questions.add(entry);
        return entry;
      });
      final right = item.question.correct == choice;
      item.picks[choice]++;
      item._record(right);
      bySkill[item.skill]!._record(right);
      byUnit[item.skill.unit]._record(right);
      overall._record(right);
      if (!isQuiz) {
        questionsTried.add(index);
        byLevel[(index % 6) ~/ 2]._record(right);
      }
    }

    // Course f2-c13-v1 has two ordered quiz questions per module and
    // six practice questions per module, grouped into three difficulty pairs.
    if (source != AnswerSource.practiceOnly) {
      for (final attempt in activity.attempts) {
        for (final (index, choice) in attempt.indexed) {
          record(true, index, choice);
        }
      }
    }
    if (source != AnswerSource.quizOnly) {
      for (final answer in activity.practice.values) {
        record(false, answer.question, answer.choice);
      }
    }
  }

  List<SkillStats> mistakes({bool byRate = false}) {
    final rows = bySkill.values.where((s) => s.errors > 0).toList();
    rows.sort((a, b) {
      final count = b.errors.compareTo(a.errors);
      final rate = b.errorRate!.compareTo(a.errorRate!);
      if (byRate && rate != 0) return rate;
      if (count != 0) return count;
      if (rate != 0) return rate;
      return a.skill.index.compareTo(b.skill.index);
    });
    return rows;
  }

  // Never label an unattempted module as weak. Break ties by mistake count.
  int? get reviewUnit {
    int? selected;
    for (final (i, entry) in byUnit.indexed) {
      if (entry.errors == 0) continue;
      if (selected == null ||
          entry.rate! < byUnit[selected].rate! ||
          (entry.rate == byUnit[selected].rate &&
              entry.errors > byUnit[selected].errors)) {
        selected = i;
      }
    }
    return selected;
  }
}

extension _LearnerSync on LearningStore {
  Future<void> _uploadLearner(
    SupabaseClient db,
    String id,
    Activity current,
    bool Function() active,
  ) async {
    final value = profile;
    if (_profilePending && value != null && active()) {
      await db
          .from('mathhub_profiles')
          .upsert({
            'learner_id': id,
            ...value.toJson(),
          }, onConflict: 'learner_id')
          .timeout(const Duration(seconds: 12));
      if (!active()) return;
      if (identical(value, profile)) {
        _profilePending = false;
        _cacheProfile();
      }
    }
    while (current.pendingPractice.isNotEmpty && active()) {
      final batch = current.pendingPractice.take(50).toList();
      await db
          .from('mathhub_practice')
          .upsert(
            [
              for (final key in batch)
                {
                  'learner_id': id,
                  'course': course,
                  'attempt_id': key,
                  ...current.practice[key]!.toJson(),
                },
            ],
            onConflict: 'learner_id,course,attempt_id',
            ignoreDuplicates: true,
          )
          .timeout(const Duration(seconds: 12));
      if (!active()) return;
      current.pendingPractice.removeAll(batch);
      _save();
    }
  }

  Future<void> _readLearner(
    SupabaseClient db,
    String id,
    Activity current,
    bool Function() active,
  ) async {
    final profiles = await db
        .from('mathhub_profiles')
        .select('display_name,school_form,avatar')
        .eq('learner_id', id)
        .limit(1)
        .timeout(const Duration(seconds: 12));
    if (!active()) return;
    if (!_profilePending && profiles.isNotEmpty) {
      _profile = StudentProfile.fromJson(profiles.single);
      _cacheProfile();
    }
    for (int i = 0; active(); i += 500) {
      final rows = await db
          .from('mathhub_practice')
          .select('attempt_id,question_id,choice')
          .eq('learner_id', id)
          .eq('course', course)
          .order('attempt_id')
          .range(i, i + 499)
          .timeout(const Duration(seconds: 12));
      if (!active()) return;
      for (final row in rows) {
        current.practice[row['attempt_id'] as String] = PracticeAnswer.fromJson(
          row,
        );
      }
      if (rows.length < 500) break;
    }
  }
}
