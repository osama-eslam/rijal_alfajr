import 'package:material_ui/material_ui.dart' show IconData, Icons;

import '../services/streak_service.dart';

/// Data-driven ranks & achievements. Names/descriptions are ARB keys resolved
/// in the UI (see features/achievements).

class Rank {
  const Rank(this.id, this.minStreak);
  final String id; // ARB key suffix: rank_<id>
  final int minStreak;
}

const List<Rank> ranks = [
  Rank('beginner', 3),
  Rank('guardian', 7),
  Rank('knight', 21),
  Rank('man', 40),
  Rank('falcon', 100),
  Rank('sultan', 365),
];

/// Highest rank reached for a longest streak, or null.
Rank? rankFor(int longestStreak) {
  Rank? r;
  for (final k in ranks) {
    if (longestStreak >= k.minStreak) r = k;
  }
  return r;
}

Rank? nextRank(int longestStreak) {
  for (final k in ranks) {
    if (longestStreak < k.minStreak) return k;
  }
  return null;
}

class Achievement {
  const Achievement(this.id, this.icon, this.unlocked);
  final String id; // ARB keys: ach_<id>_t / ach_<id>_d
  final IconData icon;
  final bool Function(StreakStats s) unlocked;
}

final List<Achievement> achievements = [
  Achievement('first', Icons.verified_rounded, (s) => s.checkins >= 1),
  Achievement('week', Icons.date_range_rounded, (s) => s.longest >= 7),
  Achievement('forty', Icons.star_rounded, (s) => s.longest >= 40),
  Achievement('early', Icons.wb_twilight_rounded, (s) => s.earlyDays >= 5),
  Achievement('comeback', Icons.replay_rounded, (s) => s.comeback),
];
