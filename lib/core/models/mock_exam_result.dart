/// Saved Mock Exam result (PRD §12, §32 mockExams). [topicBreakdown] maps a
/// topic to its accuracy (0.0 - 1.0) for the post-exam weak-topic report.
class MockExamResult {
  final String examId;
  final int score; // correct answers
  final int totalQuestions;
  final String startedAt;
  final String finishedAt;
  final Map<String, double> topicBreakdown;

  /// Weighted points earned / available (iSAQB-style partial credit).
  /// When [maxPoints] is 0 (older results), [accuracy] falls back to
  /// [score] / [totalQuestions].
  final double earnedPoints;
  final double maxPoints;

  /// Share of points needed to pass (CPSA-F: 0.6, AZ-900 default: 0.7).
  final double passThreshold;

  const MockExamResult({
    required this.examId,
    required this.score,
    required this.totalQuestions,
    required this.startedAt,
    required this.finishedAt,
    required this.topicBreakdown,
    this.earnedPoints = 0,
    this.maxPoints = 0,
    this.passThreshold = 0.7,
  });

  double get accuracy {
    if (maxPoints > 0) return earnedPoints / maxPoints;
    return totalQuestions == 0 ? 0 : score / totalQuestions;
  }

  bool get passed => accuracy >= passThreshold;

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'score': score,
        'totalQuestions': totalQuestions,
        'startedAt': startedAt,
        'finishedAt': finishedAt,
        'topicBreakdown': topicBreakdown,
        'earnedPoints': earnedPoints,
        'maxPoints': maxPoints,
        'passThreshold': passThreshold,
      };

  factory MockExamResult.fromJson(Map<String, dynamic> json) => MockExamResult(
        examId: json['examId'] as String,
        score: (json['score'] as num?)?.toInt() ?? 0,
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
        startedAt: json['startedAt'] as String? ?? '',
        finishedAt: json['finishedAt'] as String? ?? '',
        topicBreakdown:
            (json['topicBreakdown'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as num).toDouble()),
        ),
        earnedPoints: (json['earnedPoints'] as num?)?.toDouble() ?? 0,
        maxPoints: (json['maxPoints'] as num?)?.toDouble() ?? 0,
        passThreshold: (json['passThreshold'] as num?)?.toDouble() ?? 0.7,
      );
}
