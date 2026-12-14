import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/question.dart';
import '../../core/repositories/content_repository.dart';
import '../../core/services/practice_engine.dart';
import '../../core/widgets/question_card.dart';

/// Practice tests drawn only from lessons the user has marked as done.
/// With [count] null the screen first shows a setup step (scope + size).
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({
    super.key,
    this.scope = PracticeScope.covered,
    this.scopeId,
    this.count,
  });

  final PracticeScope scope;
  final String? scopeId;
  final int? count;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  static const _engine = PracticeEngine();
  static const _sizes = [10, 20, 40];

  late PracticeFilter _filter;
  late int _size;
  bool _running = false;

  List<PresentedQuestion> _set = const [];
  int _index = 0;
  QuestionAnswer _answer = const QuestionAnswer();
  bool _checked = false;
  double _earned = 0;
  int _fullyCorrect = 0;
  final List<String> _missed = [];

  @override
  void initState() {
    super.initState();
    _filter = PracticeFilter(widget.scope, widget.scopeId);
    _size = widget.count ?? 10;
    if (widget.count != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  List<Question> _pool(ContentRepository repo) {
    final progress = ref.read(progressControllerProvider).value;
    if (progress == null) return const [];
    return _engine.pool(
      lessons: repo.allLessons,
      lookup: repo.question,
      progress: progress,
      filter: _filter,
    );
  }

  void _start() {
    final repo = ref.read(contentLoadProvider).value;
    final progress = ref.read(progressControllerProvider).value;
    if (repo == null || progress == null) return;
    final picked = _engine.pick(
      pool: _pool(repo),
      progress: progress,
      count: _size,
    );
    setState(() {
      _set = _engine.present(picked);
      _index = 0;
      _answer = const QuestionAnswer();
      _checked = false;
      _earned = 0;
      _fullyCorrect = 0;
      _missed.clear();
      _running = true;
    });
  }

  void _check() {
    final q = _set[_index].question;
    final score = q.score(_answer);
    final full = q.isFullyCorrect(_answer);
    ref.read(progressControllerProvider.notifier).recordQuizResult(
          quizId: q.id,
          topic: q.topic,
          selectedIndex: _answer.selected.length == 1 ? _answer.selected.first : -1,
          isCorrect: full,
          score: score,
        );
    setState(() {
      _checked = true;
      _earned += score;
      if (full) {
        _fullyCorrect++;
      } else {
        _missed.add(q.id);
      }
    });
  }

  void _next() {
    setState(() {
      _index++;
      _answer = const QuestionAnswer();
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentLoadProvider);
    // Keep progress loaded so the pool reflects "Keçdim" marks.
    ref.watch(progressControllerProvider);
    return content.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Xəta: $e'))),
      data: (repo) {
        if (!_running) return _setup(context, repo);
        if (_set.isEmpty) return _empty(context);
        if (_index >= _set.length) return _summary(context);
        return _question(context);
      },
    );
  }

  // --- Setup ----------------------------------------------------------------

  Widget _setup(BuildContext context, ContentRepository repo) {
    final progress = ref.watch(progressControllerProvider).value;
    final done = progress?.completedLessons ?? const <String>{};
    final cert = repo.certification;
    final sections = cert.sections
        .where((s) => s.lessonIds.any(done.contains))
        .toList();
    final poolSize = _pool(repo).length;
    final theme = Theme.of(context);

    Widget scopeChip(String label, PracticeFilter f) {
      final selected = _filter.scope == f.scope && _filter.id == f.id;
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = f),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Keçdiyin ${done.length} dərsdən suallar gəlir.',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text('Haradan?',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              scopeChip('Hamısı', const PracticeFilter(PracticeScope.covered)),
              for (final s in sections)
                scopeChip(s.title, PracticeFilter(PracticeScope.section, s.id)),
              scopeChip(
                  'Səhvlərim', const PracticeFilter(PracticeScope.mistakes)),
            ],
          ),
          const SizedBox(height: 20),
          Text('Neçə sual?',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final n in _sizes)
                ChoiceChip(
                  label: Text('$n'),
                  selected: _size == n,
                  onSelected: (_) => setState(() => _size = n),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            poolSize == 0
                ? 'Bu seçimdə hələ sual yoxdur.'
                : 'Bu seçimdə $poolSize sual var. Səhv etdiklərin daha tez-tez gələcək.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: poolSize == 0 ? null : _start,
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50)),
            child: const Text('Başla'),
          ),
          if (done.isEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go('/courses'),
              child: const Text('Dərslərə keç'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final mistakes = _filter.scope == PracticeScope.mistakes;
    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(mistakes ? Icons.celebration : Icons.menu_book,
                size: 56, color: AppColors.seed),
            const SizedBox(height: 12),
            Text(
              mistakes
                  ? 'Səhvin qalmayıb.'
                  : 'Hələ sual yoxdur. Əvvəl dərsi oxu və "Keçdim" bas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.go('/courses'),
              child: const Text('Dərslərə keç'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Question ---------------------------------------------------------------

  Widget _question(BuildContext context) {
    final pq = _set[_index];
    final q = pq.question;
    final theme = Theme.of(context);
    final last = _index == _set.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('Sual ${_index + 1}/${_set.length}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (_index + (_checked ? 1 : 0)) / _set.length,
              minHeight: 6,
            ),
          ),
          if (q.learningGoal.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(q.learningGoal,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: theme.colorScheme.outline)),
          ],
          const SizedBox(height: 10),
          QuestionCard(
            question: q,
            order: pq.order,
            answer: _answer,
            reveal: _checked,
            onChanged: (a) => setState(() => _answer = a),
          ),
          if (_checked) ...[
            const SizedBox(height: 8),
            _Feedback(question: q, answer: _answer),
          ],
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: FilledButton(
          style:
              FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: _checked
              ? _next
              : (_answer.isEmpty ? null : _check),
          child: Text(_checked ? (last ? 'Nəticə' : 'Növbəti') : 'Yoxla'),
        ),
      ),
    );
  }

  // --- Summary ----------------------------------------------------------------

  Widget _summary(BuildContext context) {
    final pct = (_earned / _set.length * 100).round();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Nəticə')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(pct >= 60 ? Icons.emoji_events : Icons.refresh,
              size: 64, color: pct >= 60 ? AppColors.accent : AppColors.seed),
          const SizedBox(height: 8),
          Text('$pct%',
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text('${_set.length} sualdan $_fullyCorrect tam düz',
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _start,
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('Yeni test'),
          ),
          if (_missed.isNotEmpty) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _filter = const PracticeFilter(PracticeScope.mistakes);
                  _size = _missed.length.clamp(1, 40);
                });
                _start();
              },
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
              child: Text('Səhvləri təkrarla (${_missed.length})'),
            ),
          ],
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Ana səhifə'),
          ),
        ],
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.question, required this.answer});
  final Question question;
  final QuestionAnswer answer;

  @override
  Widget build(BuildContext context) {
    final score = question.score(answer);
    final full = score >= 0.9999;
    final partial = !full && score > 0;
    final color = full
        ? AppColors.success
        : (partial ? AppColors.accent : AppColors.danger);
    final title = full
        ? 'Düzdür ✓'
        : (partial
            ? 'Qismən düz: ${(score * 100).round()}%'
            : 'Səhvdir ✗');
    return Card(
      color: color.withValues(alpha: 0.07),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            if (question.explanation.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(question.explanation),
            ],
          ],
        ),
      ),
    );
  }
}
