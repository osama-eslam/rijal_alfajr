import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../core/l10n.dart';
import '../core/utils/dates.dart';
import '../data/models/prayer.dart';
import '../data/models/quran_models.dart';
import '../data/models/settings.dart';
import '../data/prefs_store.dart';
import '../data/quran_repository.dart';
import '../services/ads_service.dart';
import '../services/alarm_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../services/streak_service.dart';
import '../services/wird_service.dart';

/// Settings + prayer-time calculator. Any change triggers an alarm reschedule.
class SettingsController extends ChangeNotifier {
  SettingsController(this.store) : settings = store.loadSettings() {
    calc = PrayerCalculator.fromSettings(settings);
  }

  final PrefsStore store;
  AppSettings settings;
  late PrayerCalculator calc;
  final Map<String, DayTimes> _cache = {};

  /// When false, platform side effects (alarms/notifications) are skipped (tests).
  static bool platformEnabled = true;

  DayTimes timesFor(DateTime d) => _cache.putIfAbsent(Dates.key(d), () => calc.timesFor(d));
  DayTimes get today => timesFor(DateTime.now());

  Future<void> update(AppSettings Function(AppSettings s) f, {bool reschedule = true}) async {
    settings = f(settings);
    calc = PrayerCalculator.fromSettings(settings);
    _cache.clear();
    notifyListeners();
    await store.saveSettings(settings);
    if (reschedule) scheduleAlarms();
  }

  Timer? _debounce;
  void scheduleAlarms() {
    if (!platformEnabled || !settings.onboardingDone) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      final l = lookupAppLocalizations(Locale(settings.localeCode));
      AlarmService.instance.reschedule(
        settings: settings,
        timesFor: timesFor,
        formatTime: (t) => DateFormat.jm(settings.localeCode).format(t),
        texts: AlarmTexts(
          prayerName: l.prayer,
          alarmTitle: l.alarmNotifTitle,
          alarmBody: l.alarmNotifBody,
          stop: l.stopAlarm,
          reminderTitle: l.reminderNotifTitle,
          adhkarTitle: l.adhkarNotifTitle,
          adhkarBody: l.adhkarNotifBody,
          channelReminders: l.channelReminders,
          channelAdhkar: l.channelAdhkar,
          killTitle: l.killTitle,
          killBody: l.killBody,
        ),
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

/// Fajr check-ins, five-prayer tracker, streaks, manual edits, ad counters.
class ProgressController extends ChangeNotifier {
  ProgressController(this.store)
      : logs = store.loadLogs(),
        _meta = store.loadMeta();

  final PrefsStore store;
  final Map<String, DayLog> logs;
  final Map<String, dynamic> _meta;

  DayLog dayLog(DateTime d) => logs[Dates.key(d)] ?? DayLog();
  PrayerEntry entry(DateTime d, Prayer p) => dayLog(d).of(p);

  StreakStats get stats => StreakService.stats(logs, DateTime.now());

  List<DateTime> get manualEdits =>
      ((_meta['edits'] as List?) ?? const []).map((e) => DateTime.parse(e as String)).toList();
  int get editsLeft => StreakService.editsLeft(manualEdits, DateTime.now());

  Future<void> _save() async {
    notifyListeners();
    await store.saveLogs(logs);
    await store.saveMeta(_meta);
  }

  void _set(DateTime d, Prayer p, PrayerEntry e) {
    final k = Dates.key(d);
    final log = logs[k] ?? DayLog();
    if (e.status == PrayerStatus.none) {
      log.entries.remove(p);
    } else {
      log.entries[p] = e;
    }
    logs[k] = log;
  }

  /// Returns true if an interstitial should be shown after this check-in.
  Future<bool> checkinFajr(DayTimes t, FajrPlace place, DateTime firstUse) async {
    final now = DateTime.now();
    _set(now, Prayer.fajr, StreakService.fajrCheckin(now, t, place));
    final since = ((_meta['adCount'] as num?)?.toInt() ?? 0) + 1;
    final last = DateTime.tryParse(_meta['adLast'] as String? ?? '');
    final show = InterstitialPolicy.shouldShow(now: now, firstUse: firstUse, checkinsSinceLast: since, lastShown: last);
    _meta['adCount'] = show ? 0 : since;
    if (show) _meta['adLast'] = now.toIso8601String();
    await _save();
    return show;
  }

  Future<void> setPrayer(DateTime d, Prayer p, PrayerEntry e) async {
    _set(d, p, e.copyWith(at: e.at ?? DateTime.now()));
    await _save();
  }

  /// Manual edit of a past day (last 7 days, max 2 per week).
  Future<bool> manualEdit(DateTime day, Prayer p, PrayerEntry e) async {
    final now = DateTime.now();
    if (!StreakService.isEditableDay(day, now) || editsLeft <= 0) return false;
    _set(day, p, e.copyWith(manual: true));
    _meta['edits'] = [...manualEdits.map((x) => x.toIso8601String()), now.toIso8601String()];
    await _save();
    return true;
  }

  Future<void> clear() async {
    logs.clear();
    _meta.clear();
    await _save();
  }
}

/// Quran data, last position and bookmarks.
class QuranController extends ChangeNotifier {
  QuranController(this.store)
      : lastRead = store.loadLastRead(),
        bookmarks = store.loadBookmarks();

  final PrefsStore store;
  QuranRepository? repo;
  Object? error;
  AyahRef? lastRead;
  final List<Bookmark> bookmarks;
  Future<void>? _loading;

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      repo = await QuranRepository.load();
    } catch (e) {
      error = e;
    }
    notifyListeners();
  }

  void setLastRead(AyahRef r) {
    if (lastRead == r) return;
    lastRead = r;
    store.saveLastRead(r);
    notifyListeners();
  }

  bool isBookmarked(AyahRef r) => bookmarks.any((b) => b.ref == r);

  Future<void> addBookmark(AyahRef r, String note) async {
    bookmarks.removeWhere((b) => b.ref == r);
    bookmarks.insert(0, Bookmark(ref: r, createdAt: DateTime.now(), note: note));
    notifyListeners();
    await store.saveBookmarks(bookmarks);
  }

  Future<void> removeBookmark(AyahRef r) async {
    bookmarks.removeWhere((b) => b.ref == r);
    notifyListeners();
    await store.saveBookmarks(bookmarks);
  }
}

/// Khatma planner state + daily reminder.
class WirdController extends ChangeNotifier {
  WirdController(this.store) : plan = store.loadWird();

