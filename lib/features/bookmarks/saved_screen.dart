import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/flashcard.dart';
import '../../core/models/lesson.dart';
import '../../core/models/question.dart';
import '../../core/models/scenario.dart';
import '../../core/repositories/content_repository.dart';
import '../../core/services/feed_engine.dart';

/// Saved screen (PRD §7): everything the user bookmarked in the Learning Feed,
/// grouped by kind. Tapping the bookmark icon removes the item.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final bookmarks =
        ref.watch(progressControllerProvider).value?.bookmarks ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xəta: $e')),
        data: (repo) {
          final groups = _resolve(repo, bookmarks);
          if (groups.every((g) => g.items.isEmpty)) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_border,
                      size: 72,
                      color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 16),
                  Text('Hələ heç nə saxlamamısan',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Feed-də 🔖 ikonu ilə kartları burada saxla.'),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go('/feed'),
                    child: const Text('Feed-ə keç'),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final g in groups)
                if (g.items.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 8),
                    child: Row(
                      children: [
                        Icon(g.icon, size: 18, color: g.color),
                        const SizedBox(width: 8),
                        Text('${g.title} (${g.items.length})',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  ...g.items,
                ],
            ],
          );
        },
      ),
    );
  }

  List<_SavedGroup> _resolve(ContentRepository repo, Set<String> bookmarks) {
    final lessons = <Widget>[];
    final questions = <Widget>[];
    final flashcards = <Widget>[];
    final scenarios = <Widget>[];
    final tips = <Widget>[];

    for (final id in bookmarks) {
      if (id.startsWith('feed-lesson-')) {
        final l = repo.lesson(id.substring('feed-lesson-'.length));
        if (l != null) lessons.add(_LessonTile(cardId: id, lesson: l));
      } else if (id.startsWith('feed-quiz-')) {
        final q = repo.question(id.substring('feed-quiz-'.length));
        if (q != null) questions.add(_QuestionTile(cardId: id, question: q));
      } else if (id.startsWith('feed-fc-')) {
        final fc = repo.flashcard(id.substring('feed-fc-'.length));
        if (fc != null) {
          flashcards.add(_FlashcardTile(cardId: id, flashcard: fc));
        }
      } else if (id.startsWith('feed-sc-')) {
        final sc = repo.scenario(id.substring('feed-sc-'.length));
        if (sc != null) scenarios.add(_ScenarioTile(cardId: id, scenario: sc));
      } else if (id.startsWith('feed-tip-')) {
        final tipId = id.substring('feed-tip-'.length);
        for (final t in kFeedTips) {
          if (t.id == tipId) {
            tips.add(_TipTile(cardId: id, tip: t));
            break;
          }
        }
      }
      // feed-treasure-* bookmarks have no revisit value — ignored.
    }

    return [
      _SavedGroup('Dərslər', Icons.menu_book, AppColors.seed, lessons),
      _SavedGroup('Suallar', Icons.quiz, AppColors.accent, questions),
      _SavedGroup('Flashcards', Icons.style, AppColors.success, flashcards),
      _SavedGroup(
          'Ssenarilər', Icons.account_tree, const Color(0xFF7C3AED), scenarios),
      _SavedGroup('Tips', Icons.lightbulb, const Color(0xFF0891B2), tips),
    ];
  }
}

class _SavedGroup {
  const _SavedGroup(this.title, this.icon, this.color, this.items);
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> items;
}

class _UnbookmarkButton extends ConsumerWidget {
  const _UnbookmarkButton({required this.cardId});
  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.bookmark, color: AppColors.accent),
      tooltip: 'Saxlanılandan çıxar',
      onPressed: () =>
          ref.read(progressControllerProvider.notifier).toggleBookmark(cardId),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.cardId, required this.lesson});
  final String cardId;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.menu_book, color: AppColors.seed),
        title: Text(lesson.title),
        subtitle: Text('${lesson.estimatedMinutes} dəq'),
        trailing: _UnbookmarkButton(cardId: cardId),
        onTap: () => context.push('/lesson/${lesson.id}'),
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.cardId, required this.question});
  final String cardId;
  final Question question;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.quiz, color: AppColors.accent),
        title: Text(question.question,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(question.topic),
        trailing: _UnbookmarkButton(cardId: cardId),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('✓ ${question.options[question.correctIndex]}',
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: AppColors.success)),
          const SizedBox(height: 6),
          Text(question.explanation),
        ],
      ),
    );
  }
}

class _FlashcardTile extends StatelessWidget {
  const _FlashcardTile({required this.cardId, required this.flashcard});
  final String cardId;
  final Flashcard flashcard;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.style, color: AppColors.success),
        title: Text(flashcard.front,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(flashcard.topic),
        trailing: _UnbookmarkButton(cardId: cardId),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(flashcard.back)],
      ),
    );
  }
}

class _ScenarioTile extends StatelessWidget {
  const _ScenarioTile({required this.cardId, required this.scenario});
  final String cardId;
  final Scenario scenario;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.account_tree, color: Color(0xFF7C3AED)),
        title: Text(scenario.title),
        subtitle:
            Text(scenario.scenario, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: _UnbookmarkButton(cardId: cardId),
        onTap: () => context.push('/scenario-labs'),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  const _TipTile({required this.cardId, required this.tip});
  final String cardId;
  final FeedTip tip;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.lightbulb, color: Color(0xFF0891B2)),
        title: Text(tip.title),
        trailing: _UnbookmarkButton(cardId: cardId),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(tip.body)],
      ),
    );
  }
}
