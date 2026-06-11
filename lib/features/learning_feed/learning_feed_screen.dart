import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/feed_card.dart';

/// Learning Feed (PRD §3, §7): vertical, full-screen, mixed micro-learning
/// cards. The app's main differentiator.
class LearningFeedScreen extends ConsumerWidget {
  const LearningFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final cards = ref.watch(feedControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Feed'),
        actions: [
          IconButton(
            tooltip: 'Yenilə',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(feedControllerProvider.notifier).refresh(),
          ),
        ],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Kontent yüklənmədi: $e')),
        data: (_) {
          if (cards.isEmpty) {
            return const Center(child: Text('Feed boşdur'));
          }
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: cards.length,
            itemBuilder: (context, i) => _FeedCardView(card: cards[i]),
          );
        },
      ),
    );
  }
}

class _FeedCardView extends StatelessWidget {
  const _FeedCardView({required this.card});
  final FeedCard card;

  @override
  Widget build(BuildContext context) {
    return switch (card) {
      LessonFeedCard c => _LessonCard(card: c),
      QuizFeedCard c => _QuizCard(card: c),
      FlashcardFeedCard c => _FlashcardCard(card: c),
      ScenarioFeedCard c => _ScenarioCard(card: c),
      TipFeedCard c => _TipCard(card: c),
      TreasureFeedCard c => _TreasureCard(card: c),
    };
  }
}

// --- shared shell -----------------------------------------------------------

class _CardShell extends ConsumerWidget {
  const _CardShell({
    required this.cardId,
    required this.kind,
    required this.color,
    required this.icon,
    required this.child,
  });

  final String cardId;
  final String kind;
  final Color color;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks =
        ref.watch(progressControllerProvider).value?.bookmarks ?? const {};
    final marked = bookmarks.contains(cardId);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.14), Colors.white],
          ),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(kind.toUpperCase(),
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        fontSize: 12)),
                const Spacer(),
                IconButton(
                  icon: Icon(
                      marked ? Icons.bookmark : Icons.bookmark_border,
                      color: color),
                  onPressed: () => ref
                      .read(progressControllerProvider.notifier)
                      .toggleBookmark(cardId),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: child),
            const SizedBox(height: 8),
            Center(
              child: Text('↑ növbəti kart üçün sürüşdür',
                  style: Theme.of(context).textTheme.labelSmall),
            ),
          ],
        ),
      ),
    );
  }
}

// --- lesson -----------------------------------------------------------------

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.card});
  final LessonFeedCard card;

  @override
  Widget build(BuildContext context) {
    final lesson = card.lesson;
    return _CardShell(
      cardId: card.id,
      kind: 'Lesson',
      color: AppColors.seed,
      icon: Icons.menu_book,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(lesson.title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('${lesson.estimatedMinutes} dəq • ${lesson.contentBlocks.length} blok',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push('/lesson/${lesson.id}'),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Dərsə keç'),
          ),
        ],
      ),
    );
  }
}

// --- quiz -------------------------------------------------------------------

class _QuizCard extends ConsumerStatefulWidget {
  const _QuizCard({required this.card});
  final QuizFeedCard card;

