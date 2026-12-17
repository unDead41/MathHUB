import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'study_topics.dart';

part 'study_ai_weights.g.dart';

/// A learned topic router. It can select only a known lesson, never generate
/// an unchecked fact, open a URL or take an action on a student's behalf.
abstract final class StudyAI {
  static final _tokens = _vocabulary
      .split('|')
      .asMap()
      .map((i, w) => MapEntry(w, i));
  static final _names = _labels.split('|');
  static final _first = Int8List.sublistView(base64Decode(_inputs));
  static final _second = Int8List.sublistView(base64Decode(_outputs));

  static StudyTopic? predict(String text) {
    if (text.length > 500) return null;
    final ids = <int>{
      for (final word in text.toLowerCase().split(RegExp('[^a-z]+')))
        if (_tokens[word] case final int id) id,
    };
    if (ids.length < 2 || ids.length > 24) return null;
    final scores = Float64List(_names.length);
    final scale = _inputScale / math.sqrt(ids.length);
    for (var i = 0; i < _hidden; i++) {
      var sum = 0;
      for (final id in ids) {
        sum += _first[id * _hidden + i];
      }
      final activation = 2 / (1 + math.exp(-2 * scale * sum)) - 1;
      for (var j = 0; j < scores.length; j++) {
        scores[j] += activation * _second[i * scores.length + j] * _outputScale;
      }
    }
    var top = 0;
    for (var j = 1; j < scores.length; j++) {
      if (scores[j] > scores[top]) top = j;
    }
    final total = scores.fold<double>(
      0,
      (v, s) => v + math.exp(s - scores[top]),
    );
    // An uncertain match is less useful than asking for a more precise topic.
    if (1 / total < .70) return null;
    return StudyTopic.topics.where((t) => t.ms == _names[top]).firstOrNull;
  }
}
