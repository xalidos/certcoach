import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/question.dart';
import '../../core/widgets/option_tile.dart';

/// Review Mistakes (PRD §18 companion): replays every question whose latest
/// answer was wrong. Answering correctly here removes it from the pool.
class ReviewMistakesScreen extends ConsumerStatefulWidget {
  const ReviewMistakesScreen({super.key});

  @override
  ConsumerState<ReviewMistakesScreen> createState() =>
      _ReviewMistakesScreenState();
}

class _ReviewMistakesScreenState extends ConsumerState<ReviewMistakesScreen> {
  // Snapshot taken once so recording answers mid-run doesn't reshuffle the deck.
  late final List<Question> _questions;
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _fixedCount = 0;

  @override
  void initState() {
    super.initState();
    _questions = ref.read(mistakeQuestionsProvider);
  }

  void _select(Question q, int i) {
    if (_answered) return;
    setState(() {
      _selected = i;
      _answered = true;
      if (q.isCorrect(i)) _fixedCount++;
    });
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: q.id,
          topic: q.topic,
          selectedIndex: i,
          isCorrect: q.isCorrect(i),
        );
  }

  void _next() {
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  OptionState _optionState(Question q, int i) {
    if (!_answered) return OptionState.idle;
    if (i == q.correctIndex) return OptionState.correct;
    if (i == _selected) return OptionState.wrong;
    return OptionState.idle;
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Səhvlərim')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.task_alt, size: 72, color: AppColors.success),
              const SizedBox(height: 16),
              Text('Səhv sual yoxdur 🎉',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Bütün səhvlərini düzəltmisən.'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Geri'),
              ),
            ],
          ),
        ),
      );
    }
    if (_index >= _questions.length) {
      return _MistakeResultView(
        fixed: _fixedCount,
        total: _questions.length,
      );
    }
    final q = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Səhvlərim  ${_index + 1}/${_questions.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.replay, size: 16, color: AppColors.danger),
                const SizedBox(width: 6),
                Text('Əvvəl səhv cavablamısan • ${q.topic}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.danger)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(q.question,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          for (var i = 0; i < q.options.length; i++)
            OptionTile(
              text: q.options[i],
              state: _optionState(q, i),
              onTap: () => _select(q, i),
            ),
          if (_answered) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.isCorrect(_selected!)
                        ? 'Düzəltdin ✓'
                        : 'Yenə səhvdir ✗',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: q.isCorrect(_selected!)
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(q.explanation),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: Text(_index + 1 >= _questions.length
                  ? 'Nəticəyə bax'
                  : 'Növbəti'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MistakeResultView extends ConsumerWidget {
  const _MistakeResultView({required this.fixed, required this.total});
  final int fixed;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = ref.watch(mistakeQuestionsProvider).length;
    final allFixed = remaining == 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Nəticə')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(allFixed ? Icons.emoji_events : Icons.refresh,
                size: 72,
                color: allFixed ? AppColors.accent : AppColors.seed),
            const SizedBox(height: 16),
            Text('$fixed / $total düzəldildi',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              allFixed
                  ? 'Bütün səhvlər təmizləndi! 🎉'
                  : '$remaining səhv qalır',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  if (!allFixed)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context.pushReplacement(
                            '/review-mistakes'),
                        icon: const Icon(Icons.replay),
                        label: const Text('Yenidən cəhd et'),
                      ),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('Ana səhifəyə qayıt'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
