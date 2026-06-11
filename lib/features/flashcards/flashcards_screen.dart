import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/models/enums.dart';
import '../../core/models/flashcard.dart';

/// Flashcards review session with spaced repetition (PRD §10, §36).
class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  late final List<Flashcard> _queue;
  int _index = 0;
  bool _flipped = false;
  int _reviewed = 0;

  @override
  void initState() {
    super.initState();
    // Snapshot the due list so grading mid-session doesn't shift the queue.
    _queue = List.of(ref.read(dueFlashcardsProvider));
  }

  Future<void> _grade(ReviewGrade grade) async {
    final card = _queue[_index];
    await ref.read(progressControllerProvider.notifier).gradeFlashcard(card.id, grade);
    if (!mounted) return;
    setState(() {
      _reviewed++;
      _flipped = false;
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards')),
      body: _queue.isEmpty
          ? _empty(context, 'Bu gün təkrar üçün kart yoxdur 🎉')
          : _index >= _queue.length
              ? _empty(context, '$_reviewed kart təkrarlandı 🎉')
              : _reviewBody(context),
    );
  }

  Widget _empty(BuildContext context, String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.style, size: 64, color: AppColors.success),
              const SizedBox(height: 16),
              Text(msg,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      );

  Widget _reviewBody(BuildContext context) {
    final card = _queue[_index];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: LinearProgressIndicator(
            value: _index / _queue.length,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Text('${_index + 1} / ${_queue.length}',
            style: Theme.of(context).textTheme.labelMedium),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
              child: Card(
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_flipped ? 'CAVAB' : 'SUAL',
                          style: TextStyle(
                              color: AppColors.seed,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              fontSize: 12)),
                      const SizedBox(height: 20),
                      Text(_flipped ? card.back : card.front,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 20),
                      if (!_flipped)
                        Text('cavabı görmək üçün toxun',
                            style: Theme.of(context).textTheme.labelMedium),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_flipped)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: Row(
              children: [
                _gradeBtn('Again', AppColors.danger, ReviewGrade.again),
                _gradeBtn('Hard', AppColors.accent, ReviewGrade.hard),
                _gradeBtn('Good', AppColors.seed, ReviewGrade.good),
                _gradeBtn('Easy', AppColors.success, ReviewGrade.easy),
              ],
            ),
          )
        else
          const SizedBox(height: 70),
      ],
    );
  }

  Widget _gradeBtn(String label, Color color, ReviewGrade grade) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            minimumSize: const Size.fromHeight(48),
            padding: EdgeInsets.zero,
          ),
          onPressed: () => _grade(grade),
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
      ),
    );
  }
}
