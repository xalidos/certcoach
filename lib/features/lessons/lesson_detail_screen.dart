import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/content_block.dart';
import '../../core/models/enums.dart';
import '../../core/models/lesson.dart';
import '../../core/widgets/interactive_diagram.dart';
import '../../core/widgets/note_image.dart';

class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    final progress = ref.watch(progressControllerProvider).value;

    return content.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Xəta: $e'))),
      data: (repo) {
        final lesson = repo.lesson(lessonId);
        if (lesson == null) {
          return const Scaffold(
            body: Center(child: Text('Dərs tapılmadı')),
          );
        }
        final completed =
            progress?.completedLessons.contains(lessonId) ?? false;
        return Scaffold(
          appBar: AppBar(title: Text(lesson.title)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              Text('${lesson.estimatedMinutes} dəq oxuma',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 12),
              for (final block in lesson.contentBlocks) ...[
                _ContentBlockView(block: block),
                const SizedBox(height: 12),
              ],
            ],
          ),
          bottomSheet: _LessonActions(lesson: lesson, completed: completed),
        );
      },
    );
  }
}

class _ContentBlockView extends StatelessWidget {
  const _ContentBlockView({required this.block});
  final ContentBlock block;

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case ContentBlockType.text:
        return Text(block.text ?? '',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5));
      case ContentBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(block.text ?? '',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold, color: AppColors.seed)),
        );
      case ContentBlockType.note:
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.tips_and_updates,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Exam Tip',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.accent)),
                    const SizedBox(height: 4),
                    Text(block.text ?? '',
                        style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
      case ContentBlockType.example:
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: AppColors.success, size: 20),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(block.text ?? '',
                      style: const TextStyle(height: 1.4))),
            ],
          ),
        );
      case ContentBlockType.term:
        return _TermBlock(block: block);
      case ContentBlockType.diagram:
        return InteractiveDiagram(diagramId: block.diagramId ?? '');
      case ContentBlockType.image:
        final asset = block.image;
        if (asset == null || asset.isEmpty) return const SizedBox.shrink();
        return NoteImage(asset: asset, caption: block.text);
      case ContentBlockType.unknown:
        return const SizedBox.shrink();
    }
  }
}

/// Explain Like I'm 5 (PRD §26): pre-written simple analogies for hard terms.
const _analogies = <String, String>{
  'IaaS': 'IaaS = öz evini tikmək. Hər şeyi sən idarə edirsən.',
  'PaaS': 'PaaS = kirayə ofis. Bina hazırdır, sən sadəcə işləyirsən.',
  'SaaS': 'SaaS = hotel otağı. Hər şey hazır, sadəcə istifadə edirsən.',
  'Region': 'Region = şəhər. Datacenter-lər orada yerləşir.',
  'Availability Zone': 'AZ = şəhərdəki ayrı binalar. Biri yansa, digəri işləyir.',
  'Resource Group': 'Resource Group = qovluq. Faylları (resursları) bir yerdə saxlayır.',
  'Azure VM': 'VM = kirayə kompüter. Tam nəzarət səndə.',
  'App Service': 'App Service = hazır mətbəx. Yeməyi (kodu) gətir, bişir.',
  'Blob Storage': 'Blob Storage = anbar. Şəkil, video ucuz yığılır.',
  'RBAC': 'RBAC = açar dəsti. Hər kəsə yalnız öz qapısının açarı.',
  'Azure Policy': 'Policy = ev qaydaları. "Yalnız bu region" kimi qaydalar qoyur.',
  'Cost Management': 'Cost Management = xərc dəftəri. Nə qədər xərclədiyini izləyir.',
};

class _TermBlock extends StatefulWidget {
  const _TermBlock({required this.block});
  final ContentBlock block;

  @override
  State<_TermBlock> createState() => _TermBlockState();
}

class _TermBlockState extends State<_TermBlock> {
  bool _simplified = false;

  @override
  Widget build(BuildContext context) {
    final term = widget.block.term ?? '';
    final analogy = _analogies[term];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bookmark, size: 18, color: AppColors.seed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(term,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                if (analogy != null)
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _simplified = !_simplified),
                    icon: const Icon(Icons.child_care, size: 16),
                    label: const Text('Simplify'),
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(widget.block.definition ?? ''),
            if (_simplified && analogy != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🧒 ', style: TextStyle(fontSize: 16)),
                    Expanded(
                        child: Text(analogy,
                            style: const TextStyle(height: 1.3))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonActions extends ConsumerWidget {
  const _LessonActions({required this.lesson, required this.completed});
  final Lesson lesson;
  final bool completed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasQuiz = lesson.quizIds.isNotEmpty;
    // Certifications without gamification use the practice engine, which
    // handles every question type and the repeat logic.
    final gamified = ref.watch(certificationProvider)?.gamification ?? true;
    final quizRoute = gamified
        ? '/lesson/${lesson.id}/quiz'
        : '/practice?scope=lesson&id=${lesson.id}&count=${lesson.quizIds.length}';
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: completed
                  ? null
                  : () async {
                      await ref
                          .read(progressControllerProvider.notifier)
                          .completeLesson(lesson.id);
                      if (context.mounted) context.pop();
                    },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(completed
                  ? (gamified ? 'Tamamlandı ✓' : 'Keçdim ✓')
                  : (gamified ? 'Dərsi tamamla' : 'Keçdim')),
            ),
          ),
          if (hasQuiz) ...[
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => context.push(quizRoute),
                child: Text(gamified ? 'Quizə keç' : 'Test et'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
