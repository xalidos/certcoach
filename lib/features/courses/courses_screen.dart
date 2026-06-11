import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final progress = ref.watch(progressControllerProvider).value;
    final done = progress?.completedLessons ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xəta: $e')),
        data: (repo) {
          final cert = repo.certification;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(cert.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(cert.description,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              for (final section in cert.sections) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(section.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Card(
                  child: Column(
                    children: [
                      for (final lessonId in section.lessonIds)
                        Builder(builder: (context) {
                          final lesson = repo.lesson(lessonId);
                          if (lesson == null) return const SizedBox.shrink();
                          final completed = done.contains(lessonId);
                          return ListTile(
                            leading: Icon(
                              completed
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: completed
                                  ? AppColors.success
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            title: Text(lesson.title),
                            subtitle: Text('${lesson.estimatedMinutes} dəq • '
                                '${lesson.quizIds.length} quiz'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/lesson/$lessonId'),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
