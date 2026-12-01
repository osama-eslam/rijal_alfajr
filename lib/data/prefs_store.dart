import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/prayer.dart';
import 'models/quran_models.dart';
import 'models/settings.dart';

/// Single local store (shared_preferences + JSON). Nothing leaves the device.
class PrefsStore {
  PrefsStore(this._p);
  final SharedPreferences _p;

  static Future<PrefsStore> open() async => PrefsStore(await SharedPreferences.getInstance());

  static const _kSettings = 'settings_v1';
  static const _kLogs = 'logs_v1';
  static const _kMeta = 'meta_v1';
  static const _kLastRead = 'quran_last_v1';
  static const _kBookmarks = 'quran_bookmarks_v1';
  static const _kWird = 'wird_v1';
  static const _kAlarmMeta = 'alarm_meta_v1';

  Map<String, dynamic>? _json(String k) {
    final s = _p.getString(k);
    if (s == null) return null;
    try {
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> _put(String k, Object v) => _p.setString(k, jsonEncode(v));

  AppSettings loadSettings() {
    final j = _json(_kSettings);
    return j == null ? AppSettings() : AppSettings.fromJson(j);
  }

  Future<void> saveSettings(AppSettings s) => _put(_kSettings, s.toJson());

  Map<String, DayLog> loadLogs() {
    final j = _json(_kLogs) ?? {};
    return j.map((k, v) => MapEntry(k, DayLog.fromJson(Map<String, dynamic>.from(v as Map))));
  }

  Future<void> saveLogs(Map<String, DayLog> logs) =>
      _put(_kLogs, logs.map((k, v) => MapEntry(k, v.toJson())));

  /// Misc progress metadata (manual edit timestamps, ad counters, achievements seen...).
  Map<String, dynamic> loadMeta() => _json(_kMeta) ?? {};
  Future<void> saveMeta(Map<String, dynamic> m) => _put(_kMeta, m);

  AyahRef? loadLastRead() => AyahRef.fromJson(_json(_kLastRead));
  Future<void> saveLastRead(AyahRef r) => _put(_kLastRead, r.toJson());

  List<Bookmark> loadBookmarks() {
    final s = _p.getString(_kBookmarks);
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List).map((e) => Bookmark.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarks(List<Bookmark> b) => _put(_kBookmarks, b.map((e) => e.toJson()).toList());

  WirdPlan? loadWird() {
    final j = _json(_kWird);
    return j == null ? null : WirdPlan.fromJson(j);
  }

  Future<void> saveWird(WirdPlan? w) => w == null ? _p.remove(_kWird) : _put(_kWird, w.toJson());

  /// Alarm id -> {prayer, adhan} so the ring screen can show details.
  Map<String, dynamic> loadAlarmMeta() => _json(_kAlarmMeta) ?? {};
  Future<void> saveAlarmMeta(Map<String, dynamic> m) => _put(_kAlarmMeta, m);

  Future<void> clearAll() => _p.clear();
}
