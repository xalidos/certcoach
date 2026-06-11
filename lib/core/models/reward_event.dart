import 'gamification.dart';
import 'progress.dart';

/// One-shot UI notification produced by the Progress engine (PRD §20):
/// level-ups and badge unlocks that should surface as a toast.
sealed class RewardEvent {
  const RewardEvent();
}

class LevelUpEvent extends RewardEvent {
  const LevelUpEvent(this.info);
  final LevelInfo info;
}

class BadgeUnlockEvent extends RewardEvent {
  const BadgeUnlockEvent(this.badge);
  final BadgeDef badge;
}

/// Compares two progress snapshots and lists the rewards earned in between.
List<RewardEvent> detectRewards(UserProgress prev, UserProgress next) {
  final events = <RewardEvent>[];
  final nextInfo = levelForXp(next.xp);
  if (nextInfo.level > levelForXp(prev.xp).level) {
    events.add(LevelUpEvent(nextInfo));
  }
  for (final id in next.badges.difference(prev.badges)) {
    for (final def in kBadges) {
      if (def.id == id) {
        events.add(BadgeUnlockEvent(def));
        break;
      }
    }
  }
  return events;
}
