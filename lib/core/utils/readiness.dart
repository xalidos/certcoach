import '../models/certification.dart';
import '../models/progress.dart';

/// Readiness Engine (PRD §35).
///
/// readiness = lessonCompletion*0.25 + quizAccuracy*0.25
///           + mockExamAverage*0.30 + flashcardMaturity*0.10
///           + weakTopicRecovery*0.10
///
/// Mock exam / flashcard maturity / weak-topic recovery arrive in later phases;
/// until then their components are 0, so readiness rises mainly with lessons and
/// quiz accuracy. Returns 0.0 - 1.0.
double computeReadiness({
  required Certification certification,
  required UserProgress progress,
  double mockExamAverage = 0,
  double flashcardMaturity = 0,
  double weakTopicRecovery = 0,
}) {
  final lessonTotal = certification.lessonCount;
  final lessonCompletion =
      lessonTotal == 0 ? 0.0 : progress.completedLessons.length / lessonTotal;

  return (lessonCompletion * 0.25) +
      (progress.quizAccuracy * 0.25) +
      (mockExamAverage * 0.30) +
      (flashcardMaturity * 0.10) +
      (weakTopicRecovery * 0.10);
}
