import 'package:flutter/material.dart';

import '../../app/theme.dart';

enum OptionState { idle, correct, wrong }

/// Quiz answer option used by the Quiz Engine and Review Mistakes screens.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = Theme.of(context).colorScheme.outlineVariant;
    Color? bg;
    IconData? icon;
    Color? iconColor;
    switch (state) {
      case OptionState.correct:
        border = AppColors.success;
        bg = AppColors.success.withValues(alpha: 0.10);
        icon = Icons.check_circle;
        iconColor = AppColors.success;
        break;
      case OptionState.wrong:
        border = AppColors.danger;
        bg = AppColors.danger.withValues(alpha: 0.10);
        icon = Icons.cancel;
        iconColor = AppColors.danger;
        break;
      case OptionState.idle:
        break;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg ?? Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(child: Text(text)),
              if (icon != null) Icon(icon, color: iconColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
