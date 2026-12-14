import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/question.dart';

/// Boss Fight (PRD §16): a mastery challenge over one section. 3 lives; a wrong
/// answer costs a life. Survive all questions to win XP.
class BossFightScreen extends ConsumerStatefulWidget {
  const BossFightScreen({super.key, required this.sectionId});
  final String sectionId;

  @override
  ConsumerState<BossFightScreen> createState() => _BossFightScreenState();
}

class _BossFightScreenState extends ConsumerState<BossFightScreen> {
  List<Question> _questions = const [];
  int _index = 0;
  int _lives = 3;
  int? _selected;
  bool _loaded = false;
  bool _over = false;
  bool _won = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final repo = ref.read(contentLoadProvider).value;
    if (repo != null) {
      _questions = repo.singleChoiceQuestions
          .where((q) => q.topic == widget.sectionId)
          .toList()
        ..shuffle();
      _loaded = true;
    }
  }

  void _answer(int i) {
    if (_selected != null) return;
    final q = _questions[_index];
    final correct = q.isCorrect(i);
    setState(() {
      _selected = i;
      if (!correct) _lives--;
    });
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: q.id,
          topic: q.topic,
          selectedIndex: i,
          isCorrect: correct,
        );
    if (_lives <= 0) {
      _finish(false);
    }
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finish(true);
    } else {
      setState(() {
        _index++;
        _selected = null;
      });
    }
  }

  void _finish(bool won) {
    setState(() {
      _over = true;
      _won = won;
    });
    if (won) {
      ref.read(progressControllerProvider.notifier).awardXp(100);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Boss Fight')),
        body: const Center(child: Text('Bu bölmədə kifayət sual yoxdur')),
      );
    }
    if (_over) return _resultView(context);

    final q = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boss Fight'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Row(
                children: List.generate(
                  3,
                  (i) => Icon(
                    i < _lives ? Icons.favorite : Icons.favorite_border,
                    color: AppColors.danger,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text('${_index + 1}/${_questions.length}',
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 12),
          Text(q.question,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _answer(i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _bg(i),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _border(context, i), width: 1.5),
                  ),
                  child: Text(q.options[i]),
                ),
              ),
            ),
          if (_selected != null) ...[
            const SizedBox(height: 8),
            Text(q.explanation,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _next,
              child: Text(
                  _index + 1 >= _questions.length ? 'Bitir' : 'Növbəti'),
            ),
          ],
        ],
      ),
    );
  }

  Color? _bg(int i) {
    if (_selected == null) return Colors.white;
    if (i == _questions[_index].correctIndex) {
      return AppColors.success.withValues(alpha: 0.12);
    }
    if (i == _selected) return AppColors.danger.withValues(alpha: 0.12);
    return Colors.white;
  }

  Color _border(BuildContext context, int i) {
    if (_selected == null) return Theme.of(context).colorScheme.outlineVariant;
    if (i == _questions[_index].correctIndex) return AppColors.success;
    if (i == _selected) return AppColors.danger;
    return Theme.of(context).colorScheme.outlineVariant;
  }

  Widget _resultView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Boss Fight')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_won ? Icons.workspace_premium : Icons.sentiment_dissatisfied,
                size: 72,
                color: _won ? AppColors.success : AppColors.danger),
            const SizedBox(height: 12),
            Text(_won ? 'Boss məğlub oldu! +100 XP 🎉' : 'Canlar bitdi',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Skill Tree-yə qayıt'),
            ),
          ],
        ),
      ),
    );
  }
}
