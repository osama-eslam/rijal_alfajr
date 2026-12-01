import '../core/utils/dates.dart';
import 'models/prayer.dart';
import 'models/quran_models.dart';
import 'prefs_store.dart';

/// Store-screenshot data. Compiled in ONLY with `--dart-define=DEMO_DATA=true`;
/// release/test builds never call this.
class DemoSeed {
  DemoSeed._();
  static const bool enabled = bool.fromEnvironment('DEMO_DATA');

  static Future<void> apply(PrefsStore store) async {
    if (!enabled || store.loadLogs().isNotEmpty) return;
    final today = Dates.dateOnly(DateTime.now());
    final logs = <String, DayLog>{};
    for (var i = 1; i <= 34; i++) {
      final d = Dates.addDays(today, -i);
      if (i == 25 || i == 26) continue; // a short break earlier in the month
      final fajrAt = DateTime(d.year, d.month, d.day, 5, 10);
      logs[Dates.key(d)] = DayLog({
        Prayer.fajr: PrayerEntry(status: PrayerStatus.onTime, place: FajrPlace.mosque, congregation: true, at: fajrAt, early: i % 3 != 0),
        Prayer.dhuhr: const PrayerEntry(status: PrayerStatus.onTime, congregation: true),
        Prayer.asr: PrayerEntry(status: i % 5 == 0 ? PrayerStatus.late : PrayerStatus.onTime),
        Prayer.maghrib: const PrayerEntry(status: PrayerStatus.onTime, congregation: true),
        Prayer.isha: PrayerEntry(status: i % 7 == 0 ? PrayerStatus.missed : PrayerStatus.onTime),
      });
    }
    await store.saveLogs(logs);
    await store.saveWird(WirdPlan(days: 30, start: Dates.addDays(today, -11), completedDays: {for (var i = 0; i < 11; i++) i}));
    await store.saveLastRead(const AyahRef(18, 10));
    await store.saveBookmarks([
      Bookmark(ref: const AyahRef(2, 255), createdAt: today, note: 'آية الكرسي'),
      Bookmark(ref: const AyahRef(17, 78), createdAt: today),
    ]);
  }
}
