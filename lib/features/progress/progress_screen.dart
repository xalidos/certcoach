import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/gamification.dart';
import '../../core/models/progress.dart';
import '../../core/widgets/readiness_meter.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider).value;
    final readiness = ref.watch(readinessProvider);
    final level = ref.watch(levelProvider);
    final byTopic = progress?.accuracyByTopic() ?? const {};
    final earned = progress?.badges ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: ReadinessMeter(value: readiness, size: 140)),
          const SizedBox(height: 16),
          _LevelBar(level: level),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Stat(
                  label: 'Dərs',
                  value: '${progress?.completedLessons.length ?? 0}'),
              _Stat(label: 'Quiz', value: '${progress?.quizResults.length ?? 0}'),
              _Stat(
                label: 'Accuracy',
                value: '${((progress?.quizAccuracy ?? 0) * 100).round()}%',
              ),
              _Stat(label: 'Mock', value: '${progress?.mockExams.length ?? 0}'),
            ],
          ),
          const SizedBox(height: 24),
          _WeeklyAnalytics(progress: progress),
          const SizedBox(height: 24),
          Text('Mövzu üzrə güc (Weakness Hunter)',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (byTopic.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Hələ quiz cavablamısan? Burada zəif mövzular '
                    'görünəcək.'),
              ),
            )
          else
            for (final entry in byTopic.entries)
              _TopicBar(topic: entry.key, accuracy: entry.value),
          const SizedBox(height: 24),
          Text('Badges',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _BadgeWrap(earned: earned),
        ],
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.level});
  final LevelInfo level;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lvl ${level.level} • ${level.name}',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                Text('${level.currentXp}/${level.nextLevelXp} XP',
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: level.progress,
                minHeight: 8,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyAnalytics extends StatelessWidget {
  const _WeeklyAnalytics({required this.progress});
  final UserProgress? progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekly = p == null
        ? const <QuizResult>[]
        : p.quizResults.where((r) {
            final d = DateTime.tryParse(r.answeredAt);
            return d != null && d.isAfter(weekAgo);
          }).toList();
    final correct = weekly.where((r) => r.isCorrect).length;
    final acc = weekly.isEmpty ? 0 : (correct / weekly.length * 100).round();

    return Card(
      color: AppColors.seed.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18, color: AppColors.seed),
                const SizedBox(width: 8),
                Text('Bu həftə',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text('${weekly.length} sual həll etdin • accuracy $acc%'),
            const SizedBox(height: 4),
            Text(
              weekly.isEmpty
                  ? 'Bu həftə hələ aktivlik yoxdur — bir missiya başla!'
                  : acc >= 70
                      ? 'Əla gedişat! Bu tempi saxla.'
                      : 'Növbəti həftə zəif mövzulara fokuslan.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeWrap extends StatelessWidget {
  const _BadgeWrap({required this.earned});
  final Set<String> earned;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final b in kBadges)
          Opacity(
            opacity: earned.contains(b.id) ? 1 : 0.35,
            child: Container(
              width: 96,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: earned.contains(b.id)
                      ? AppColors.accent
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  Text(b.icon, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 4),
                  Text(b.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.topic, required this.accuracy});
  final String topic;
  final double accuracy;

  @override
  Widget build(BuildContext context) {
    final pct = (accuracy * 100).round();
    final color = accuracy >= 0.7
        ? AppColors.success
        : accuracy >= 0.5
            ? AppColors.accent
            : AppColors.danger;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(topic),
              Text('$pct%',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: accuracy.clamp(0.0, 1.0),
              minHeight: 8,
              valueColor: AlwaysStoppedAnimation(color),
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
