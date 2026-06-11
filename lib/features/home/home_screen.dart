import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/lesson.dart';
import '../../core/repositories/content_repository.dart';
import '../../core/services/mission_engine.dart';
import '../../core/widgets/readiness_meter.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Lesson? _nextLesson(ContentRepository repo, Set<String> done) {
    for (final section in repo.certification.sections) {
      for (final id in section.lessonIds) {
        if (!done.contains(id)) return repo.lesson(id);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final user = ref.watch(authControllerProvider).value;
    final progress = ref.watch(progressControllerProvider).value;
    final readiness = ref.watch(readinessProvider);
    final level = ref.watch(levelProvider);
    final mission = ref.watch(dailyMissionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Salam, ${user?.displayName ?? 'Learner'} 👋'),
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Kontent yüklənmədi: $e')),
        data: (repo) {
          final done = progress?.completedLessons ?? const {};
          final next = _nextLesson(repo, done);
          final cert = repo.certification;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ReadinessMeter(value: readiness),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(cert.code,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    StatChip(
                                      icon: Icons.local_fire_department,
                                      label: '${progress?.streak ?? 0} gün',
                                      color: AppColors.accent,
                                    ),
                                    StatChip(
                                      icon: Icons.bolt,
                                      label: '${progress?.xp ?? 0} XP',
                                      color: AppColors.seed,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Level bar
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Lvl ${level.level} • ${level.name}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge),
                              Text('${level.currentXp}/${level.nextLevelXp} XP',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall),
                            ],
                          ),
                          const SizedBox(height: 6),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _MissionCard(mission: mission),
              const SizedBox(height: 16),
              if (next != null)
                _ContinueCard(lesson: next)
              else
                const Card(
                  child: ListTile(
                    leading:
                        Icon(Icons.celebration, color: AppColors.success),
                    title: Text('Bütün dərslər bitdi! 🎉'),
                    subtitle: Text('Quiz və təkrarla möhkəmləndir.'),
                  ),
                ),
              const SizedBox(height: 20),
              Text('Practice',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const _PracticeGrid(),
            ],
          );
        },
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission});
  final List<MissionItem> mission;

  @override
  Widget build(BuildContext context) {
    final doneCount = mission.where((m) => m.done).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.flag, color: AppColors.seed),
                const SizedBox(width: 8),
                Text('Bugünkü Missiya',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('$doneCount/${mission.length}',
                    style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in mission)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              item.done
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 18,
                              color: item.done
                                  ? AppColors.success
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(width: 8),
                            Text(item.label),
                          ],
                        ),
                        Text('${item.current}/${item.target}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: item.progress,
                        minHeight: 5,
                        color: item.done
                            ? AppColors.success
                            : AppColors.seed,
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

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/lesson/${lesson.id}'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Davam et',
                        style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(height: 4),
                    Text(lesson.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${lesson.estimatedMinutes} dəq'),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill,
                  size: 40, color: AppColors.seed),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeGrid extends StatelessWidget {
  const _PracticeGrid();

  static const _items = [
    (_PI('Flashcards', Icons.style, '/flashcards', AppColors.success)),
    (_PI('Mock Exam', Icons.assignment, '/mock-exam', AppColors.seed)),
    (_PI('Battle', Icons.bolt, '/battle', AppColors.accent)),
    (_PI('Scenario Labs', Icons.account_tree, '/scenario-labs',
        Color(0xFF7C3AED))),
    (_PI('Skill Tree', Icons.park, '/skill-tree', AppColors.success)),
    (_PI('Architecture', Icons.architecture, '/architecture',
        Color(0xFF0891B2))),
    (_PI('Career', Icons.timeline, '/career', AppColors.accent)),
    (_PI('Mistakes', Icons.replay_circle_filled, '/review-mistakes',
        AppColors.danger)),
    (_PI('Saved', Icons.bookmark, '/saved', Color(0xFFDB2777))),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.95,
      children: [
        for (final item in _items)
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push(item.route),
            child: Container(
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: item.color.withValues(alpha: 0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: item.color, size: 28),
                  const SizedBox(height: 8),
                  Text(item.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PI {
  const _PI(this.label, this.icon, this.route, this.color);
  final String label;
  final IconData icon;
  final String route;
  final Color color;
}
