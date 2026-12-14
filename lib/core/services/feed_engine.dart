import 'dart:math';

import '../models/feed_card.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../repositories/content_repository.dart';

/// Feed Engine (PRD §7, §37): produces a mixed, weighted card stream.
///
/// Target mix — new 40% · weak 25% · flashcard 20% · quiz/challenge 10% ·
/// treasure 5%. Weak-topic share is biased by the user's low-accuracy topics
/// (PRD §37: poor mock/quiz results push weak topics higher).
class FeedEngine {
  const FeedEngine();

  List<FeedCard> build(
    ContentRepository repo,
    UserProgress progress, {
    int size = 24,
  }) {
    final rnd = Random(
      progress.quizResults.length * 7 + progress.completedLessons.length * 13 + 1,
    );
    final weak = progress.weakTopics();

    // --- pools -------------------------------------------------------------
    final ordered = _orderedLessons(repo);
    var newPool = ordered
        .where((l) => !progress.completedLessons.contains(l.id))
        .map<FeedCard>(LessonFeedCard.new)
        .toList();
    if (newPool.isEmpty) {
      newPool = ordered.map<FeedCard>(LessonFeedCard.new).toList();
    }

    final challengePool = <FeedCard>[
      ...repo.singleChoiceQuestions.map(QuizFeedCard.new),
      ...repo.allScenarios.map(ScenarioFeedCard.new),
    ]..shuffle(rnd);

    final weakPool = challengePool
        .where((c) => weak.contains(c.topic))
        .toList();

    final flashPool = repo.allFlashcards.map<FeedCard>(FlashcardFeedCard.new).toList()
      ..shuffle(rnd);

    final treasurePool = <FeedCard>[
      TreasureFeedCard(treasureId: 't1', xp: 50),
    ];

    newPool.shuffle(rnd);

    // --- weighted buckets (capped to avoid duplicate ids) ------------------
    final buckets = <List<FeedCard>>[
      _take(newPool, (size * 0.40).round()),
      _take(weakPool.isNotEmpty ? weakPool : challengePool, (size * 0.25).round()),
      _take(flashPool, (size * 0.20).round()),
      _take(challengePool, (size * 0.10).round()),
      _take(treasurePool, max(1, (size * 0.05).round())),
    ];

    // round-robin interleave so kinds don't clump
    final merged = <FeedCard>[];
    var added = true;
    var i = 0;
    while (added) {
      added = false;
      for (final b in buckets) {
        if (i < b.length) {
          merged.add(b[i]);
          added = true;
        }
      }
      i++;
    }

    final deduped = _dedupeById(merged);
    return _spliceTips(deduped, rnd);
  }

  List<Lesson> _orderedLessons(ContentRepository repo) {
    final out = <Lesson>[];
    for (final section in repo.certification.sections) {
      for (final id in section.lessonIds) {
        final l = repo.lesson(id);
        if (l != null) out.add(l);
      }
    }
    return out;
  }

  /// Takes up to [n] unique cards (no cycling → no duplicate ids).
  List<FeedCard> _take(List<FeedCard> pool, int n) {
    return pool.take(n.clamp(0, pool.length)).toList();
  }

  List<FeedCard> _dedupeById(List<FeedCard> cards) {
    final seen = <String>{};
    final out = <FeedCard>[];
    for (final c in cards) {
      if (seen.add(c.id)) out.add(c);
    }
    return out;
  }

  /// Insert a tip card roughly every 7th position (did-you-know / exam tip).
  List<FeedCard> _spliceTips(List<FeedCard> cards, Random rnd) {
    if (cards.isEmpty) return cards;
    final out = <FeedCard>[];
    var tipIndex = rnd.nextInt(kFeedTips.length);
    for (var i = 0; i < cards.length; i++) {
      out.add(cards[i]);
      if ((i + 1) % 7 == 0) {
        final t = kFeedTips[tipIndex % kFeedTips.length];
        out.add(TipFeedCard(tipId: t.id, title: t.title, body: t.body));
        tipIndex++;
      }
    }
    return out;
  }
}

/// Static tip catalog; public so the Saved screen can resolve bookmarked tips.
class FeedTip {
  const FeedTip(this.id, this.title, this.body);
  final String id;
  final String title;
  final String body;
}

const kFeedTips = [
  FeedTip('tip-1', 'Exam Tip',
      'AZ-900 sualları konseptualdır — kod yox, anlayışı yoxlayır. "Niyə" sualını ver.'),
  FeedTip('tip-2', 'Did you know?',
      'Availability Zone region DAXİLİndədir. Region coğrafi ərazidir, AZ isə oradakı ayrı datacenter.'),
  FeedTip('tip-3', 'Exam Tip',
      '"İdarəsiz", "ən az iş", "serveri saxlamaq istəmirəm" → çox vaxt PaaS / serverless cavabı.'),
];
