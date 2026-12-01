import 'package:flutter_test/flutter_test.dart';
import 'package:rijal_alfajr/core/constants.dart';
import 'package:rijal_alfajr/core/utils/dates.dart';
import 'package:rijal_alfajr/data/models/prayer.dart';
import 'package:rijal_alfajr/data/models/quran_models.dart';
import 'package:rijal_alfajr/data/models/settings.dart';
import 'package:rijal_alfajr/services/ads_service.dart';
import 'package:rijal_alfajr/services/alarm_service.dart';
import 'package:rijal_alfajr/services/notification_service.dart';
import 'package:rijal_alfajr/services/wird_service.dart';

DayTimes times(DateTime d) => DayTimes(
      date: d,
      fajr: DateTime(d.year, d.month, d.day, 5, 0),
      sunrise: DateTime(d.year, d.month, d.day, 6, 30),
      dhuhr: DateTime(d.year, d.month, d.day, 12, 0),
      asr: DateTime(d.year, d.month, d.day, 15, 30),
      maghrib: DateTime(d.year, d.month, d.day, 17, 30),
      isha: DateTime(d.year, d.month, d.day, 19, 0),
    );

void main() {
  group('14-day alarm scheduling', () {
    final now = DateTime(2026, 1, 15, 0, 0);

    test('default: Fajr only, 30 min before, 14 days', () {
      final plan = AlarmPlanner.plan(now: now, timesFor: times, settings: AppSettings(adhkarReminder: false));
      final alarms = plan.where((p) => p.kind == PlanKind.alarm).toList();
      expect(alarms.length, 14);
      expect(alarms.first.at, DateTime(2026, 1, 15, 4, 30));
      expect(alarms.last.at, DateTime(2026, 1, 28, 4, 30));
      expect(alarms.map((a) => a.id).toSet().length, 14);
      expect(alarms.every((a) => a.prayer == Prayer.fajr), isTrue);
    });

    test('Fajr+Asr+Maghrib with past alarms skipped; reminders and adhkar prompts', () {
      final s = AppSettings(
        alarms: {
          Prayer.fajr: const AlarmConfig(enabled: true, minutesBefore: 30),
          Prayer.asr: const AlarmConfig(enabled: true, minutesBefore: 10),
          Prayer.maghrib: const AlarmConfig(enabled: true, minutesBefore: 5),
        },
        dhuhrReminder: true,
        ishaReminder: true,
      );
      final plan = AlarmPlanner.plan(now: DateTime(2026, 1, 15, 13, 0), timesFor: times, settings: s);
      expect(plan.where((p) => p.kind == PlanKind.alarm).length, 41); // today's Fajr already passed
      expect(plan.where((p) => p.kind == PlanKind.reminder).length, 27); // today's Dhuhr passed
      expect(plan.where((p) => p.kind == PlanKind.adhkar).length, 14 * 5 - 2); // fajr+dhuhr prompts passed
      final asr = plan.firstWhere((p) => p.kind == PlanKind.alarm);
      expect(asr.prayer, Prayer.asr);
      expect(asr.at, DateTime(2026, 1, 15, 15, 20));
      expect(plan.map((p) => p.id).toSet().length, plan.length);
    });

    test('iOS: 5-notification chain per alarm, capped by the 64 budget', () {
      final plan = AlarmPlanner.plan(now: now, timesFor: times, settings: AppSettings(), ios: true);
      final notifs = plan.where((p) => p.kind != PlanKind.alarm).toList();
      expect(notifs.length, lessThanOrEqualTo(60));
      final chain = notifs.where((p) => p.kind == PlanKind.chain).toList();
      expect(chain.take(5).map((c) => c.at.minute).toList(), [30, 31, 32, 33, 34]);
      expect(chain.every((c) => NotifIds.isScheduledRange(c.id)), isTrue);
    });

    test('random adhan: a real adhan voice, varied across alarms, stable per alarm', () {
      final ids = [for (var d = 0; d < 14; d++) for (final p in [Prayer.fajr, Prayer.asr, Prayer.maghrib]) AlarmPlanner.alarmId(DateTime(2026, 1, 1 + d), p)];
      final picked = ids.map((id) => AlarmSound.resolve(AlarmSound.randomAdhanId, id).id).toList();
      expect(picked.every((id) => id.startsWith('adhan') && id != AlarmSound.randomAdhanId), isTrue);
      expect(picked.toSet().length, 3);
      expect(AlarmSound.resolve(AlarmSound.randomAdhanId, ids.first).id, picked.first);
      expect(AlarmSound.resolve('chime', 5).id, 'chime');
      expect(AppSettings().alarmFor(Prayer.fajr).sound, AlarmSound.randomAdhanId);
      expect(AlarmSound.snoozeTone.adhan, isFalse);
      expect({for (var i = 0; i < 30; i++) AyahVoice.pick(i).id}.length, 3);
    });

    test('alarm ids encode prayer and snooze count', () {
      final id = AlarmPlanner.alarmId(DateTime(2026, 1, 15), Prayer.maghrib);
      expect(AlarmPlanner.decode(id), (Prayer.maghrib, 0));
      expect(AlarmPlanner.decode(id + 2), (Prayer.maghrib, 2));
      expect(AlarmPlanner.decode(AlarmPlanner.testAlarmId).$1, isNull);
      expect(id, greaterThan(0));
      expect(id, lessThan(2147483647));
    });
  });

  group('Ad policy (rare, respectful)', () {
    final first = DateTime(2026, 1, 1);
    final open = DateTime(2026, 2, 1, 9, 0);
    final adhans = [DateTime(2026, 2, 1, 5, 0), DateTime(2026, 2, 1, 12, 0), DateTime(2026, 2, 1, 15, 0)];
    bool can(DateTime now, {DateTime? last, DateTime? adFreeUntil, DateTime? celebration, DateTime? firstUse, DateTime? opened}) =>
        AdPolicy.canShowInterstitial(
          now: now,
          firstUse: firstUse ?? first,
          appOpenedAt: opened ?? open,
          adhanTimes: adhans,
          lastInterstitial: last,
          adFreeUntil: adFreeUntil,
          lastCelebration: celebration,
        );

    test('allowed at a quiet moment', () => expect(can(DateTime(2026, 2, 1, 10, 0)), isTrue));
    test('7-day grace after install', () {
      expect(can(DateTime(2026, 2, 1, 10), firstUse: DateTime(2026, 1, 26)), isFalse);
      expect(can(DateTime(2026, 2, 1, 10), firstUse: DateTime(2026, 1, 25)), isTrue);
    });
    test('max one per calendar day', () {
      expect(can(DateTime(2026, 2, 1, 10), last: DateTime(2026, 2, 1, 7)), isFalse);
      expect(can(DateTime(2026, 2, 1, 10), last: DateTime(2026, 1, 31, 23, 59)), isTrue);
    });
    test('20-minute blackout after every adhan', () {
      expect(can(DateTime(2026, 2, 1, 12, 5)), isFalse);
      expect(can(DateTime(2026, 2, 1, 12, 19)), isFalse);
      expect(can(DateTime(2026, 2, 1, 12, 21)), isTrue);
      expect(can(DateTime(2026, 2, 1, 11, 59)), isTrue);
    });
    test('never in the first 60 s after app open', () {
      expect(can(DateTime(2026, 2, 1, 10, 0, 30), opened: DateTime(2026, 2, 1, 10)), isFalse);
      expect(can(DateTime(2026, 2, 1, 10, 1, 1), opened: DateTime(2026, 2, 1, 10)), isTrue);
    });
    test('never right after a celebration', () {
      expect(can(DateTime(2026, 2, 1, 10, 1), celebration: DateTime(2026, 2, 1, 10)), isFalse);
    });
    test('rewarded ad-free window (24 h) blocks interstitials', () {
      final until = DateTime(2026, 2, 2, 9);
      expect(AdPolicy.adFree(DateTime(2026, 2, 1, 10), until), isTrue);
      expect(AdPolicy.adFree(DateTime(2026, 2, 2, 9, 1), until), isFalse);
      expect(can(DateTime(2026, 2, 1, 10), adFreeUntil: until), isFalse);
      expect(can(DateTime(2026, 2, 2, 10), adFreeUntil: until), isTrue);
    });
  });

  group('Wird / Khatma planner math', () {
    test('pages per day', () {
      expect(WirdMath.pagesPerDay(30), 21);
      expect(WirdMath.pagesPerDay(60), 11);
      expect(WirdMath.pagesPerDay(90), 7);
      expect(WirdMath.pagesPerDay(604), 1);
    });
    test('portions cover all 604 pages exactly once', () {
      for (final days in [7, 30, 60, 90, 100, 365]) {
        var covered = 0;
        var prevTo = 0;
        for (var d = 0;; d++) {
          final p = WirdMath.portion(days, d);
          if (p == null) break;
          expect(p.$1, prevTo + 1);
          prevTo = p.$2;
          covered += p.$2 - p.$1 + 1;
        }
        expect(covered, 604, reason: 'days=$days');
        expect(prevTo, 604);
      }
    });
    test('progress and completion', () {
      final plan = WirdPlan(days: 30, start: DateTime(2026, 1, 1), completedDays: {0, 1});
      expect(WirdMath.pagesDone(plan), 42);
      expect(WirdMath.progress(plan), closeTo(42 / 604, 1e-9));
      final full = WirdPlan(days: 30, start: DateTime(2026, 1, 1), completedDays: {for (var i = 0; i < 29; i++) i});
      expect(WirdMath.effectiveDays(30), 29);
      expect(WirdMath.finished(full), isTrue);
      expect(WirdMath.dayIndex(plan, DateTime(2026, 1, 11)), 10);
      expect(Dates.daysBetween(plan.start, DateTime(2026, 1, 11)), 10);
    });
  });
}
