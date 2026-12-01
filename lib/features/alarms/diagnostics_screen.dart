import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../services/notification_service.dart';
import '../../services/system_channel.dart';
import '../onboarding/permissions.dart';

/// "Alarm not ringing?" — checks permissions/battery/DND with shortcuts.
class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> with WidgetsBindingObserver {
  Map<String, bool?> _r = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final filter = await SystemChannel.interruptionFilter();
    final r = <String, bool?>{
      'n': await AppPermissions.notifications(),
      if (Platform.isAndroid) 'e': await AppPermissions.exactAlarm(),
      if (Platform.isAndroid) 'b': await AppPermissions.battery(),
      if (Platform.isAndroid) 'f': await SystemChannel.canUseFullScreenIntent(),
      if (Platform.isAndroid) 'd': filter == null ? null : filter <= 1,
    };
    if (mounted) setState(() => _r = r);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final rows = <(String, String, String?, Future<void> Function())>[
      ('n', l.diagNotifications, null, () async {
        await AppPermissions.requestNotifications();
        await SystemChannel.openNotificationSettings();
      }),
      if (Platform.isAndroid) ('e', l.diagExact, null, () async => SystemChannel.openExactAlarmSettings()),
      if (Platform.isAndroid) ('b', l.diagBattery, null, () async {
        if (!await AppPermissions.requestBattery()) await SystemChannel.openBatterySettings();
      }),
      if (Platform.isAndroid) ('f', l.diagFullScreen, null, () => NotificationService.instance.requestFullScreenIntent()),
      if (Platform.isAndroid) ('d', l.diagDnd, l.diagDndNote, () async => SystemChannel.openDndSettings()),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.diagTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          Text(l.diagIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: Space.md),
          for (final r in rows)
            GlassCard(
              margin: const EdgeInsets.only(bottom: Space.sm),
              child: Row(
                children: [
                  Icon(
                    _r[r.$1] == null
                        ? Icons.help_outline
                        : _r[r.$1]!
                            ? Icons.check_circle_rounded
                            : Icons.error_rounded,
                    color: _r[r.$1] == null ? c.muted : (_r[r.$1]! ? c.success : Palette.rose),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.$2, style: Theme.of(context).textTheme.titleSmall),
                        if (r.$3 != null) Text(r.$3!, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (_r[r.$1] != true)
                    TextButton(
                      onPressed: () async {
                        await r.$4();
                        await _check();
                      },
                      child: Text(l.diagFix),
                    )
                  else
                    Text(l.diagOk, style: TextStyle(color: c.success)),
                ],
              ),
            ),
          const SizedBox(height: Space.sm),
          GlassCard(
            child: Text(Platform.isIOS ? l.diagIosNote : l.diagOemNote, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(height: Space.md),
          OutlinedButton.icon(
            onPressed: SystemChannel.openAppSettings,
            icon: const Icon(Icons.settings_applications_outlined),
            label: Text(l.openSettings),
          ),
        ],
      ),
    );
  }
}
