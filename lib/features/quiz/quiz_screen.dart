import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/question.dart';
import '../../core/widgets/option_tile.dart';

/// Quiz Engine UI (PRD §11): one question at a time, explanation after each
/// answer, results recorded to the Progress engine.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.lessonId});
  final String lessonId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _correctCount = 0;

  void _select(Question q, int i) {
    if (_answered) return;
    setState(() {
      _selected = i;
      _answered = true;
      if (q.isCorrect(i)) _correctCount++;
    });
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: q.id,
          topic: q.topic,
          selectedIndex: i,
          isCorrect: q.isCorrect(i),
        );
  }

  void _next(int total) {
    if (_index + 1 >= total) {
      setState(() => _index = total); // -> results
    } else {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentLoadProvider);

    return content.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Xəta: $e'))),
      data: (repo) {
        final lesson = repo.lesson(widget.lessonId);
        final questions =
            lesson == null ? <Question>[] : repo.singleChoiceQuestionsForLesson(lesson);
        if (questions.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Bu dərsdə quiz yoxdur')),
          );
        }
        if (_index >= questions.length) {
          return _ResultView(
            correct: _correctCount,
            total: questions.length,
          );
        }
        final q = questions[_index];
        return Scaffold(
          appBar: AppBar(
            title: Text('Quiz  ${_index + 1}/${questions.length}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              LinearProgressIndicator(
                value: (_index + 1) / questions.length,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 20),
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
                        q.isCorrect(_selected!) ? 'Düzdür ✓' : 'Səhvdir ✗',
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
                  onPressed: () => _next(questions.length),
                  child: Text(_index + 1 >= questions.length
                      ? 'Nəticəyə bax'
                      : 'Növbəti'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  OptionState _optionState(Question q, int i) {
    if (!_answered) return OptionState.idle;
    if (i == q.correctIndex) return OptionState.correct;
    if (i == _selected) return OptionState.wrong;
    return OptionState.idle;
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.correct, required this.total});
  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (correct / total * 100).round();
    final passed = pct >= 70;
    return Scaffold(
      appBar: AppBar(title: const Text('Nəticə')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(passed ? Icons.emoji_events : Icons.refresh,
                size: 72,
                color: passed ? AppColors.accent : AppColors.seed),
            const SizedBox(height: 16),
            Text('$correct / $total düz',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text('$pct%', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Ana səhifəyə qayıt'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
