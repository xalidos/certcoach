import 'dart:math';

import '../models/certification.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/question.dart';

/// Which questions a practice session draws from.
enum PracticeScope {
  /// Every lesson marked as done ("Keçdim").
  covered,

  /// Done lessons of one section (chapter); [PracticeFilter.id] = section id.
  section,

  /// One lesson, done or not; [PracticeFilter.id] = lesson id.
  lesson,

  /// Questions whose latest answer was not fully correct.
  mistakes,
}

PracticeScope practiceScopeFromString(String? value) {
  switch (value) {
    case 'section':
      return PracticeScope.section;
    case 'lesson':
      return PracticeScope.lesson;
    case 'mistakes':
      return PracticeScope.mistakes;
    default:
      return PracticeScope.covered;
  }
}

class PracticeFilter {
  final PracticeScope scope;
  final String? id;

  const PracticeFilter(this.scope, [this.id]);
}

/// A question as shown on screen: [order][p] is the original option index
/// displayed at position p. Answers are always kept in original indices.
class PresentedQuestion {
  final Question question;
  final List<int> order;

  const PresentedQuestion(this.question, this.order);
}

/// Practice Engine: picks repeat-friendly test sets from the lessons the user
/// has covered. Pure Dart so it can be unit tested without Flutter.
///
/// Repetition rule: a question whose latest answer was not fully correct is
/// weighted [wrongWeight]; an unseen one [unseenWeight]; a question answered
/// correctly k times in a row is weighted 1/k (never below [minWeight]).
class PracticeEngine {
  const PracticeEngine();

  static const double wrongWeight = 6;
  static const double unseenWeight = 3;
  static const double minWeight = 0.2;

  /// Questions allowed by [filter]. Mistakes are limited to covered lessons
  /// too, so the user only sees topics already read.
  List<Question> pool({
    required List<Lesson> lessons,
    required Question? Function(String id) lookup,
    required UserProgress progress,
    required PracticeFilter filter,
  }) {
    final done = progress.completedLessons;
    Iterable<Lesson> source;
    switch (filter.scope) {
      case PracticeScope.covered:
      case PracticeScope.mistakes:
        source = lessons.where((l) => done.contains(l.id));
        break;
      case PracticeScope.section:
        source = lessons
            .where((l) => l.sectionId == filter.id && done.contains(l.id));
        break;
      case PracticeScope.lesson:
        source = lessons.where((l) => l.id == filter.id);
        break;
    }
    final seen = <String>{};
    final result = <Question>[];
    for (final lesson in source) {
      for (final id in lesson.quizIds) {
        final q = lookup(id);
        if (q != null && seen.add(q.id)) result.add(q);
      }
    }
    if (filter.scope == PracticeScope.mistakes) {
      final wrong = latestNotFullyCorrect(progress);
      return result.where((q) => wrong.contains(q.id)).toList();
    }
    return result;
  }

  /// Ids whose most recent answer earned less than full points.
  Set<String> latestNotFullyCorrect(UserProgress progress) {
    final latest = <String, double>{};
    for (final r in progress.quizResults) {
      latest[r.quizId] = r.score;
    }
    return latest.entries
        .where((e) => e.value < 0.9999)
        .map((e) => e.key)
        .toSet();
  }

  /// Repetition weight of [questionId] given the answer history.
  double weight(String questionId, UserProgress progress) {
    var answered = false;
    var streak = 0;
    for (final r in progress.quizResults) {
      if (r.quizId != questionId) continue;
      answered = true;
      streak = r.score >= 0.9999 ? streak + 1 : 0;
    }
    if (!answered) return unseenWeight;
    if (streak == 0) return wrongWeight;
    return max(minWeight, 1 / streak);
  }

  /// Draws up to [count] distinct questions from [pool], favouring weak and
  /// unseen ones (weighted sampling without replacement).
  List<Question> pick({
    required List<Question> pool,
    required UserProgress progress,
    required int count,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final remaining = List.of(pool);
    final weights = [for (final q in remaining) weight(q.id, progress)];
    final picked = <Question>[];
    while (picked.length < count && remaining.isNotEmpty) {
      final total = weights.fold<double>(0, (a, b) => a + b);
      var roll = rnd.nextDouble() * total;
      var i = 0;
      for (; i < remaining.length - 1; i++) {
        roll -= weights[i];
        if (roll < 0) break;
      }
      picked.add(remaining.removeAt(i));
      weights.removeAt(i);
    }
    return picked;
  }

  /// Mock exam selection: [count] questions spread over sections in
  /// proportion to how many questions each section has, then shuffled.
  /// [count] <= 0 or >= pool size returns the whole pool shuffled.
  List<Question> mockSelection({
    required List<Question> pool,
    required String? Function(Question q) sectionOf,
    required int count,
    Random? random,
  }) {
    final rnd = random ?? Random();
    if (count <= 0 || count >= pool.length) {
      return List.of(pool)..shuffle(rnd);
    }
    final bySection = <String, List<Question>>{};
    for (final q in pool) {
      (bySection[sectionOf(q) ?? ''] ??= []).add(q);
    }
    for (final list in bySection.values) {
      list.shuffle(rnd);
    }
    // Largest-remainder apportionment of [count] across sections.
    final keys = bySection.keys.toList()..sort();
    final quotas = <String, int>{};
    final remainders = <String, double>{};
    var assigned = 0;
    for (final k in keys) {
      final exact = count * bySection[k]!.length / pool.length;
      quotas[k] = exact.floor();
      remainders[k] = exact - exact.floor();
      assigned += quotas[k]!;
    }
    final byRemainder = List.of(keys)
      ..sort((a, b) => remainders[b]!.compareTo(remainders[a]!));
    for (var i = 0; assigned < count; i = (i + 1) % byRemainder.length) {
      final k = byRemainder[i];
      if (quotas[k]! < bySection[k]!.length) {
        quotas[k] = quotas[k]! + 1;
        assigned++;
      }
    }
    final result = <Question>[
      for (final k in keys) ...bySection[k]!.take(quotas[k]!),
    ]..shuffle(rnd);
    return result;
  }

  /// Wraps [questions] with a random option order each time they are shown.
  List<PresentedQuestion> present(List<Question> questions, {Random? random}) {
    final rnd = random ?? Random();
    return [
      for (final q in questions)
        PresentedQuestion(
          q,
          List<int>.generate(q.options.length, (i) => i)..shuffle(rnd),
        ),
    ];
  }

  /// Exam duration in seconds for [questionCount] questions.
  int examSeconds(ExamConfig config, int questionCount) {
    if (config.durationMinutes <= 0) return questionCount * 60;
    if (config.questionCount <= 0 || questionCount >= config.questionCount) {
      return config.durationMinutes * 60;
    }
    return (config.durationMinutes * 60 * questionCount / config.questionCount)
        .round();
  }
}
