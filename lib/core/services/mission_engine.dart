import 'package:intl/intl.dart';

import '../models/progress.dart';

class MissionItem {
  final String key;
  final String label;
  final int current;
  final int target;

  const MissionItem({
    required this.key,
    required this.label,
    required this.current,
    required this.target,
  });

  bool get done => current >= target;
  double get progress => target == 0 ? 1 : (current / target).clamp(0.0, 1.0);
}

/// Mission Engine (PRD §8): builds today's plan from measurable activity.
/// Targets lean toward weak topics implicitly via the quiz/scenario counts.
class MissionEngine {
  const MissionEngine();

  List<MissionItem> buildToday(UserProgress p) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    bool isToday(String iso) {
      final d = DateTime.tryParse(iso);
      if (d == null) return false;
      return DateFormat('yyyy-MM-dd').format(d) == today;
    }

    final quizToday =
        p.quizResults.where((r) => isToday(r.answeredAt)).length;
    final scenarioToday = p.quizResults
        .where((r) => r.topic == 'scenario' && isToday(r.answeredAt))
        .length;
    final flashToday = p.flashcardReviews.values
        .where((r) => isToday(r.lastReviewedAt))
        .length;
    final mockToday =
        p.mockExams.where((m) => isToday(m.finishedAt)).length;

    return [
      MissionItem(
          key: 'quiz', label: 'Quiz cavabla', current: quizToday, target: 20),
      MissionItem(
          key: 'flashcards',
          label: 'Flashcard təkrarla',
          current: flashToday,
          target: 10),
      MissionItem(
          key: 'scenario',
          label: 'Scenario lab et',
          current: scenarioToday,
          target: 1),
      MissionItem(
          key: 'mock', label: 'Mini mock exam', current: mockToday, target: 1),
    ];
  }
}
