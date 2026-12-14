import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/question.dart';

/// Battle Mode (PRD §17): 60-second rapid-fire quiz, personal best only.
class BattleScreen extends ConsumerStatefulWidget {
  const BattleScreen({super.key});

  @override
  ConsumerState<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends ConsumerState<BattleScreen> {
  static const _duration = 60;

  List<Question> _pool = const [];
  int _qIndex = 0;
  int _score = 0;
  int _remaining = _duration;
  Timer? _timer;
  bool _running = false;
  bool _finished = false;
  int? _flash; // -1 wrong, 1 correct (brief feedback)

  void _begin() {
    final repo = ref.read(contentLoadProvider).value;
    if (repo == null) return;
    setState(() {
      _pool = List.of(repo.singleChoiceQuestions)..shuffle();
      _qIndex = 0;
      _score = 0;
      _remaining = _duration;
      _running = true;
      _finished = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        _end();
      }
    });
  }

  void _answer(int i) {
    if (!_running) return;
    final q = _pool[_qIndex % _pool.length];
    final correct = q.isCorrect(i);
    setState(() {
      if (correct) _score++;
      _flash = correct ? 1 : -1;
      _qIndex++;
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  void _end() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _finished = true;
    });
    ref.read(progressControllerProvider.notifier).recordBattle(_score);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final best = ref.watch(progressControllerProvider).value?.battleBest ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Battle Mode')),
      body: !_running && !_finished
          ? _intro(context, best)
          : _finished
              ? _resultView(context, best)
              : _battle(context),
    );
  }

  Widget _intro(BuildContext context, int best) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt, size: 72, color: AppColors.accent),
            const SizedBox(height: 12),
            Text('60 saniyə — neçə düz?',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Personal best: $best',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _begin,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Başla'),
            ),
          ],
        ),
      );

  Widget _battle(BuildContext context) {
    final q = _pool[_qIndex % _pool.length];
    final bg = _flash == 1
        ? AppColors.success.withValues(alpha: 0.10)
        : _flash == -1
            ? AppColors.danger.withValues(alpha: 0.10)
            : null;
    return Container(
      color: bg,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Score: $_score',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                Text('⏱ $_remaining s',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _remaining <= 10 ? AppColors.danger : null)),
              ],
            ),
          ),
          LinearProgressIndicator(value: _remaining / _duration),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(q.question,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  for (var i = 0; i < q.options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          onPressed: () => _answer(i),
                          child: Text(q.options[i]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultView(BuildContext context, int best) {
    final isBest = _score >= best;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isBest ? Icons.emoji_events : Icons.bolt,
              size: 72, color: AppColors.accent),
          const SizedBox(height: 12),
          Text('$_score düz',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(isBest ? 'Yeni rekord! 🎉' : 'Best: $best'),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Bitir'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _begin,
                child: const Text('Yenidən'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
