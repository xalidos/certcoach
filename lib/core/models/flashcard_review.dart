import 'enums.dart';

/// Spaced-repetition state for one flashcard (PRD §10, §36).
class FlashcardReview {
  final String flashcardId;
  final int repetitions;
  final int intervalMinutes;
  final String dueDate; // ISO-8601
  final String lastReviewedAt; // ISO-8601

  const FlashcardReview({
    required this.flashcardId,
    required this.repetitions,
    required this.intervalMinutes,
    required this.dueDate,
    required this.lastReviewedAt,
  });

  /// PRD §36 simple schedule: Again 10 min · Hard 1 day · Good 3 days · Easy 7 days.
  static int intervalForGrade(ReviewGrade grade) {
    switch (grade) {
      case ReviewGrade.again:
        return 10; // minutes
      case ReviewGrade.hard:
        return 60 * 24;
      case ReviewGrade.good:
        return 60 * 24 * 3;
      case ReviewGrade.easy:
        return 60 * 24 * 7;
    }
  }

  Map<String, dynamic> toJson() => {
        'flashcardId': flashcardId,
        'repetitions': repetitions,
        'intervalMinutes': intervalMinutes,
        'dueDate': dueDate,
        'lastReviewedAt': lastReviewedAt,
      };

  factory FlashcardReview.fromJson(Map<String, dynamic> json) =>
      FlashcardReview(
        flashcardId: json['flashcardId'] as String,
        repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
        intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 0,
        dueDate: json['dueDate'] as String? ?? '',
        lastReviewedAt: json['lastReviewedAt'] as String? ?? '',
      );
}
