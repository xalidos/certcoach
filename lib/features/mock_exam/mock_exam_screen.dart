import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/mock_exam_result.dart';
import '../../core/models/question.dart';
import '../../core/services/practice_engine.dart';
import '../../core/widgets/question_card.dart';

/// Mock Exam simulator (PRD §12): timer, flag, review, scored result with
/// per-topic breakdown saved to progress.
class MockExamScreen extends ConsumerStatefulWidget {
  const MockExamScreen({super.key});

  @override
  ConsumerState<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends ConsumerState<MockExamScreen> {
  static const _engine = PracticeEngine();

  List<PresentedQuestion> _questions = const [];
  final Map<int, QuestionAnswer> _answers = {};
  double _passThreshold = 0.7;
  final Set<int> _flags = {};
  int _index = 0;
  int _remaining = 0;
  Timer? _timer;
  DateTime? _startedAt;
  MockExamResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    final repo = ref.read(contentLoadProvider).value;
    if (repo == null) return;
    final cert = repo.certification;
    final config = cert.exam;
    final picked = _engine.mockSelection(
      pool: repo.allQuestions,
      sectionOf: (q) {
        final lessonId = repo.lessonIdOfQuestion(q.id);
        return lessonId == null ? null : cert.sectionOfLesson(lessonId)?.id;
      },
      count: config.questionCount,
    );
    setState(() {
      _questions = _engine.present(picked);
      _remaining = _engine.examSeconds(config, picked.length);
      _passThreshold = config.passThreshold;
      _startedAt = DateTime.now();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        _submit();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _submit() {
    _timer?.cancel();
    var correct = 0;
    var earned = 0.0;
    var max = 0.0;
    final topicTotal = <String, double>{};
    final topicEarned = <String, double>{};
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i].question;
      final ans = _answers[i] ?? const QuestionAnswer();
      final s = q.score(ans);
      max += q.points;
      earned += s * q.points;
      topicTotal[q.topic] = (topicTotal[q.topic] ?? 0) + q.points;
      topicEarned[q.topic] = (topicEarned[q.topic] ?? 0) + s * q.points;
      if (q.isFullyCorrect(ans)) correct++;
    }
    final breakdown = {
      for (final t in topicTotal.keys)
        t: (topicEarned[t] ?? 0) / topicTotal[t]!,
    };
    final result = MockExamResult(
      examId: 'mock-${_startedAt?.millisecondsSinceEpoch ?? 0}',
      score: correct,
      totalQuestions: _questions.length,
      startedAt: _startedAt?.toIso8601String() ?? '',
      finishedAt: DateTime.now().toIso8601String(),
      topicBreakdown: breakdown,
      earnedPoints: earned,
      maxPoints: max,
      passThreshold: _passThreshold,
    );
    ref.read(progressControllerProvider.notifier).recordMockExam(result);
    setState(() => _result = result);
  }

  Future<void> _confirmSubmit() async {
    final unanswered = _questions.length -
        _answers.values.where((a) => !a.isEmpty).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İmtahanı bitir?'),
        content: Text(unanswered > 0
            ? '$unanswered sual cavabsızdır. Yenə də bitirilsin?'
            : 'Bütün suallar cavablanıb.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Geri')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Bitir')),
        ],
      ),
    );
    if (ok ?? false) _submit();
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) return _ResultView(result: _result!);
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final pq = _questions[_index];
    final q = pq.question;
    return Scaffold(
      appBar: AppBar(
        title: Text('Mock Exam  ${_index + 1}/${_questions.length}'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  Icon(Icons.timer,
                      size: 18,
                      color: _remaining < 60 ? AppColors.danger : null),
                  const SizedBox(width: 4),
                  Text(_clock,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              _remaining < 60 ? AppColors.danger : null)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(q.learningGoal,
                  style: Theme.of(context).textTheme.labelSmall),
              IconButton(
                icon: Icon(_flags.contains(_index)
                    ? Icons.flag
                    : Icons.flag_outlined),
                color: AppColors.accent,
                onPressed: () => setState(() {
                  if (!_flags.add(_index)) _flags.remove(_index);
                }),
              ),
            ],
          ),
          QuestionCard(
            question: q,
            order: pq.order,
            answer: _answers[_index] ?? const QuestionAnswer(),
            onChanged: (a) => setState(() => _answers[_index] = a),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: _index > 0 ? () => setState(() => _index--) : null,
              child: const Icon(Icons.chevron_left),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _index < _questions.length - 1
                  ? FilledButton(
                      onPressed: () => setState(() => _index++),
                      child: const Text('Növbəti'),
                    )
                  : FilledButton(
                      onPressed: _confirmSubmit,
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success),
                      child: const Text('İmtahanı bitir'),
                    ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _openGrid(context),
              child: const Icon(Icons.grid_view),
            ),
          ],
        ),
      ),
    );
  }

  void _openGrid(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _questions.length; i++)
              ChoiceChip(
                label: Text('${i + 1}'),
                selected: _index == i,
                avatar: _flags.contains(i)
                    ? const Icon(Icons.flag, size: 14, color: AppColors.accent)
                    : !(_answers[i]?.isEmpty ?? true)
                        ? const Icon(Icons.check,
                            size: 14, color: AppColors.success)
                        : null,
                onSelected: (_) {
                  setState(() => _index = i);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.result});
  final MockExamResult result;

  @override
  Widget build(BuildContext context) {
    final pct = (result.accuracy * 100).round();
    final weak = result.topicBreakdown.entries
        .where((e) => e.value < result.passThreshold)
        .map((e) => e.key)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('İmtahan nəticəsi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Icon(result.passed ? Icons.emoji_events : Icons.refresh,
                    size: 64,
                    color: result.passed
                        ? AppColors.accent
                        : AppColors.seed),
                const SizedBox(height: 8),
                Text('$pct%',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                Text('${result.score} / ${result.totalQuestions} düz'),
                Text(result.passed ? 'Keçdin ✓' : 'Bir az da çalış',
                    style: TextStyle(
                        color: result.passed
                            ? AppColors.success
                            : AppColors.danger,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Mövzu üzrə nəticə',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (final e in result.topicBreakdown.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key),
                      Text('${(e.value * 100).round()}%'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: e.value,
                      minHeight: 7,
                      color: e.value >= result.passThreshold
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
          if (weak.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: AppColors.danger.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Zəif mövzular',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(weak.join(', ')),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.go('/home'),
            child: const Text('Ana səhifəyə qayıt'),
          ),
        ],
      ),
    );
  }
}
