import 'dart:io' show Platform;

import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/utils/dates.dart';
import '../data/adhkar_repository.dart';
import '../data/models/prayer.dart';
import '../data/models/settings.dart';
import 'notification_service.dart';

enum PlanKind { alarm, chain, reminder, adhkar }

class PlannedItem {
  const PlannedItem({
    required this.id,
    required this.prayer,
    required this.at,
    required this.adhan,
    required this.kind,
    this.config,
  });

  final int id;
  final Prayer prayer;
  final DateTime at;
  final DateTime adhan;
  final PlanKind kind;
  final AlarmConfig? config;
}

/// Pure planner (unit tested): what to schedule for the next N days.
class AlarmPlanner {
  AlarmPlanner._();

  static const int testAlarmId = 7;
  static const Duration adhkarDelay = Duration(minutes: 30);

  /// day*100 + prayerCode*10 + snooze (snooze 0..2). Always > 0.
  static int alarmId(DateTime day, Prayer p, [int snooze = 0]) => Dates.dayIndex(day) * 100 + p.code * 10 + snooze;

  /// Decodes an alarm id; prayer is null for the test alarm / unknown ids.
  static (Prayer?, int snooze) decode(int id) {
    final code = (id % 100) ~/ 10;
    final p = code >= 1 && code <= Prayer.values.length ? Prayer.values[code - 1] : null;
    return (p, id % 10);
  }

  static List<PlannedItem> plan({
    required DateTime now,
    required DayTimes Function(DateTime day) timesFor,
    required AppSettings settings,
    int days = AppConstants.scheduleDaysAhead,
    bool ios = false,
    int iosBudget = AppConstants.iosNotificationBudget,
  }) {
    final items = <PlannedItem>[];
    final notifs = <PlannedItem>[];
    for (var d = 0; d < days; d++) {
      final day = Dates.addDays(now, d);
      final t = timesFor(day);
      for (final p in PrayerX.alarmable) {
        final cfg = settings.alarmFor(p);
        if (!cfg.enabled) continue;
        final adhan = t.of(p);
        final ring = adhan.subtract(Duration(minutes: cfg.minutesBefore.clamp(0, 90)));
        if (!ring.isAfter(now)) continue;
        final id = alarmId(day, p);
        items.add(PlannedItem(id: id, prayer: p, at: ring, adhan: adhan, kind: PlanKind.alarm, config: cfg));
        if (ios) {
          for (var k = 0; k < AppConstants.iosChainLength; k++) {
            notifs.add(PlannedItem(
              id: NotifIds.chainBase + id * 10 + k,
              prayer: p,
              at: ring.add(Duration(minutes: k)),
              adhan: adhan,
              kind: PlanKind.chain,
              config: cfg,
            ));
          }
        }
      }
      for (final p in [Prayer.dhuhr, Prayer.isha]) {
        final on = p == Prayer.dhuhr ? settings.dhuhrReminder : settings.ishaReminder;
        if (on && t.of(p).isAfter(now)) {
          notifs.add(PlannedItem(
            id: NotifIds.reminderBase + Dates.dayIndex(day) * 10 + p.code,
            prayer: p,
            at: t.of(p),
            adhan: t.of(p),
            kind: PlanKind.reminder,
          ));
        }
      }
      if (settings.adhkarReminder) {
        for (final p in PrayerX.obligatory) {
          final at = t.of(p).add(adhkarDelay);
          if (at.isAfter(now)) {
            notifs.add(PlannedItem(
              id: NotifIds.adhkarBase + Dates.dayIndex(day) * 10 + p.code,
              prayer: p,
              at: at,
              adhan: t.of(p),
              kind: PlanKind.adhkar,
            ));
          }
        }
      }
    }
    notifs.sort((a, b) => a.at.compareTo(b.at));
    if (ios && notifs.length > iosBudget) {
      // iOS keeps at most 64 pending notifications: keep the soonest, alarm chains first.
      final chains = notifs.where((n) => n.kind == PlanKind.chain).take(iosBudget).toList();
      final rest = notifs.where((n) => n.kind != PlanKind.chain).take(iosBudget - chains.length);
      notifs
        ..clear()
        ..addAll(chains)
        ..addAll(rest);
    }
    return [...items, ...notifs];
  }
}