  @override
  ConsumerState<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends ConsumerState<_QuizCard> {
  int? _selected;

  void _answer(int i) {
    if (_selected != null) return;
    final q = widget.card.question;
    setState(() => _selected = i);
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: q.id,
          topic: q.topic,
          selectedIndex: i,
          isCorrect: q.isCorrect(i),
        );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.card.question;
    return _CardShell(
      cardId: widget.card.id,
      kind: 'Mini Quiz',
      color: AppColors.accent,
      icon: Icons.quiz,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.question,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            for (var i = 0; i < q.options.length; i++)
              _AnswerTile(
                text: q.options[i],
                state: _tileState(i),
                onTap: () => _answer(i),
              ),
            if (_selected != null) ...[
              const SizedBox(height: 12),
              Text(q.explanation,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  _TileState _tileState(int i) {
    if (_selected == null) return _TileState.idle;
    final q = widget.card.question;
    if (i == q.correctIndex) return _TileState.correct;
    if (i == _selected) return _TileState.wrong;
    return _TileState.idle;
  }
}

// --- scenario ---------------------------------------------------------------

class _ScenarioCard extends ConsumerStatefulWidget {
  const _ScenarioCard({required this.card});
  final ScenarioFeedCard card;

  @override
  ConsumerState<_ScenarioCard> createState() => _ScenarioCardState();
}

class _ScenarioCardState extends ConsumerState<_ScenarioCard> {
  int? _selected;

  void _answer(int i) {
    if (_selected != null) return;
    final sc = widget.card.scenario;
    setState(() => _selected = i);
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: sc.id,
          topic: 'scenario',
          selectedIndex: i,
          isCorrect: sc.isCorrect(i),
        );
  }

  @override
  Widget build(BuildContext context) {
    final sc = widget.card.scenario;
    return _CardShell(
      cardId: widget.card.id,
      kind: 'Scenario Lab',
      color: const Color(0xFF7C3AED),
      icon: Icons.account_tree,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sc.title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(sc.scenario,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            for (var i = 0; i < sc.options.length; i++)
              _AnswerTile(
                text: sc.options[i],
                state: _tileState(i),
                onTap: () => _answer(i),
              ),
            if (_selected != null) ...[
              const SizedBox(height: 12),
              Text(sc.explanation,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  _TileState _tileState(int i) {
    if (_selected == null) return _TileState.idle;
    final sc = widget.card.scenario;
    if (i == sc.correctIndex) return _TileState.correct;
    if (i == _selected) return _TileState.wrong;
    return _TileState.idle;
  }
}

// --- flashcard --------------------------------------------------------------

class _FlashcardCard extends StatefulWidget {
  const _FlashcardCard({required this.card});
  final FlashcardFeedCard card;

  @override
  State<_FlashcardCard> createState() => _FlashcardCardState();
}

class _FlashcardCardState extends State<_FlashcardCard> {
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final fc = widget.card.flashcard;
    return _CardShell(
      cardId: widget.card.id,
      kind: 'Flashcard',
      color: AppColors.success,
      icon: Icons.style,
      child: GestureDetector(
        onTap: () => setState(() => _flipped = !_flipped),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_flipped ? fc.back : fc.front,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              Text(_flipped ? 'önə qayıt' : 'cavabı gör — toxun',
                  style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

// --- tip --------------------------------------------------------------------

class _TipCard extends StatelessWidget {
  const _TipCard({required this.card});
  final TipFeedCard card;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      cardId: card.id,
      kind: card.title,
      color: const Color(0xFF0891B2),
      icon: Icons.tips_and_updates,
      child: Center(
        child: Text(card.body,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(height: 1.5)),
      ),
    );
  }
}

// --- treasure ---------------------------------------------------------------

class _TreasureCard extends ConsumerStatefulWidget {
  const _TreasureCard({required this.card});
  final TreasureFeedCard card;

  @override
  ConsumerState<_TreasureCard> createState() => _TreasureCardState();
}

class _TreasureCardState extends ConsumerState<_TreasureCard> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      cardId: widget.card.id,
      kind: 'Knowledge Chest',
      color: AppColors.accent,
      icon: Icons.card_giftcard,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_opened ? Icons.lock_open : Icons.lock,
                size: 64, color: AppColors.accent),
            const SizedBox(height: 16),
            if (_opened)
              Text('+${widget.card.xp} XP! 🎉',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold))
            else
              FilledButton(
                onPressed: () {
                  setState(() => _opened = true);
                  ref
                      .read(progressControllerProvider.notifier)
                      .awardXp(widget.card.xp);
                },
                child: const Text('Sandığı aç'),
              ),
          ],
        ),
      ),
    );
  }
}

// --- answer tile (shared by quiz + scenario) --------------------------------

enum _TileState { idle, correct, wrong }

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _TileState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = Theme.of(context).colorScheme.outlineVariant;
    Color? bg;
    IconData? icon;
    Color? iconColor;
    switch (state) {
      case _TileState.correct:
        border = AppColors.success;
        bg = AppColors.success.withValues(alpha: 0.12);
        icon = Icons.check_circle;
        iconColor = AppColors.success;
      case _TileState.wrong:
        border = AppColors.danger;
        bg = AppColors.danger.withValues(alpha: 0.12);
        icon = Icons.cancel;
        iconColor = AppColors.danger;
      case _TileState.idle:
        break;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg ?? Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(child: Text(text)),
              if (icon != null) Icon(icon, color: iconColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
