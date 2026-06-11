import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/scenario.dart';

/// Scenario Labs (PRD §13): real-world decision questions that build architect
/// thinking. Answers feed the quiz/weakness pipeline under the 'scenario' topic.
class ScenarioLabsScreen extends ConsumerWidget {
  const ScenarioLabsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Scenario Labs')),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xəta: $e')),
        data: (repo) {
          final scenarios = repo.allScenarios;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scenarios.length,
            itemBuilder: (context, i) => _ScenarioTile(scenario: scenarios[i]),
          );
        },
      ),
    );
  }
}

class _ScenarioTile extends ConsumerStatefulWidget {
  const _ScenarioTile({required this.scenario});
  final Scenario scenario;

  @override
  ConsumerState<_ScenarioTile> createState() => _ScenarioTileState();
}

class _ScenarioTileState extends ConsumerState<_ScenarioTile> {
  int? _selected;

  void _answer(int i) {
    if (_selected != null) return;
    final sc = widget.scenario;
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
    final sc = widget.scenario;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_tree, color: Color(0xFF7C3AED)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(sc.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(sc.scenario),
            const SizedBox(height: 12),
            for (var i = 0; i < sc.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _answer(i),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _bg(i),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border(context, i), width: 1.5),
                    ),
                    child: Text(sc.options[i]),
                  ),
                ),
              ),
            if (_selected != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(sc.explanation,
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
          ],
        ),
      ),
    );
  }

  Color? _bg(int i) {
    if (_selected == null) return Colors.white;
    if (i == widget.scenario.correctIndex) {
      return AppColors.success.withValues(alpha: 0.12);
    }
    if (i == _selected) return AppColors.danger.withValues(alpha: 0.12);
    return Colors.white;
  }

  Color _border(BuildContext context, int i) {
    if (_selected == null) {
      return Theme.of(context).colorScheme.outlineVariant;
    }
    if (i == widget.scenario.correctIndex) return AppColors.success;
    if (i == _selected) return AppColors.danger;
    return Theme.of(context).colorScheme.outlineVariant;
  }
}
