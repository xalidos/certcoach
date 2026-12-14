import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/models/app_user.dart';
import '../core/models/cert_catalog.dart';
import '../core/models/certification.dart';
import '../core/models/enums.dart';
import '../core/models/feed_card.dart';
import '../core/models/flashcard.dart';
import '../core/models/flashcard_review.dart';
import '../core/models/gamification.dart';
import '../core/models/mock_exam_result.dart';
import '../core/models/progress.dart';
import '../core/models/question.dart';
import '../core/models/reward_event.dart';
import '../core/repositories/auth_repository.dart';
import '../core/repositories/content_repository.dart';
import '../core/repositories/firebase_auth_repository.dart';
import '../core/repositories/firestore_progress_repository.dart';
import '../core/repositories/progress_repository.dart';
import '../core/services/feed_engine.dart';
import '../core/services/mission_engine.dart';
import '../core/utils/readiness.dart';

// --- Repositories -----------------------------------------------------------
// Flip `useFirebase` to false to run fully offline with local persistence.
const bool useFirebase = true;

final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => useFirebase ? FirebaseAuthRepository() : LocalAuthRepository());

final progressRepositoryProvider = Provider<ProgressRepository>((ref) =>
    useFirebase ? FirestoreProgressRepository() : LocalProgressRepository());

// --- Certification selection -------------------------------------------------

/// Certification restored at startup (see main.dart). Overridden in the
/// ProviderScope; defaults to AZ-900.
final initialCertificationIdProvider =
    Provider<String>((ref) => defaultCertificationId);

/// The certification the user is studying. Content and progress follow it.
class SelectedCertificationController extends Notifier<String> {
  static const prefsKey = 'selected_certification';

  @override
  String build() {
    final initial = ref.read(initialCertificationIdProvider);
    return certCatalog.any((c) => c.id == initial)
        ? initial
        : defaultCertificationId;
  }

  Future<void> select(String id) async {
    if (id == state || !certCatalog.any((c) => c.id == id)) return;
    state = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, id);
  }
}

final selectedCertificationProvider =
    NotifierProvider<SelectedCertificationController, String>(
        SelectedCertificationController.new);

final contentRepositoryProvider = Provider<ContentRepository>((ref) =>
    ContentRepository(
        certificationId: ref.watch(selectedCertificationProvider)));

/// Loads bundled JSON content once; UI watches this to show a loading state.
final contentLoadProvider = FutureProvider<ContentRepository>((ref) async {
  final repo = ref.watch(contentRepositoryProvider);
  await repo.load();
  return repo;
});

final certificationProvider = Provider<Certification?>((ref) {
  return ref.watch(contentLoadProvider).whenOrNull(
        data: (repo) => repo.certification,
      );
});

// --- Auth -------------------------------------------------------------------

class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    return repo.currentUser();
  }

  Future<void> signIn() async {
    state = const AsyncValue.loading();
    // guard captures sign-in cancellation / network errors into state.
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signIn(),
    );
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);

// --- Progress Engine --------------------------------------------------------

class ProgressController extends AsyncNotifier<UserProgress> {
  static const _xpLesson = 25;
  static const _xpQuizCorrect = 10;

  @override
  Future<UserProgress> build() async {
    final user = ref.watch(authControllerProvider).value;
    if (user == null) return const UserProgress();
    final repo = ref.watch(progressRepositoryProvider);
    final certId = ref.watch(selectedCertificationProvider);
    return repo.load(user.uid, certificationId: certId);
  }

