import 'package:flutter_test/flutter_test.dart';
import 'package:rijal_alfajr/core/utils/dates.dart';
import 'package:rijal_alfajr/data/models/prayer.dart';
import 'package:rijal_alfajr/data/ranks_achievements.dart';
import 'package:rijal_alfajr/services/streak_service.dart';

DayTimes times(DateTime d) => DayTimes(
      date: d,
      fajr: DateTime(d.year, d.month, d.day, 5, 0),
      sunrise: DateTime(d.year, d.month, d.day, 6, 30),
      dhuhr: DateTime(d.year, d.month, d.day, 12, 0),
      asr: DateTime(d.year, d.month, d.day, 15, 0),
      maghrib: DateTime(d.year, d.month, d.day, 17, 30),
      isha: DateTime(d.year, d.month, d.day, 19, 0),
    );

const mosque = PrayerEntry(status: PrayerStatus.onTime, place: FajrPlace.mosque);
const home = PrayerEntry(status: PrayerStatus.onTime, place: FajrPlace.home);

Map<String, DayLog> logsFor(DateTime start, List<PrayerEntry?> entries) {
  final m = <String, DayLog>{};
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    if (e != null) m[Dates.key(Dates.addDays(start, i))] = DayLog({Prayer.fajr: e});
  }
  return m;
}

