import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Notification ids are partitioned by range so they never collide.
class NotifIds {
  NotifIds._();
  static const chainBase = 100000000; // iOS alarm chain: base + alarmId*10 + k
  static const reminderBase = 200000000; // Dhuhr/Isha: base + day*10 + code
  static const adhkarBase = 300000000; // post-prayer adhkar prompt
  static const wird = 400000001;
  static const test = 500000000;
  static bool isScheduledRange(int id) => id >= chainBase && id < wird;
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  final StreamController<String> taps = StreamController<String>.broadcast();
  String? launchPayload;
  bool _ready = false;

  static const channelReminders = 'prayer_reminders';
  static const channelAdhkar = 'adhkar_prompts';
  static const channelWird = 'wird_reminder';

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // fall back to UTC-based local
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: darwin),
      onDidReceiveNotificationResponse: (r) {
        if (r.payload != null) taps.add(r.payload!);
      },
    );
    final launch = await plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      launchPayload = launch!.notificationResponse?.payload;
    }
    _ready = true;
  }

  Future<bool> requestPermission() async {
    if (Platform.isIOS) {
      return await plugin
              .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, sound: true, badge: true) ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission() ??
        false;
  }

  Future<bool> enabled() async {
    if (Platform.isIOS) {
      final p = await plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.checkPermissions();
      return p?.isEnabled ?? false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled() ??
        false;
  }

  Future<void> requestFullScreenIntent() async {
    await plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestFullScreenIntentPermission();
  }

  NotificationDetails _details(String channel, String channelName,
          {String? iosSound, String? androidSound, bool timeSensitive = false}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          sound: androidSound == null ? null : RawResourceAndroidNotificationSound(androidSound),
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBanner: true,
          sound: iosSound,
          interruptionLevel: timeSensitive ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
        ),
      );

  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String channel,
    required String channelName,
    String? payload,
    String? iosSound,
    String? androidSound,
    bool timeSensitive = false,
    bool dailyRepeat = false,
  }) async {
    final when = tz.TZDateTime.from(at, tz.local);
    if (!dailyRepeat && when.isBefore(tz.TZDateTime.now(tz.local))) return;
    try {
      await plugin.zonedSchedule(
        id: id,
        scheduledDate: when,
        notificationDetails: _details(channel, channelName, iosSound: iosSound, androidSound: androidSound, timeSensitive: timeSensitive),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
        matchDateTimeComponents: dailyRepeat ? DateTimeComponents.time : null,
      );
    } catch (_) {
      // never crash scheduling because of one item
    }
  }

  Future<void> cancel(int id) => plugin.cancel(id: id);

  Future<void> cancelScheduledRange() async {
    final pending = await plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (NotifIds.isScheduledRange(p.id)) await plugin.cancel(id: p.id);
    }
  }
}
