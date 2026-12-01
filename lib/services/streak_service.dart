import '../core/constants.dart';
import '../core/utils/dates.dart';
import '../data/models/prayer.dart';

enum CheckinWindow { notYet, onTime, late }

class StreakStats {
  const StreakStats({
    required this.current,
    required this.longest,
    required this.mosqueDays,
    required this.fajrDays,
    required this.earlyDays,
    required this.checkins,
    required this.comeback,
  });

  final int current;
  final int longest;
  final int mosqueDays;
  final int fajrDays;
  final int earlyDays;
  final int checkins;
  final bool comeback;

  static const empty =
      StreakStats(current: 0, longest: 0, mosqueDays: 0, fajrDays: 0, earlyDays: 0, checkins: 0, comeback: false);
}

/// Pure streak / check-in logic (unit tested). Days are calendar keys, so DST
/// changes never break a streak.
class StreakService {
  StreakService._();

  static CheckinWindow window(DateTime now, DayTimes t) {
    if (now.isBefore(t.fajr)) return CheckinWindow.notYet;
    if (now.isBefore(t.sunrise)) return CheckinWindow.onTime;
    return CheckinWindow.late;
  }

  /// Builds the Fajr entry for a check-in at [now].
  static PrayerEntry fajrCheckin(DateTime now, DayTimes t, FajrPlace place) {
    final w = window(now, t);
    final onTime = w != CheckinWindow.late;
    return PrayerEntry(
      status: onTime ? PrayerStatus.onTime : PrayerStatus.late,
      place: place,
      congregation: place == FajrPlace.mosque,
      at: now,
      early: onTime &&
          place == FajrPlace.mosque &&
          now.difference(t.fajr).inMinutes <= AppConstants.earlyCheckinMinutes,
    );
  }

  static bool counts(DayLog? d) => d?.of(Prayer.fajr).mosqueOnTime ?? false;

  /// Current streak. Today not yet checked in does not break the streak.
  static int current(Map<String, DayLog> logs, DateTime today) {
    var day = Dates.dateOnly(today);
    if (!counts(logs[Dates.key(day)])) day = Dates.addDays(day, -1);
    var n = 0;
    while (counts(logs[Dates.key(day)])) {
      n++;
      day = Dates.addDays(day, -1);
    }
    return n;
  }

  /// Runs of consecutive mosque days in chronological order: (startKey, length).
  static List<(DateTime, int)> runs(Map<String, DayLog> logs) {
    final days = logs.entries.where((e) => counts(e.value)).map((e) => Dates.parseKey(e.key)).toList()..sort();
    final out = <(DateTime, int)>[];
    DateTime? start;
    DateTime? prev;
    var len = 0;
    for (final d in days) {
      if (prev != null && Dates.daysBetween(prev, d) == 1) {
        len++;
      } else {
        if (start != null) out.add((start, len));
        start = d;
        len = 1;
      }
      prev = d;
    }
    if (start != null) out.add((start, len));
    return out;
  }

  static int longest(Map<String, DayLog> logs) =>
      runs(logs).fold(0, (m, r) => r.$2 > m ? r.$2 : m);

  /// "Comeback": a run of 3+ days that started after a break of 3+ days.
  static bool comeback(Map<String, DayLog> logs) {
    final r = runs(logs);
    for (var i = 1; i < r.length; i++) {
      final prevEnd = Dates.addDays(r[i - 1].$1, r[i - 1].$2 - 1);
      final gap = Dates.daysBetween(prevEnd, r[i].$1) - 1;
      if (gap >= 3 && r[i].$2 >= 3) return true;
    }
    return false;
  }

  static StreakStats stats(Map<String, DayLog> logs, DateTime today) {
    var mosque = 0, fajr = 0, early = 0, checkins = 0;
    for (final d in logs.values) {
      final f = d.of(Prayer.fajr);
      if (f.prayed) fajr++;
      if (f.mosqueOnTime) mosque++;
      if (f.early) early++;
      if (f.place != null) checkins++;
    }
    return StreakStats(
      current: current(logs, today),
      longest: longest(logs),
      mosqueDays: mosque,
      fajrDays: fajr,
      earlyDays: early,
      checkins: checkins,
      comeback: comeback(logs),
    );
  }

  /// Adherence (0..1) of Fajr prayed / at mosque over the last [days] days (incl. today).
  static (double, double) adherence(Map<String, DayLog> logs, DateTime today, int days) {
    if (days <= 0) return (0, 0);
    var prayed = 0, mosque = 0;
    for (var i = 0; i < days; i++) {
      final f = logs[Dates.key(Dates.addDays(today, -i))]?.of(Prayer.fajr);
      if (f == null) continue;
      if (f.prayed) prayed++;
      if (f.mosqueOnTime) mosque++;
    }
    return (prayed / days, mosque / days);
  }

  // ---------------------------------------------------------------- manual edits
  static bool isEditableDay(DateTime day, DateTime today) {
    final diff = Dates.daysBetween(day, today);
    return diff >= 1 && diff <= AppConstants.manualEditWindowDays;
  }

  static int editsLeft(List<DateTime> edits, DateTime now) {
    final since = now.subtract(const Duration(days: 7));
    final used = edits.where((e) => e.isAfter(since)).length;
    return (AppConstants.maxManualEditsPerWeek - used).clamp(0, AppConstants.maxManualEditsPerWeek);
  }

  /// Days with a mosque Fajr inside the challenge window.
  static int challengeProgress(Map<String, DayLog> logs, DateTime start, int length, DateTime today) {
    var n = 0;
    for (var i = 0; i < length; i++) {
      final d = Dates.addDays(start, i);
      if (d.isAfter(today)) break;
      if (counts(logs[Dates.key(d)])) n++;
    }
    return n;
  }
}
