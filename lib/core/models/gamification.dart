// XP levels and badges (PRD §20).

class LevelInfo {
  final int level;
  final String name;
  final int currentXp;
  final int levelFloorXp;
  final int nextLevelXp;

  const LevelInfo({
    required this.level,
    required this.name,
    required this.currentXp,
    required this.levelFloorXp,
    required this.nextLevelXp,
  });

  /// Progress within the current level, 0.0 - 1.0.
  double get progress {
    final span = nextLevelXp - levelFloorXp;
    if (span <= 0) return 1;
    return ((currentXp - levelFloorXp) / span).clamp(0.0, 1.0);
  }
}

/// 250 XP per level. Names from PRD §20, capped at the last name.
LevelInfo levelForXp(int xp) {
  const perLevel = 250;
  const names = [
    'Azure Beginner',
    'Cloud Explorer',
    'Junior Cloud Engineer',
    'Solution Architect Candidate',
  ];
  final level = (xp ~/ perLevel) + 1;
  final name = names[(level - 1).clamp(0, names.length - 1)];
  return LevelInfo(
    level: level,
    name: name,
    currentXp: xp,
    levelFloorXp: (level - 1) * perLevel,
    nextLevelXp: level * perLevel,
  );
}

class BadgeDef {
  final String id;
  final String name;
  final String icon; // emoji
  final String description;

  const BadgeDef(this.id, this.name, this.icon, this.description);
}

/// Catalog of earnable badges (PRD §20 examples).
const kBadges = <BadgeDef>[
  BadgeDef('first-lesson', 'First Steps', '🎯', 'İlk dərsini bitir'),
  BadgeDef('quiz-10', '10 Quiz', '🧠', '10 quiz cavabla'),
  BadgeDef('quiz-100', '100 Quiz Completed', '💯', '100 quiz cavabla'),
  BadgeDef('streak-7', '7 Day Streak', '🔥', '7 gün ardıcıl oxu'),
  BadgeDef('topic-master', 'Topic Master', '🥇',
      'Bir mövzuda 5+ sual, ≥90% accuracy'),
  BadgeDef('mock-pass', 'Exam Ready', '🏆', 'Mock exam-dan keç (≥70%)'),
];
