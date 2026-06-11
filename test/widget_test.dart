import 'package:certcoach/core/models/certification.dart';
import 'package:certcoach/core/models/enums.dart';
import 'package:certcoach/core/models/flashcard_review.dart';
import 'package:certcoach/core/models/gamification.dart';
import 'package:certcoach/core/models/progress.dart';
import 'package:certcoach/core/models/reward_event.dart';
import 'package:certcoach/core/services/mission_engine.dart';
import 'package:certcoach/core/utils/readiness.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cert = Certification.fromJson({
    'certificationId': 'az-900',
    'title': 'Test',
    'sections': [
      {
        'id': 's1',
        'title': 'S1',
        'order': 1,
        'lessons': ['l1', 'l2', 'l3', 'l4'],
      },
    ],
  });

  test('readiness is 0 with no progress', () {
    expect(
      computeReadiness(certification: cert, progress: const UserProgress()),
      0,
    );
  });

  test('readiness reflects lesson completion weight (0.25)', () {
    const progress = UserProgress(completedLessons: {'l1', 'l2', 'l3', 'l4'});
    // All lessons done => lessonCompletion 1.0 * 0.25 = 0.25
    expect(
      computeReadiness(certification: cert, progress: progress),
      closeTo(0.25, 0.0001),
    );
  });

  test('quiz accuracy and per-topic breakdown', () {
    const progress = UserProgress(quizResults: [
      QuizResult(
        quizId: 'q1',
        topic: 'storage',
        selectedIndex: 0,
        isCorrect: true,
        answeredAt: '',
      ),
      QuizResult(
        quizId: 'q2',
        topic: 'storage',
        selectedIndex: 1,
        isCorrect: false,
        answeredAt: '',
      ),
    ]);
    expect(progress.quizAccuracy, closeTo(0.5, 0.0001));
    expect(progress.accuracyByTopic()['storage'], closeTo(0.5, 0.0001));
  });

  test('weak topics flagged below threshold', () {
    const progress = UserProgress(quizResults: [
      QuizResult(
          quizId: 'q1',
          topic: 'net',
          selectedIndex: 0,
          isCorrect: false,
          answeredAt: ''),
      QuizResult(
          quizId: 'q2',
          topic: 'net',
          selectedIndex: 0,
          isCorrect: false,
          answeredAt: ''),
    ]);
    expect(progress.weakTopics().contains('net'), isTrue);
  });

  test('level names progress with xp', () {
    expect(levelForXp(0).name, 'Azure Beginner');
    expect(levelForXp(0).level, 1);
    expect(levelForXp(300).level, 2);
    expect(levelForXp(99999).name, 'Solution Architect Candidate');
  });

  test('spaced-repetition intervals match PRD §36', () {
    expect(FlashcardReview.intervalForGrade(ReviewGrade.again), 10);
    expect(FlashcardReview.intervalForGrade(ReviewGrade.hard), 60 * 24);
    expect(FlashcardReview.intervalForGrade(ReviewGrade.good), 60 * 24 * 3);
    expect(FlashcardReview.intervalForGrade(ReviewGrade.easy), 60 * 24 * 7);
  });

  test('mission engine returns four daily items', () {
    final items = const MissionEngine().buildToday(const UserProgress());
    expect(items.length, 4);
    expect(items.every((i) => !i.done), isTrue);
  });

  test('latestWrongQuizIds keeps only ids whose last answer is wrong', () {
    const progress = UserProgress(quizResults: [
      // q1: wrong then fixed -> excluded
      QuizResult(
          quizId: 'q1',
          topic: 't',
          selectedIndex: 1,
          isCorrect: false,
          answeredAt: ''),
      QuizResult(
          quizId: 'q1',
          topic: 't',
          selectedIndex: 0,
          isCorrect: true,
          answeredAt: ''),
      // q2: correct then wrong -> included
      QuizResult(
          quizId: 'q2',
          topic: 't',
          selectedIndex: 0,
          isCorrect: true,
          answeredAt: ''),
      QuizResult(
          quizId: 'q2',
          topic: 't',
          selectedIndex: 2,
          isCorrect: false,
          answeredAt: ''),
      // q3: only correct -> excluded
      QuizResult(
          quizId: 'q3',
          topic: 't',
          selectedIndex: 0,
          isCorrect: true,
          answeredAt: ''),
    ]);
    expect(progress.latestWrongQuizIds(), {'q2'});
  });

  test('detectRewards emits level-up and new badges only', () {
    const prev = UserProgress(xp: 240, badges: {'first-lesson'});
    const next =
        UserProgress(xp: 260, badges: {'first-lesson', 'quiz-10'});
    final events = detectRewards(prev, next);
    expect(events.whereType<LevelUpEvent>().single.info.level, 2);
    expect(
      events.whereType<BadgeUnlockEvent>().single.badge.id,
      'quiz-10',
    );

    // No change -> no events.
    expect(detectRewards(next, next), isEmpty);
  });
}
