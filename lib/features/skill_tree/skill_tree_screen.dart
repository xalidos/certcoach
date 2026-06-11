import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/certification.dart';

/// Skill Tree (PRD §15): topics shown as an unlocking game tree. A section
/// unlocks when the previous one's lessons are complete; a Boss Fight (§16)
/// marks it mastered.
class SkillTreeScreen extends ConsumerWidget {
  const SkillTreeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final progress = ref.watch(progressControllerProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Skill Tree')),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xəta: $e')),
        data: (repo) {
          final cert = repo.certification;
          final done = progress?.completedLessons ?? const {};
          final acc = progress?.accuracyByTopic() ?? const {};

          bool sectionDone(CertSection s) =>
              s.lessonIds.isNotEmpty &&
              s.lessonIds.every(done.contains);

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: cert.sections.length,
            itemBuilder: (context, i) {
              final section = cert.sections[i];
              final unlocked =
                  i == 0 || sectionDone(cert.sections[i - 1]);
              final mastered =
                  sectionDone(section) && (acc[section.id] ?? 0) >= 0.8;
              final lessonsDone =
                  section.lessonIds.where(done.contains).length;
              return _SectionNode(
                index: i + 1,
                title: section.title,
                subtitle: '$lessonsDone/${section.lessonIds.length} dərs',
                isLast: i == cert.sections.length - 1,
                unlocked: unlocked,
                mastered: mastered,
                onBoss: unlocked
                    ? () => context.push('/boss/${section.id}')
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}

class _SectionNode extends StatelessWidget {
  const _SectionNode({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.isLast,
    required this.unlocked,
    required this.mastered,
    required this.onBoss,
  });

  final int index;
  final String title;
  final String subtitle;
  final bool isLast;
  final bool unlocked;
  final bool mastered;
  final VoidCallback? onBoss;

  @override
  Widget build(BuildContext context) {
    final color = mastered
        ? AppColors.success
        : unlocked
            ? AppColors.seed
            : Theme.of(context).colorScheme.outline;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color,
                child: Icon(
                  mastered
                      ? Icons.workspace_premium
                      : unlocked
                          ? Icons.lock_open
                          : Icons.lock,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 3, color: color.withValues(alpha: 0.4)),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(unlocked ? subtitle : 'Əvvəlki bölməni bitir',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 10),
                      if (mastered)
                        const Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: AppColors.success, size: 18),
                            SizedBox(width: 6),
                            Text('Mastered'),
                          ],
                        )
                      else if (unlocked)
                        FilledButton.icon(
                          onPressed: onBoss,
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(42)),
                          icon: const Icon(Icons.sports_martial_arts, size: 18),
                          label: const Text('Boss Fight'),
                        )
                      else
                        const Text('🔒 Kilidli'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
