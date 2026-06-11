import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../models/reward_event.dart';

/// Floating toast for level-ups and badge unlocks (PRD §20 feedback).
SnackBar rewardSnackBar(RewardEvent event) {
  final (emoji, title, subtitle) = switch (event) {
    LevelUpEvent(:final info) => (
        '🎉',
        'Level Up! Lvl ${info.level}',
        info.name,
      ),
    BadgeUnlockEvent(:final badge) => (
        badge.icon,
        'Yeni nişan: ${badge.name}',
        badge.description,
      ),
  };
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 3),
    backgroundColor: const Color(0xFF1E293B),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    content: Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 26)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8))),
            ],
          ),
        ),
        const Icon(Icons.auto_awesome, color: AppColors.accent, size: 20),
      ],
    ),
  );
}