/// Localized texts the scheduler needs (built from AppLocalizations).
class AlarmTexts {
  const AlarmTexts({
    required this.prayerName,
    required this.alarmTitle,
    required this.alarmBody,
    required this.stop,
    required this.reminderTitle,
    required this.adhkarTitle,
    required this.adhkarBody,
    required this.channelReminders,
    required this.channelAdhkar,
    required this.killTitle,
    required this.killBody,
  });

  final String Function(Prayer) prayerName;
  final String Function(String prayer) alarmTitle;
  final String Function(String time) alarmBody;
  final String stop;
  final String Function(String prayer) reminderTitle;
  final String Function(String prayer) adhkarTitle;
  final String adhkarBody;
  final String channelReminders;
  final String channelAdhkar;
  final String killTitle;
  final String killBody;
}

/// Platform side: real alarms (alarm package) + notifications.
class AlarmService {
  AlarmService._();
  static final instance = AlarmService._();

  bool _busy = false;
  bool _pending = false;

  static AlarmSettings buildAlarm({
    required int id,
    required DateTime at,
    required AlarmConfig cfg,
    required String title,
    required String body,
    required String stop,
  }) =>
      AlarmSettings(
        id: id,
        dateTime: at,
        assetAudioPath: AlarmSound.resolve(cfg.sound, id).asset,
        loopAudio: true,
        vibrate: cfg.vibrate,
        volume: 1.0, // the adhan should be clearly loud
        fadeDuration: 3,
        warningNotificationOnKill: Platform.isIOS,
        androidFullScreenIntent: true,
        notificationSettings: NotificationSettings(title: title, body: body, stopButton: stop),
      );

  Future<void> reschedule({
    required AppSettings settings,
    required DayTimes Function(DateTime) timesFor,
    required AlarmTexts texts,
    required String Function(DateTime) formatTime,
  }) async {
    if (_busy) {
      _pending = true;
      return;
    }
    _busy = true;
    try {
      final now = DateTime.now();
      final plan = AlarmPlanner.plan(now: now, timesFor: timesFor, settings: settings, ios: Platform.isIOS);
      final alarms = plan.where((p) => p.kind == PlanKind.alarm).toList();
      final wanted = {for (final a in alarms) a.id: a};

      // 1) real alarms — sequential awaits (the plugin requires it on iOS).
      final existing = await Alarm.getAlarms();
      for (final e in existing) {
        final (prayer, snooze) = AlarmPlanner.decode(e.id);
        final keep = wanted.containsKey(e.id) || snooze > 0 || e.id == AlarmPlanner.testAlarmId || prayer == null;
        if (!keep && !await Alarm.isRinging(e.id)) await Alarm.stop(e.id);
      }
      if (Platform.isIOS) await Alarm.setWarningNotificationOnKill(texts.killTitle, texts.killBody);
      for (final a in alarms) {
        final same = existing.where((e) =>
            e.id == a.id && e.dateTime == a.at && e.assetAudioPath == AlarmSound.resolve(a.config!.sound, a.id).asset && e.vibrate == a.config!.vibrate && e.volume == 1.0);
        if (same.isNotEmpty) continue;
        final name = texts.prayerName(a.prayer);
        await Alarm.set(
          alarmSettings: buildAlarm(
            id: a.id,
            at: a.at,
            cfg: a.config!,
            title: texts.alarmTitle(name),
            body: texts.alarmBody(formatTime(a.adhan)),
            stop: texts.stop,
          ),
        );
      }

      // 2) notifications (iOS chain, reminders, adhkar prompts).
      final n = NotificationService.instance;
      await n.cancelScheduledRange();
      for (final item in plan.where((p) => p.kind != PlanKind.alarm)) {
        final name = texts.prayerName(item.prayer);
        switch (item.kind) {
          case PlanKind.chain:
            await n.schedule(
              id: item.id,
              at: item.at,
              title: texts.alarmTitle(name),
              body: texts.alarmBody(formatTime(item.adhan)),
              channel: NotificationService.channelReminders,
              channelName: texts.channelReminders,
              iosSound: AlarmSound.resolve(item.config!.sound, (item.id - NotifIds.chainBase) ~/ 10).iosFile,
              timeSensitive: true,
              payload: 'alarm:${(item.id - NotifIds.chainBase) ~/ 10}',
            );
          case PlanKind.reminder:
            // A child's voice reciting {إن الصلاة كانت على المؤمنين كتابا موقوتا}, rotating daily.
            final voice = AyahVoice.pick(item.id);
            await n.schedule(
              id: item.id,
              at: item.at,
              title: texts.reminderTitle(name),
              body: '﴿${PrayerAyah.text}﴾',
              channel: 'reminder_${voice.id}',
              channelName: '${texts.channelReminders} · ${voice.id.substring(9)}',
              iosSound: voice.iosFile,
              androidSound: voice.androidRaw,
              timeSensitive: true,
            );
          case PlanKind.adhkar:
            await n.schedule(
              id: item.id,
              at: item.at,
              title: texts.adhkarTitle(name),
              body: texts.adhkarBody,
              channel: NotificationService.channelAdhkar,
              channelName: texts.channelAdhkar,
              payload: 'adhkar:${item.prayer.name}',
            );
          case PlanKind.alarm:
            break;
        }
      }
    } catch (e) {
      debugPrint('reschedule failed: $e');
    } finally {
      _busy = false;
      if (_pending) {
        _pending = false;
        await reschedule(settings: settings, timesFor: timesFor, texts: texts, formatTime: formatTime);
      }
    }
  }

