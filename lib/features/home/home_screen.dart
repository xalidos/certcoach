import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/cert_catalog.dart';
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
        actions: const [CertSwitcher()],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Kontent yüklənmədi: $e')),
        data: (repo) {
          final done = progress?.completedLessons ?? const {};
          final next = _nextLesson(repo, done);
          final cert = repo.certification;
          if (!cert.gamification) {
            return _FocusHome(
              certCode: cert.code,
              readiness: readiness,
              next: next,
              doneCount: done.length,
              lessonCount: cert.lessonCount,
              hasNotes: cert.notes.isNotEmpty,
            );
          }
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
                                Text(
                                  cert.code,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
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
                              Text(
                                'Lvl ${level.level} • ${level.name}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              Text(
                                '${level.currentXp}/${level.nextLevelXp} XP',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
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
                    leading: Icon(Icons.celebration, color: AppColors.success),
                    title: Text('Bütün dərslər bitdi! 🎉'),
                    subtitle: Text('Quiz və təkrarla möhkəmləndir.'),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Practice',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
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
                Text(
                  'Bugünkü Missiya',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$doneCount/${mission.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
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
                        Text(
                          '${item.current}/${item.target}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: item.progress,
                        minHeight: 5,
                        color: item.done ? AppColors.success : AppColors.seed,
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
                    Text(
                      'Davam et',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${lesson.estimatedMinutes} dəq'),
                  ],
                ),
              ),
              const Icon(
                Icons.play_circle_fill,
                size: 40,
                color: AppColors.seed,
              ),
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
    (_PI(
      'Scenario Labs',
      Icons.account_tree,
      '/scenario-labs',
      Color(0xFF7C3AED),
    )),
    (_PI('Skill Tree', Icons.park, '/skill-tree', AppColors.success)),
    (_PI(
      'Architecture',
      Icons.architecture,
      '/architecture',
      Color(0xFF0891B2),
    )),
    (_PI('Career', Icons.timeline, '/career', AppColors.accent)),
    (_PI(
      'Mistakes',
      Icons.replay_circle_filled,
      '/review-mistakes',
      AppColors.danger,
    )),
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
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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

/// AppBar action that shows the current certification and lets the user
/// switch. Content and progress reload for the chosen certification.
class CertSwitcher extends ConsumerWidget {
  const CertSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(selectedCertificationProvider);
    final option = certCatalog.firstWhere(
      (c) => c.id == current,
      orElse: () => certCatalog.first,
    );
    return TextButton.icon(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Sertifikat seç',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              for (final c in certCatalog)
                ListTile(
                  leading: Icon(
                    c.id == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(c.code),
                  subtitle: Text(c.title),
                  onTap: () {
                    ref
                        .read(selectedCertificationProvider.notifier)
                        .select(c.id);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
      icon: const Icon(Icons.swap_horiz),
      label: Text(option.code),
    );
  }
}

/// Home for certifications without gamification (e.g. CPSA-F): read the
/// next lesson, then test only what was covered.
class _FocusHome extends StatelessWidget {
  const _FocusHome({
    required this.certCode,
    required this.readiness,
    required this.next,
    required this.doneCount,
    required this.lessonCount,
    this.hasNotes = false,
  });

  final String certCode;
  final double readiness;
  final Lesson? next;
  final int doneCount;
  final int lessonCount;
  final bool hasNotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                ReadinessMeter(value: readiness),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        certCode,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('$doneCount / $lessonCount mövzu keçilib'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: AppColors.seed.withValues(alpha: 0.08),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            leading: const Icon(Icons.today, color: AppColors.seed, size: 32),
            title: const Text(
              'Bugünkü test',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              doneCount == 0
                  ? 'Əvvəl bir dərs oxu və "Keçdim" bas.'
                  : 'Keçdiyin mövzulardan 15 sual',
            ),
            trailing: const Icon(
              Icons.play_circle_fill,
              color: AppColors.seed,
              size: 36,
            ),
            onTap: doneCount == 0
                ? null
                : () => context.push('/practice?scope=covered&count=15'),
          ),
        ),
        const SizedBox(height: 12),
        if (next != null)
          _ContinueCard(lesson: next!)
        else
          const Card(
            child: ListTile(
              leading: Icon(Icons.celebration, color: AppColors.success),
              title: Text('Bütün mövzular keçilib'),
              subtitle: Text('İndi mock exam ilə yoxla.'),
            ),
          ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            const _FocusTile('Test', Icons.quiz, '/practice', AppColors.seed),
            const _FocusTile(
              'Səhvlərim',
              Icons.replay_circle_filled,
              '/practice?scope=mistakes&count=20',
              AppColors.danger,
            ),
            const _FocusTile(
              'Mock Exam',
              Icons.assignment,
              '/mock-exam',
              AppColors.accent,
            ),
            const _FocusTile(
              'Mövzular',
              Icons.menu_book,
              '/courses',
              AppColors.success,
              go: true,
            ),
            if (hasNotes)
              const _FocusTile(
                'Kitab qeydləri',
                Icons.auto_stories,
                '/notes',
                AppColors.seed,
              ),
          ],
        ),
      ],
    );
  }
}

class _FocusTile extends StatelessWidget {
  const _FocusTile(
    this.label,
    this.icon,
    this.route,
    this.color, {
    this.go = false,
  });
  final String label;
  final IconData icon;
  final String route;
  final Color color;
  final bool go;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => go ? context.go(route) : context.push(route),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