  String get _today => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// Recompute streak based on the gap since the last study day.
  int _nextStreak(UserProgress p) {
    final last = p.lastStudyDate;
    if (last == _today) return p.streak == 0 ? 1 : p.streak;
    final yesterday = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));
    if (last == yesterday) return p.streak + 1;
    return 1;
  }

  Future<void> _commit(UserProgress next) async {
    final user = ref.read(authControllerProvider).value;
    if (user == null) return;
    final prev = state.value ?? const UserProgress();
    final withBadges = next.copyWith(badges: _evaluateBadges(next));
    state = AsyncValue.data(withBadges);
    // Surface level-ups / badge unlocks as toasts (PRD §20 feedback).
    ref
        .read(rewardEventsProvider.notifier)
        .push(detectRewards(prev, withBadges));
    await ref.read(progressRepositoryProvider).save(user.uid, withBadges,
        certificationId: ref.read(selectedCertificationProvider));
  }

  /// Gamification Engine (PRD §20): award badges based on the new state.
  Set<String> _evaluateBadges(UserProgress p) {
    final earned = {...p.badges};
    if (p.completedLessons.isNotEmpty) earned.add('first-lesson');
    if (p.quizResults.length >= 10) earned.add('quiz-10');
    if (p.quizResults.length >= 100) earned.add('quiz-100');
    if (p.streak >= 7) earned.add('streak-7');
    if (p.mockExams.any((m) => m.passed)) earned.add('mock-pass');
    final byTopic = <String, List<bool>>{};
    for (final r in p.quizResults) {
      (byTopic[r.topic] ??= []).add(r.isCorrect);
    }
    for (final e in byTopic.entries) {
      final correct = e.value.where((c) => c).length;
      if (e.value.length >= 5 && correct / e.value.length >= 0.9) {
        earned.add('topic-master');
      }
    }
    return earned;
  }

  Future<void> completeLesson(String lessonId) async {
    final p = state.value ?? const UserProgress();
    if (p.completedLessons.contains(lessonId)) return;
    final next = p.copyWith(
      completedLessons: {...p.completedLessons, lessonId},
      xp: p.xp + _xpLesson,
      streak: _nextStreak(p),
      lastStudyDate: _today,
    );
    await _commit(next);
  }

  Future<void> recordQuizResult({
    required String quizId,
    required String topic,
    required int selectedIndex,
    required bool isCorrect,
    double? score,
  }) async {
    final p = state.value ?? const UserProgress();
    final result = QuizResult(
      quizId: quizId,
      topic: topic,
      selectedIndex: selectedIndex,
      isCorrect: isCorrect,
      answeredAt: DateTime.now().toIso8601String(),
      score: score,
    );
    final next = p.copyWith(
      quizResults: [...p.quizResults, result],
      xp: p.xp + (isCorrect ? _xpQuizCorrect : 0),
      streak: _nextStreak(p),
      lastStudyDate: _today,
    );
    await _commit(next);
  }

  /// Toggle a feed card bookmark (PRD §7). Does not affect streak/XP.
  Future<void> toggleBookmark(String cardId) async {
    final p = state.value ?? const UserProgress();
    final next = {...p.bookmarks};
    if (!next.add(cardId)) next.remove(cardId);
    await _commit(p.copyWith(bookmarks: next));
  }

  /// Grant XP (e.g. Treasure card, PRD §21).
  Future<void> awardXp(int amount) async {
    final p = state.value ?? const UserProgress();
    await _commit(p.copyWith(
      xp: p.xp + amount,
      streak: _nextStreak(p),
      lastStudyDate: _today,
    ));
  }

  /// Flashcard Engine (PRD §10, §36): grade a card and schedule its next review.
  Future<void> gradeFlashcard(String flashcardId, ReviewGrade grade) async {
    final p = state.value ?? const UserProgress();
    final now = DateTime.now();
    final interval = FlashcardReview.intervalForGrade(grade);
    final prev = p.flashcardReviews[flashcardId];
    final review = FlashcardReview(
      flashcardId: flashcardId,
      repetitions: (prev?.repetitions ?? 0) + 1,
      intervalMinutes: interval,
      dueDate: now.add(Duration(minutes: interval)).toIso8601String(),
      lastReviewedAt: now.toIso8601String(),
    );
    await _commit(p.copyWith(
      flashcardReviews: {...p.flashcardReviews, flashcardId: review},
      xp: p.xp + 3,
      streak: _nextStreak(p),
      lastStudyDate: _today,
    ));
  }

  /// Save a completed mock exam (PRD §12).
  Future<void> recordMockExam(MockExamResult result) async {
    final p = state.value ?? const UserProgress();
    await _commit(p.copyWith(
      mockExams: [...p.mockExams, result],
      xp: p.xp + result.score * 5,
      streak: _nextStreak(p),
      lastStudyDate: _today,
    ));
  }

  /// Record a Battle Mode run, keeping the personal best (PRD §17).
  Future<void> recordBattle(int score) async {
    final p = state.value ?? const UserProgress();
    await _commit(p.copyWith(
      battleBest: score > p.battleBest ? score : p.battleBest,
      xp: p.xp + score * 2,
      streak: _nextStreak(p),
      lastStudyDate: _today,
    ));
  }
}

