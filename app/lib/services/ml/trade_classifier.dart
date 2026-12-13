import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;

import '../../models/job_tag.dart';

/// What [TradeClassifier] made of a sentence.
class TradeGuess {
  const TradeGuess(this.label, this.score);

  /// One of [TradeClassifier.classes]: a [JobTag.id],
  /// [TradeClassifier.appHelp] or [TradeClassifier.offTopic].
  final String label;

  /// The winning class's score. Higher is surer; it is not a probability.
  final double score;

  bool get isOffTopic => label == TradeClassifier.offTopic;
  bool get isAppHelp => label == TradeClassifier.appHelp;

  /// The trade, when the sentence is a request for one.
  JobTag? get tag => JobTag.values.where((tag) => tag.id == label).firstOrNull;
}

/// The trade classifier trained in `ml/trade_classifier` (report, Section
/// 4.3), run on the phone.
///
/// It reads a request in English, Urdu or Roman Urdu and gives one of 21
/// classes: the 19 trades, `app_help` and `off_topic`. Those are the only
/// answers it can give, so it cannot answer a general question — only say
/// that it is one. The assistant uses it to refuse an off-topic question
/// before anything is searched or sent; the job form uses it to suggest a
/// trade.
///
/// The model is a linear SVM over TF-IDF letter groups, so running it is
/// plain arithmetic: the same steps scikit-learn takes, written out here.
/// `test/trade_classifier_test.dart` checks every sentence of the dataset
/// gets the class scikit-learn gives it.
class TradeClassifier {
  TradeClassifier._({
    required this.classes,
    required this._low,
    required this._high,
    required this._index,
    required this._idf,
    required this._coef,
    required this._intercept,
  });

  /// Reads the model as `ml/trade_classifier/export_for_app.py` wrote it.
  factory TradeClassifier.fromJson(Map<String, Object?> json) {
    final vocabulary = (json['vocabulary']! as List).cast<String>();
    final range = (json['ngram_range']! as List).cast<int>();
    Float64List numbers(Object? list) => Float64List.fromList([
      for (final value in list! as List) (value as num).toDouble(),
    ]);
    return TradeClassifier._(
      classes: List.unmodifiable((json['classes']! as List).cast<String>()),
      low: range[0],
      high: range[1],
      index: {for (var i = 0; i < vocabulary.length; i++) vocabulary[i]: i},
      idf: numbers(json['idf']),
      coef: [for (final row in json['coef']! as List) numbers(row)],
      intercept: numbers(json['intercept']),
    );
  }

  static const asset = 'assets/ml/trade_classifier.json';
  static const offTopic = 'off_topic';
  static const appHelp = 'app_help';

  static Future<TradeClassifier>? _loading;

  /// The bundled model, read once and kept. Read when first needed rather
  /// than at start-up: it is 2.6 MB of JSON, and only two screens use it.
  ///
  /// Not `rootBundle.loadString`, for the reason in `SeedLoader._readJson`:
  /// it decodes large files on another isolate, which never finishes inside
  /// a widget test.
  static Future<TradeClassifier> load() =>
      _loading ??= _read().catchError((Object error) {
        _loading = null; // a later call may try again
        throw error;
      });

  /// Forgets the model read so far. A future answers in the zone it was
  /// made in, and each widget test runs in a zone of its own: one kept from
  /// an earlier test would never answer in the next.
  @visibleForTesting
  static void forget() => _loading = null;

  static Future<TradeClassifier> _read() async {
    final bytes = await rootBundle.load(asset);
    final text = utf8.decode(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
    return TradeClassifier.fromJson(jsonDecode(text) as Map<String, Object?>);
  }

  final List<String> classes;
  final int _low;
  final int _high;
  final Map<String, int> _index;
  final Float64List _idf;
  final List<Float64List> _coef;
  final Float64List _intercept;

  /// Python's `\w` is any letter or digit in any script, and `_`; Dart's is
  /// ASCII only, hence the properties.
  static final _punctuation = RegExp(r'[^\p{L}\p{N}_\s]', unicode: true);
  static final _spaces = RegExp(r'\s+', unicode: true);

  /// Lower case, punctuation removed, single spaces — `normalise()` in
  /// `ml/trade_classifier/build_dataset.py`, which the model was trained on.
  static String normalise(String text) => text
      .toLowerCase()
      .replaceAll(_punctuation, ' ')
      .replaceAll(_spaces, ' ')
      .trim();

  /// scikit-learn's `char_wb` letter groups: every run of [low] to [high]
  /// letters inside each word, the word padded with a space on each side. A
  /// word shorter than a group is counted once, whole.
  ///
  /// By code point, as Python counts, not by UTF-16 unit.
  static List<String> letterGroups(String text, int low, int high) {
    final groups = <String>[];
    for (final word in text.split(' ')) {
      if (word.isEmpty) continue;
      final w = [32, ...word.runes, 32];
      for (var n = low; n <= high; n++) {
        var offset = 0;
        groups.add(String.fromCharCodes(w, 0, math.min(n, w.length)));
        while (offset + n < w.length) {
          offset++;
          groups.add(String.fromCharCodes(w, offset, offset + n));
        }
        if (offset == 0) break;
      }
    }
    return groups;
  }

  /// One score per class, in the order of [classes].
  List<double> scores(String text) {
    final counts = <int, int>{};
    for (final group in letterGroups(normalise(text), _low, _high)) {
      final i = _index[group];
      if (i != null) counts[i] = (counts[i] ?? 0) + 1;
    }
    // Sublinear TF times IDF, then scaled to length 1.
    final x = {
      for (final entry in counts.entries)
        entry.key: (1 + math.log(entry.value)) * _idf[entry.key],
    };
    final norm = math.sqrt(x.values.fold(0.0, (sum, v) => sum + v * v));
    return [
      for (var c = 0; c < classes.length; c++)
        x.entries.fold(
              0.0,
              (sum, e) =>
                  sum + _coef[c][e.key] * (norm == 0 ? 0 : e.value / norm),
            ) +
            _intercept[c],
    ];
  }

  /// The class with the highest score, or null when nothing in [text] is
  /// a letter group the model knows — an empty or meaningless input, which
  /// is no evidence either way.
  TradeGuess? classify(String text) {
    final normal = normalise(text);
    if (normal.isEmpty ||
        !letterGroups(normal, _low, _high).any(_index.containsKey)) {
      return null;
    }
    final s = scores(text);
    var best = 0;
    for (var c = 1; c < s.length; c++) {
      if (s[c] > s[best]) best = c;
    }
    return TradeGuess(classes[best], s[best]);
  }
}
