import 'flashcard.dart';
import 'lesson.dart';
import 'question.dart';
import 'scenario.dart';

/// One item in the Learning Feed (PRD §7). Mixed card kinds are produced by the
/// Feed Engine and rendered as a vertical, full-screen scroll.
sealed class FeedCard {
  const FeedCard({required this.id, required this.topic});

  /// Stable id used for bookmark state.
  final String id;

  /// Topic tag, used by the feed weighting / weakness bias.
  final String topic;
}

class LessonFeedCard extends FeedCard {
  LessonFeedCard(this.lesson)
      : super(id: 'feed-lesson-${lesson.id}', topic: lesson.sectionId);
  final Lesson lesson;
}

class QuizFeedCard extends FeedCard {
  QuizFeedCard(this.question)
      : super(id: 'feed-quiz-${question.id}', topic: question.topic);
  final Question question;
}

class FlashcardFeedCard extends FeedCard {
  FlashcardFeedCard(this.flashcard)
      : super(id: 'feed-fc-${flashcard.id}', topic: flashcard.topic);
  final Flashcard flashcard;
}

class ScenarioFeedCard extends FeedCard {
  ScenarioFeedCard(this.scenario)
      : super(id: 'feed-sc-${scenario.id}', topic: 'scenario');
  final Scenario scenario;
}

class TipFeedCard extends FeedCard {
  TipFeedCard({
    required String tipId,
    required this.title,
    required this.body,
  }) : super(id: 'feed-tip-$tipId', topic: 'tip');
  final String title;
  final String body;
}

class TreasureFeedCard extends FeedCard {
  TreasureFeedCard({required String treasureId, required this.xp})
      : super(id: 'feed-treasure-$treasureId', topic: 'treasure');
  final int xp;
}
