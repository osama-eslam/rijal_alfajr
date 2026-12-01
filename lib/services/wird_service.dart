import 'dart:math' as math;

import '../core/utils/dates.dart';
import '../data/models/quran_models.dart';

/// Pure khatma math (unit tested). A khatma = 604 Madani pages.
class WirdMath {
  WirdMath._();
  static const int totalPages = 604;
  static const List<int> presets = [30, 60, 90];

  static int pagesPerDay(int days) => (totalPages / days).ceil();

  /// Pages [from, to] (1-based, inclusive) for plan day [dayIndex], or null if past the end.
  static (int, int)? portion(int days, int dayIndex) {
    if (dayIndex < 0) return null;
    final ppd = pagesPerDay(days);
    final from = dayIndex * ppd + 1;
    if (from > totalPages) return null;
    return (from, math.min(totalPages, from + ppd - 1));
  }

  static int dayIndex(WirdPlan plan, DateTime today) => Dates.daysBetween(plan.start, today);

  static int pagesDone(WirdPlan plan) {
    var n = 0;
    for (final d in plan.completedDays) {
      final p = portion(plan.days, d);
      if (p != null) n += p.$2 - p.$1 + 1;
    }
    return n;
  }

  static double progress(WirdPlan plan) => (pagesDone(plan) / totalPages).clamp(0, 1);

  static bool finished(WirdPlan plan) => pagesDone(plan) >= totalPages;

  /// Number of plan days that actually contain pages.
  static int effectiveDays(int days) => (totalPages / pagesPerDay(days)).ceil();
}
