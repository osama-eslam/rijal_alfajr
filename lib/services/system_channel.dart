import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Small native bridge (MainActivity.kt / AppDelegate.swift) for things no
/// allowed package covers: keep-screen-on, show-over-lockscreen and deep links
/// into the right system settings pages for the "Alarm not ringing?" screen.
class SystemChannel {
  SystemChannel._();
  static const _c = MethodChannel('rijal_alfajr/system');

  /// Recitation playback state: idle / loading / playing / done / error.
  static final ValueNotifier<String> audioState = ValueNotifier('idle');
  static bool _listening = false;

  static void _listen() {
    if (_listening) return;
    _listening = true;
    _c.setMethodCallHandler((call) async {
      if (call.method == 'audioState') audioState.value = call.arguments as String;
    });
  }

  /// Streams a recitation URL (Quran reader double-tap).
  static Future<void> playUrl(String url) async {
    _listen();
    audioState.value = 'loading';
    await _call('playUrl', url);
    Future.delayed(const Duration(seconds: 15), () {
      if (audioState.value == 'loading') audioState.value = 'error';
    });
  }

  static Future<T?> _call<T>(String m, [Object? args]) async {
    try {
      return await _c.invokeMethod<T>(m, args);
    } catch (_) {
      return null;
    }
  }

  static Future<void> keepScreenOn(bool on) => _call('keepScreenOn', on);

  /// Sound preview (Settings → sound lab, Home ayah button).
  static Future<void> playAsset(String asset) => _call('playAsset', asset);
  static Future<void> stopAsset() async {
    await _call('stopAsset');
    audioState.value = 'idle';
  }
  static Future<void> showWhenLocked(bool on) async {
    if (Platform.isAndroid) await _call('showWhenLocked', on);
  }

  static Future<void> openExactAlarmSettings() => _call('openExactAlarmSettings');
  static Future<void> openBatterySettings() => _call('openBatterySettings');
  static Future<void> openNotificationSettings() => _call('openNotificationSettings');
  static Future<void> openDndSettings() => _call('openDndSettings');
  static Future<void> openFullScreenIntentSettings() => _call('openFullScreenIntentSettings');
  static Future<void> openAppSettings() => _call('openAppSettings');

  /// Android NotificationManager interruption filter: 1 = all (DND off), >1 = DND on.
  static Future<int?> interruptionFilter() => _call<int>('interruptionFilter');
  static Future<bool?> canScheduleExact() => _call<bool>('canScheduleExact');
  static Future<bool?> canUseFullScreenIntent() => _call<bool>('canUseFullScreenIntent');
  static Future<bool?> isIgnoringBattery() => _call<bool>('isIgnoringBattery');
}