void main() {
  group('Check-in window', () {
    final d = DateTime(2026, 2, 1);
    final t = times(d);
    test('before adhan / in window / late', () {
      expect(StreakService.window(DateTime(2026, 2, 1, 4, 59), t), CheckinWindow.notYet);
      expect(StreakService.window(DateTime(2026, 2, 1, 5, 0), t), CheckinWindow.onTime);
      expect(StreakService.window(DateTime(2026, 2, 1, 6, 29), t), CheckinWindow.onTime);
      expect(StreakService.window(DateTime(2026, 2, 1, 6, 30), t), CheckinWindow.late);
      expect(StreakService.window(DateTime(2026, 2, 1, 22, 0), t), CheckinWindow.late);
    });

    test('a prayer marked missed is not counted as prayed', () {
      const missed = PrayerEntry(status: PrayerStatus.missed);
      expect(missed.prayed, isFalse);
      expect(missed.missed, isTrue);
      expect(DayLog({Prayer.dhuhr: missed, Prayer.asr: const PrayerEntry(status: PrayerStatus.onTime)}).prayedCount, 1);
      expect(PrayerEntry.fromJson(missed.toJson()).status, PrayerStatus.missed);
    });

    test('late mosque check-in does not count for the streak; early flag', () {
      final late = StreakService.fajrCheckin(DateTime(2026, 2, 1, 9), t, FajrPlace.mosque);
      expect(late.status, PrayerStatus.late);
      expect(late.mosqueOnTime, isFalse);
      final early = StreakService.fajrCheckin(DateTime(2026, 2, 1, 5, 20), t, FajrPlace.mosque);
      expect(early.mosqueOnTime, isTrue);
      expect(early.early, isTrue);
      final notEarly = StreakService.fajrCheckin(DateTime(2026, 2, 1, 6, 0), t, FajrPlace.mosque);
      expect(notEarly.early, isFalse);
      final atHome = StreakService.fajrCheckin(DateTime(2026, 2, 1, 5, 10), t, FajrPlace.home);
      expect(atHome.prayed, isTrue);
      expect(atHome.mosqueOnTime, isFalse);
    });
  });

  group('Streaks', () {
    final start = DateTime(2026, 3, 1);
    test('current streak, today not yet checked does not break it', () {
      final logs = logsFor(start, [mosque, mosque, mosque, mosque]);
      expect(StreakService.current(logs, DateTime(2026, 3, 4)), 4);
      expect(StreakService.current(logs, DateTime(2026, 3, 5)), 4); // today pending
      expect(StreakService.current(logs, DateTime(2026, 3, 6)), 0); // missed yesterday
    });

    test('home prayer breaks the mosque streak; longest is kept', () {
      final logs = logsFor(start, [mosque, mosque, mosque, home, mosque, mosque]);
      expect(StreakService.current(logs, DateTime(2026, 3, 6)), 2);
      expect(StreakService.longest(logs), 3);
    });

    test('streak survives DST transitions (calendar-day arithmetic)', () {
      // Covers the EU (Mar 29) and Egypt (last Fri of April) DST switches.
      final logs = logsFor(DateTime(2026, 3, 27), List.filled(40, mosque));
      expect(StreakService.longest(logs), 40);
      expect(StreakService.current(logs, DateTime(2026, 5, 5)), 40);
      expect(Dates.daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
      expect(Dates.addDays(DateTime(2026, 3, 29), 1), DateTime(2026, 3, 30));
    });

    test('comeback after a break of 3+ days', () {
      final logs = logsFor(start, [mosque, mosque, null, null, null, mosque, mosque, mosque]);
      expect(StreakService.comeback(logs), isTrue);
      final noBreak = logsFor(start, [mosque, mosque, null, mosque, mosque, mosque]);
      expect(StreakService.comeback(noBreak), isFalse);
    });

    test('manual edits: last 7 days only, max 2 per rolling week', () {
      final now = DateTime(2026, 3, 10, 12);
      expect(StreakService.isEditableDay(DateTime(2026, 3, 10), now), isFalse); // today -> normal check-in
      expect(StreakService.isEditableDay(DateTime(2026, 3, 9), now), isTrue);
      expect(StreakService.isEditableDay(DateTime(2026, 3, 3), now), isTrue);
      expect(StreakService.isEditableDay(DateTime(2026, 3, 2), now), isFalse);
      expect(StreakService.editsLeft([], now), 2);
      expect(StreakService.editsLeft([DateTime(2026, 3, 9)], now), 1);
      expect(StreakService.editsLeft([DateTime(2026, 3, 9), DateTime(2026, 3, 8)], now), 0);
      expect(StreakService.editsLeft([DateTime(2026, 3, 1), DateTime(2026, 3, 2)], now), 2);
    });

    test('a manual mosque edit fills a gap and restores the streak', () {
      final logs = logsFor(start, [mosque, mosque, null, mosque]);
      expect(StreakService.current(logs, DateTime(2026, 3, 4)), 1);
      logs[Dates.key(DateTime(2026, 3, 3))] = DayLog({Prayer.fajr: mosque.copyWith(manual: true)});
      expect(StreakService.current(logs, DateTime(2026, 3, 4)), 4);
    });

    test('challenge progress counts mosque days inside the window', () {
      final logs = logsFor(start, [mosque, home, mosque, mosque]);
      expect(StreakService.challengeProgress(logs, start, 40, DateTime(2026, 3, 4)), 3);
      expect(StreakService.challengeProgress(logs, start, 2, DateTime(2026, 3, 4)), 1);
    });
  });

  group('Ranks & achievements', () {
    test('rank thresholds', () {
      expect(rankFor(2), isNull);
      expect(rankFor(3)!.id, 'beginner');
      expect(rankFor(7)!.id, 'guardian');
      expect(rankFor(21)!.id, 'knight');
      expect(rankFor(40)!.id, 'man');
      expect(rankFor(100)!.id, 'falcon');
      expect(rankFor(400)!.id, 'sultan');
      expect(nextRank(5)!.minStreak, 7);
      expect(nextRank(365), isNull);
    });

    test('achievements unlock from stats', () {
      bool has(String id, StreakStats s) => achievements.firstWhere((a) => a.id == id).unlocked(s);
      const s = StreakStats(current: 7, longest: 7, mosqueDays: 7, fajrDays: 7, earlyDays: 5, checkins: 7, comeback: false);
      expect(has('first', s), isTrue);
      expect(has('week', s), isTrue);
      expect(has('forty', s), isFalse);
      expect(has('early', s), isTrue);
      expect(has('comeback', s), isFalse);
      expect(has('first', StreakStats.empty), isFalse);
    });
  });
}
