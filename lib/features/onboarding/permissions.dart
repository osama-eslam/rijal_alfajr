import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/l10n.dart';
import '../../services/notification_service.dart';

/// Permission helpers shared by onboarding and the diagnostics screen.
class AppPermissions {
  AppPermissions._();

  static Future<bool> notifications() async => NotificationService.instance.enabled();

  static Future<bool> requestNotifications() => NotificationService.instance.requestPermission();

  static Future<bool> exactAlarm() async {
    if (!Platform.isAndroid) return true;
    return (await Permission.scheduleExactAlarm.status).isGranted;
  }

  /// Friendly explainer, then the system page.
  static Future<bool> requestExactAlarm(BuildContext context) async {
    if (!Platform.isAndroid) return true;
    if (await exactAlarm()) return true;
    if (!context.mounted) return false;
    final l = context.l;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.exactAlarmExplainTitle),
        content: Text(l.exactAlarmExplainBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.openSettings)),
        ],
      ),
    );
    if (go != true) return false;
    return (await Permission.scheduleExactAlarm.request()).isGranted;
  }

  static Future<bool> battery() async {
    if (!Platform.isAndroid) return true;
    return (await Permission.ignoreBatteryOptimizations.status).isGranted;
  }

  static Future<bool> requestBattery() async {
    if (!Platform.isAndroid) return true;
    return (await Permission.ignoreBatteryOptimizations.request()).isGranted;
  }

  static Future<bool> att() async {
    if (!Platform.isIOS) return true;
    return await AppTrackingTransparency.trackingAuthorizationStatus != TrackingStatus.notDetermined;
  }

  static Future<bool> requestAtt() async {
    if (!Platform.isIOS) return true;
    await AppTrackingTransparency.requestTrackingAuthorization();
    return true;
  }
}