final progressControllerProvider =
    AsyncNotifierProvider<ProgressController, UserProgress>(
        ProgressController.new);

// --- Feed Engine ------------------------------------------------------------

/// Builds the feed once when content loads and keeps it stable for the session
/// (reading progress, not watching it, so answering a card mid-scroll does not
/// reshuffle the list). Call `.notifier.refresh()` to regenerate.
class FeedController extends Notifier<List<FeedCard>> {
  @override
  List<FeedCard> build() {
    final repo = ref.watch(contentLoadProvider).value;
    final progress = ref.read(progressControllerProvider).value;
    if (repo == null) return const [];
    return const FeedEngine().build(repo, progress ?? const UserProgress());
  }

  void refresh() {
    final repo = ref.read(contentLoadProvider).value;
    final progress = ref.read(progressControllerProvider).value;
    if (repo == null) return;
    state = const FeedEngine().build(repo, progress ?? const UserProgress());
  }
}

final feedControllerProvider =
    NotifierProvider<FeedController, List<FeedCard>>(FeedController.new);

// --- Readiness Engine -------------------------------------------------------

final readinessProvider = Provider<double>((ref) {
  final cert = ref.watch(certificationProvider);
  final progress = ref.watch(progressControllerProvider).value;
  if (cert == null || progress == null) return 0;
  return computeReadiness(certification: cert, progress: progress);
});

// --- Flashcard / Mission derived providers ----------------------------------

/// Flashcards due for review now (new cards or past their dueDate).
final dueFlashcardsProvider = Provider<List<Flashcard>>((ref) {
  final repo = ref.watch(contentLoadProvider).value;
  final progress = ref.watch(progressControllerProvider).value;
  if (repo == null || progress == null) return const [];
  final now = DateTime.now();
  return repo.allFlashcards.where((fc) {
    final r = progress.flashcardReviews[fc.id];
    if (r == null) return true;
    final due = DateTime.tryParse(r.dueDate);
    return due == null || !due.isAfter(now);
  }).toList();
});

final dailyMissionProvider = Provider<List<MissionItem>>((ref) {
  final progress = ref.watch(progressControllerProvider).value;
  if (progress == null) return const [];
  return const MissionEngine().buildToday(progress);
});

final levelProvider = Provider<LevelInfo>((ref) {
  final xp = ref.watch(progressControllerProvider).value?.xp ?? 0;
  return levelForXp(xp);
});

// --- Reward events ------------------------------------------------------------

/// Pending reward toasts pushed by the Progress engine; the app root listens,
/// shows them, then calls [clear].
class RewardEventsController extends Notifier<List<RewardEvent>> {
  @override
  List<RewardEvent> build() => const [];

  void push(List<RewardEvent> events) {
    if (events.isEmpty) return;
    state = [...state, ...events];
  }

  void clear() => state = const [];
}

final rewardEventsProvider =
    NotifierProvider<RewardEventsController, List<RewardEvent>>(
        RewardEventsController.new);

// --- Review Mistakes ----------------------------------------------------------

/// Questions whose most recent answer was wrong, most recent first.
final mistakeQuestionsProvider = Provider<List<Question>>((ref) {
  final repo = ref.watch(contentLoadProvider).value;
  final progress = ref.watch(progressControllerProvider).value;
  if (repo == null || progress == null) return const [];
  final wrongIds = progress.latestWrongQuizIds();
  final lastSeen = <String, int>{};
  for (var i = 0; i < progress.quizResults.length; i++) {
    lastSeen[progress.quizResults[i].quizId] = i;
  }
  final ids = wrongIds.toList()
    ..sort((a, b) => (lastSeen[b] ?? 0).compareTo(lastSeen[a] ?? 0));
  // The classic Review Mistakes screen renders single-choice questions only;
  // multi-select and true/false mistakes are repeated in the practice screen.
  return ids
      .map(repo.question)
      .whereType<Question>()
      .where((q) => q.isSingle)
      .toList();
});
