/// Saved Mock Exam result (PRD §12, §32 mockExams). [topicBreakdown] maps a
/// topic to its accuracy (0.0 - 1.0) for the post-exam weak-topic report.
class MockExamResult {
  final String examId;
  final int score; // correct answers
  final int totalQuestions;
  final String startedAt;
  final String finishedAt;
  final Map<String, double> topicBreakdown;

  const MockExamResult({
    required this.examId,
    required this.score,
    required this.totalQuestions,
    required this.startedAt,
    required this.finishedAt,
    required this.topicBreakdown,
  });

  double get accuracy => totalQuestions == 0 ? 0 : score / totalQuestions;
  bool get passed => accuracy >= 0.7;

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'score': score,
        'totalQuestions': totalQuestions,
        'startedAt': startedAt,
        'finishedAt': finishedAt,
        'topicBreakdown': topicBreakdown,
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
      );
}
