import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../models/question.dart';

/// Renders one question of any iSAQB type (A, P, K) in a shuffled order.
///
/// [order][p] is the original option index shown at position p. [answer] is
/// kept in original indices. When [reveal] is true the correct answer is
/// highlighted and input is disabled.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.order,
    required this.answer,
    required this.onChanged,
    this.reveal = false,
  });

  final Question question;
  final List<int> order;
  final QuestionAnswer answer;
  final ValueChanged<QuestionAnswer> onChanged;
  final bool reveal;

  String get _hint {
    switch (question.type) {
      case QuestionType.single:
        return 'Bir cavab seç';
      case QuestionType.multi:
        return '${question.expectedPicks} cavab seç';
      case QuestionType.kprim:
        return 'Hər fikir üçün Doğru və ya Yanlış seç';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question.question,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(_hint,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.outline)),
            ),
            if (question.points > 1)
              Text('${question.points} xal',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.outline)),
          ],
        ),
        const SizedBox(height: 12),
        for (final i in order)
          question.type == QuestionType.kprim
              ? _statementRow(context, i)
              : _optionTile(context, i),
      ],
    );
  }

  Widget _optionTile(BuildContext context, int i) {
    final selected = answer.selected.contains(i);
    final multi = question.type == QuestionType.multi;
    Color border = selected
        ? AppColors.seed
        : Theme.of(context).colorScheme.outlineVariant;
    Color bg = selected ? AppColors.seed.withValues(alpha: 0.10) : Colors.white;
    IconData? trailing;
    Color? trailingColor;
    if (reveal) {
      final correct = question.isCorrectOption(i);
      if (correct) {
        border = AppColors.success;
        bg = AppColors.success.withValues(alpha: 0.10);
        trailing = Icons.check_circle;
        trailingColor = AppColors.success;
      } else if (selected) {
        border = AppColors.danger;
        bg = AppColors.danger.withValues(alpha: 0.10);
        trailing = Icons.cancel;
        trailingColor = AppColors.danger;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: reveal
            ? null
            : () {
                final next = {...answer.selected};
                if (multi) {
                  if (!next.add(i)) next.remove(i);
                } else {
                  next
                    ..clear()
                    ..add(i);
                }
                onChanged(QuestionAnswer(selected: next));
              },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(
                multi
                    ? (selected
                        ? Icons.check_box
                        : Icons.check_box_outline_blank)
                    : (selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked),
                size: 20,
                color: selected ? AppColors.seed : null,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(question.options[i])),
              if (trailing != null) Icon(trailing, color: trailingColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statementRow(BuildContext context, int i) {
    final verdict = answer.verdicts[i];
    final truth = question.isCorrectOption(i);
    Color border = Theme.of(context).colorScheme.outlineVariant;
    if (reveal) {
      border = verdict == null
          ? AppColors.accent
          : (verdict == truth ? AppColors.success : AppColors.danger);
    }
    void set(bool value) {
      final next = {...answer.verdicts};
      if (next[i] == value) {
        next.remove(i);
      } else {
        next[i] = value;
      }
      onChanged(QuestionAnswer(verdicts: next));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(question.options[i]),
            const SizedBox(height: 8),
            Row(
              children: [
                _verdictChip('Doğru', verdict == true, reveal && truth,
                    reveal ? null : () => set(true)),
                const SizedBox(width: 8),
                _verdictChip('Yanlış', verdict == false, reveal && !truth,
                    reveal ? null : () => set(false)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _verdictChip(
      String label, bool selected, bool isTruth, VoidCallback? onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap(),
      avatar: isTruth
          ? const Icon(Icons.check, size: 16, color: AppColors.success)
          : null,
      showCheckmark: false,
    );
  }
}