  final PrefsStore store;
  WirdPlan? plan;

  int get todayIndex => plan == null ? 0 : WirdMath.dayIndex(plan!, DateTime.now());
  (int, int)? get todayPortion => plan == null ? null : WirdMath.portion(plan!.days, todayIndex);
  bool get todayDone => plan?.completedDays.contains(todayIndex) ?? false;
  double get progress => plan == null ? 0 : WirdMath.progress(plan!);
  bool get finished => plan != null && WirdMath.finished(plan!);

  /// Days behind: past plan days with pages that were not marked done.
  int get behind {
    if (plan == null) return 0;
    var n = 0;
    for (var d = 0; d < todayIndex && d < WirdMath.effectiveDays(plan!.days); d++) {
      if (!plan!.completedDays.contains(d)) n++;
    }
    return n;
  }

  Future<void> create(int days, String locale) async {
    plan = WirdPlan(days: days, start: Dates.dateOnly(DateTime.now()));
    await _persist(locale);
  }

  /// Marks the earliest not-done day up to today (so catching up works naturally).
  Future<void> markDone(String locale) async {
    if (plan == null) return;
    final days = {...plan!.completedDays};
    var target = todayIndex;
    for (var d = 0; d <= todayIndex; d++) {
      if (!days.contains(d) && WirdMath.portion(plan!.days, d) != null) {
        target = d;
        break;
      }
    }
    days.add(target);
    plan = plan!.copyWith(completedDays: days);
    await _persist(locale);
  }

  /// Portion to read next (earliest not-done day up to today).
  (int, int)? get nextPortion {
    if (plan == null) return null;
    for (var d = 0; d <= todayIndex; d++) {
      if (!plan!.completedDays.contains(d)) return WirdMath.portion(plan!.days, d);
    }
    return WirdMath.portion(plan!.days, todayIndex + 1);
  }

  Future<void> setReminder({bool? on, int? minutes, required String locale}) async {
    if (plan == null) return;
    plan = plan!.copyWith(reminderOn: on, reminderMinutes: minutes);
    await _persist(locale);
  }

  Future<void> reset() async {
    plan = null;
    notifyListeners();
    await store.saveWird(null);
    if (SettingsController.platformEnabled) await NotificationService.instance.cancel(NotifIds.wird);
  }

  Future<void> _persist(String locale) async {
    notifyListeners();
    await store.saveWird(plan);
    if (!SettingsController.platformEnabled) return;
    final n = NotificationService.instance;
    await n.cancel(NotifIds.wird);
    final p = plan;
    if (p == null || !p.reminderOn || WirdMath.finished(p)) return;
    final l = lookupAppLocalizations(Locale(locale));
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, p.reminderMinutes ~/ 60, p.reminderMinutes % 60);
    if (!at.isAfter(now)) at = Dates.addDays(at, 1).add(Duration(minutes: p.reminderMinutes));
    await n.schedule(
      id: NotifIds.wird,
      at: at,
      title: l.wirdNotifTitle,
      body: l.wirdNotifBody,
      channel: NotificationService.channelWird,
      channelName: l.channelWird,
      payload: 'wird',
      dailyRepeat: true,
    );
  }
}
