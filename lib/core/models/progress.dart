import 'flashcard_review.dart';
import 'mock_exam_result.dart';

/// Per-user progress state. Persisted as a single JSON blob by the local
/// repository; maps onto the Firestore sub-collections described in the PRD
/// (lessonProgress, quizResults, dailyMissions) for the future cloud impl.
class UserProgress {
  /// lessonId -> completed.
  final Set<String> completedLessons;

  /// One record per answered quiz question.
  final List<QuizResult> quizResults;

  /// Feed cards the user bookmarked (PRD §7 action).
  final Set<String> bookmarks;

  /// flashcardId -> spaced-repetition state (PRD §10).
  final Map<String, FlashcardReview> flashcardReviews;

  /// Completed mock exams (PRD §12).
  final List<MockExamResult> mockExams;

  /// Earned badge ids (PRD §20).
  final Set<String> badges;

  /// Best Battle Mode score / personal best (PRD §17).
  final int battleBest;

  final int xp;
  final int streak;
  final String? lastStudyDate; // yyyy-MM-dd

  const UserProgress({
    this.completedLessons = const {},
    this.quizResults = const [],
    this.bookmarks = const {},
    this.flashcardReviews = const {},
    this.mockExams = const [],
    this.badges = const {},
    this.battleBest = 0,
    this.xp = 0,
    this.streak = 0,
    this.lastStudyDate,
  });

  UserProgress copyWith({
    Set<String>? completedLessons,
    List<QuizResult>? quizResults,
    Set<String>? bookmarks,
    Map<String, FlashcardReview>? flashcardReviews,
    List<MockExamResult>? mockExams,
    Set<String>? badges,
    int? battleBest,
    int? xp,
    int? streak,
    String? lastStudyDate,
  }) {
    return UserProgress(
      completedLessons: completedLessons ?? this.completedLessons,
      quizResults: quizResults ?? this.quizResults,
      bookmarks: bookmarks ?? this.bookmarks,
      flashcardReviews: flashcardReviews ?? this.flashcardReviews,
      mockExams: mockExams ?? this.mockExams,
      badges: badges ?? this.badges,
      battleBest: battleBest ?? this.battleBest,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }

  /// Topics answered with accuracy below [threshold] — drives feed weighting
  /// and the Weakness Hunter (PRD §18).
  Set<String> weakTopics({double threshold = 0.7}) {
    return accuracyByTopic()
        .entries
        .where((e) => e.value < threshold)
        .map((e) => e.key)
        .toSet();
  }

  /// Quiz ids whose most recent answer was wrong — drives Review Mistakes.
  /// quizResults is append-only, so the last record per id wins.
  Set<String> latestWrongQuizIds() {
    final latest = <String, bool>{};
    for (final r in quizResults) {
      latest[r.quizId] = r.isCorrect;
    }
    return latest.entries.where((e) => !e.value).map((e) => e.key).toSet();
  }

  /// Accuracy across all answered questions, 0.0 - 1.0.
  double get quizAccuracy {
    if (quizResults.isEmpty) return 0;
    final correct = quizResults.where((r) => r.isCorrect).length;
    return correct / quizResults.length;
  }

  /// Per-topic accuracy used by the (future) Weakness engine.
  Map<String, double> accuracyByTopic() {
    final total = <String, int>{};
    final correct = <String, int>{};
    for (final r in quizResults) {
      total[r.topic] = (total[r.topic] ?? 0) + 1;
      if (r.isCorrect) correct[r.topic] = (correct[r.topic] ?? 0) + 1;
    }
    return {
      for (final topic in total.keys)
        topic: (correct[topic] ?? 0) / total[topic]!,
    };
  }

  Map<String, dynamic> toJson() => {
        'completedLessons': completedLessons.toList(),
        'quizResults': quizResults.map((e) => e.toJson()).toList(),
        'bookmarks': bookmarks.toList(),
        'flashcardReviews':
            flashcardReviews.map((k, v) => MapEntry(k, v.toJson())),
        'mockExams': mockExams.map((e) => e.toJson()).toList(),
        'badges': badges.toList(),
        'battleBest': battleBest,
        'xp': xp,
        'streak': streak,
        'lastStudyDate': lastStudyDate,
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      completedLessons: (json['completedLessons'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toSet(),
      quizResults: (json['quizResults'] as List<dynamic>? ?? [])
          .map((e) => QuizResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      bookmarks: (json['bookmarks'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toSet(),
      flashcardReviews:
          (json['flashcardReviews'] as Map<String, dynamic>? ?? {}).map(
        (k, v) => MapEntry(
            k, FlashcardReview.fromJson(v as Map<String, dynamic>)),
      ),
      mockExams: (json['mockExams'] as List<dynamic>? ?? [])
          .map((e) => MockExamResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      badges: (json['badges'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toSet(),
      battleBest: (json['battleBest'] as num?)?.toInt() ?? 0,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      lastStudyDate: json['lastStudyDate'] as String?,
    );
  }
}

class QuizResult {
  final String quizId;
  final String topic;
  final int selectedIndex;
  final bool isCorrect;
  final String answeredAt; // ISO-8601

  /// Fraction of points earned (0.0 - 1.0). Partial credit is possible for
  /// multi-select (P) and true/false (K) questions.
  final double score;

  const QuizResult({
    required this.quizId,
    required this.topic,
    required this.selectedIndex,
    required this.isCorrect,
    required this.answeredAt,
    double? score,
  }) : score = score ?? (isCorrect ? 1.0 : 0.0);

  Map<String, dynamic> toJson() => {
        'quizId': quizId,
        'topic': topic,
        'selectedIndex': selectedIndex,
        'isCorrect': isCorrect,
        'answeredAt': answeredAt,
        'score': score,
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        quizId: json['quizId'] as String,
        topic: json['topic'] as String? ?? '',
        selectedIndex: (json['selectedIndex'] as num?)?.toInt() ?? -1,
        isCorrect: json['isCorrect'] as bool? ?? false,
        answeredAt: json['answeredAt'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble(),
      );
}