  /// Stops a ringing alarm and its iOS backup chain.
  Future<void> stop(int id) async {
    await Alarm.stop(id);
    final base = id - (id % 10); // original (non-snoozed) id
    for (var s = 0; s <= AppConstants.maxSnoozes; s++) {
      for (var k = 0; k < AppConstants.iosChainLength; k++) {
        await NotificationService.instance.cancel(NotifIds.chainBase + (base + s) * 10 + k);
      }
    }
  }

  /// Snoozes [settings] for 5 minutes. Returns false when snoozes are exhausted.
  Future<bool> snooze(AlarmSettings settings) async {
    final (_, count) = AlarmPlanner.decode(settings.id);
    if (count >= AppConstants.maxSnoozes) return false;
    await stop(settings.id);
    final at = DateTime.now().add(const Duration(minutes: AppConstants.snoozeMinutes));
    // 2nd ring: the regular alarm tone — loud enough to wake, calm enough not to startle.
    final next = settings.copyWith(
      id: settings.id + 1,
      dateTime: at,
      assetAudioPath: AlarmSound.snoozeTone.asset,
      volume: 0.95,
      fadeDuration: 6,
    );
    await Alarm.set(alarmSettings: next);
    if (Platform.isIOS) {
      await NotificationService.instance.schedule(
        id: NotifIds.chainBase + next.id * 10,
        at: at,
        title: settings.notificationSettings.title,
        body: settings.notificationSettings.body,
        channel: NotificationService.channelReminders,
        channelName: settings.notificationSettings.title,
        iosSound: AlarmSound.snoozeTone.iosFile,
        timeSensitive: true,
      );
    }
    return true;
  }

  Future<void> testAlarm({required String title, required String body, required String stop, required AlarmConfig cfg}) async {
    await Alarm.stop(AlarmPlanner.testAlarmId);
    await Alarm.set(
      alarmSettings: buildAlarm(
        id: AlarmPlanner.testAlarmId,
        at: DateTime.now().add(const Duration(seconds: 10)),
        cfg: cfg,
        title: title,
        body: body,
        stop: stop,
      ),
    );
  }

  Future<List<AlarmSettings>> upcoming() async {
    final list = await Alarm.getAlarms();
    list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }
}
