import 'enums.dart';

/// iSAQB-style question types.
/// - [single] (A): exactly one correct option.
/// - [multi] (P): pick several options; [Question.correctIndices] holds all
///   correct ones.
/// - [kprim] (K): each option is a statement judged true/false;
///   [Question.statementAnswers] holds the correct verdict per statement.
enum QuestionType { single, multi, kprim }

QuestionType questionTypeFromString(String? value) {
  switch (value) {
    case 'P':
    case 'multi':
      return QuestionType.multi;
    case 'K':
    case 'kprim':
      return QuestionType.kprim;
    default:
      return QuestionType.single;
  }
}

/// A user's answer to one question, in original option order.
/// For single / multi only [selected] is used; for kprim only [verdicts]
/// (statement index -> true/false).
class QuestionAnswer {
  final Set<int> selected;
  final Map<int, bool> verdicts;

  const QuestionAnswer({this.selected = const {}, this.verdicts = const {}});

  bool get isEmpty => selected.isEmpty && verdicts.isEmpty;
}

class Question {
  final String id;
  final String certificationId;
  final String topic;
  final Difficulty difficulty;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String examObjective;

  final QuestionType type;

  /// Correct option indices for [QuestionType.multi].
  final List<int> correctIndices;

  /// Correct true/false verdict per statement for [QuestionType.kprim].
  final List<bool> statementAnswers;

  /// Exam weight (iSAQB questions are worth 1 or 2 points).
  final int points;

  /// Curriculum learning goal, e.g. "LG 01-01".
  final String learningGoal;

  const Question({
    required this.id,
    required this.certificationId,
    required this.topic,
    required this.difficulty,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.examObjective,
    this.type = QuestionType.single,
    this.correctIndices = const [],
    this.statementAnswers = const [],
    this.points = 1,
    this.learningGoal = '',
  });

  bool get isSingle => type == QuestionType.single;

  /// Single-choice check, kept for the existing quiz/feed/battle screens.
  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  /// Number of options the user is expected to pick (P questions).
  int get expectedPicks =>
      type == QuestionType.multi ? correctIndices.length : 1;

  /// Fraction of this question's points earned, 0.0 - 1.0, using the iSAQB
  /// scoring rules:
  /// - A: all or nothing.
  /// - P: +1/n per correct pick, -1/n per wrong pick (n = correct options).
  /// - K: +1/n per correct verdict, -1/n per wrong verdict, unanswered = 0
  ///   (n = statements).
  /// The result never goes below 0.
  double score(QuestionAnswer answer) {
    switch (type) {
      case QuestionType.single:
        return answer.selected.length == 1 &&
                answer.selected.first == correctIndex
            ? 1
            : 0;
      case QuestionType.multi:
        final n = correctIndices.length;
        if (n == 0) return 0;
        var hits = 0;
        var misses = 0;
        for (final i in answer.selected) {
          if (correctIndices.contains(i)) {
            hits++;
          } else {
            misses++;
          }
        }
        return _clamp((hits - misses) / n);
      case QuestionType.kprim:
        final n = statementAnswers.length;
        if (n == 0) return 0;
        var right = 0;
        var wrong = 0;
        answer.verdicts.forEach((i, v) {
          if (i < 0 || i >= n) return;
          if (statementAnswers[i] == v) {
            right++;
          } else {
            wrong++;
          }
        });
        return _clamp((right - wrong) / n);
    }
  }

  /// True only when the answer earns the full points.
  bool isFullyCorrect(QuestionAnswer answer) => score(answer) >= 0.9999;

  /// Whether option [i] belongs to the correct answer
  /// (for K: whether statement [i] is true).
  bool isCorrectOption(int i) {
    switch (type) {
      case QuestionType.single:
        return i == correctIndex;
      case QuestionType.multi:
        return correctIndices.contains(i);
      case QuestionType.kprim:
        return i < statementAnswers.length && statementAnswers[i];
    }
  }

  static double _clamp(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      certificationId: json['certificationId'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      difficulty: difficultyFromString(json['difficulty'] as String?),
      question: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      examObjective: json['examObjective'] as String? ?? '',
      type: questionTypeFromString(json['type'] as String?),
      correctIndices: (json['correctIndices'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      statementAnswers: (json['statementAnswers'] as List<dynamic>? ?? [])
          .map((e) => e as bool)
          .toList(),
      points: (json['points'] as num?)?.toInt() ?? 1,
      learningGoal: json['learningGoal'] as String? ?? '',
    );
  }
}
