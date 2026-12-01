import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/living_sky.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/prayer.dart';
import '../../services/ads_service.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../alarms/alarms_screen.dart';
import '../settings/city_picker.dart';
import 'permissions.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  void _next() {
    if (_index < 3) {
      _pages.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final s = context.read<SettingsController>();
    await s.update((x) => x.copyWith(onboardingDone: true));
    s.scheduleAlarms();
    if (SettingsController.platformEnabled) AdsService.instance.start();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    return Theme(
      data: AppTheme.build(AppThemeChoice.dark, Brightness.dark),
      child: Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: LivingSky(times: s.today, height: double.infinity, fixed: SkyKey.predawn)),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _index = i),
                    children: const [_Welcome(), _LocationStep(), _PermissionsStep(), _AlarmsStep()],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          width: i == _index ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index ? Palette.gold : Colors.white38,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      const Spacer(),
                      SizedBox(
                        width: 170,
                        child: GoldButton(label: _index == 3 ? l.finish : l.next, onPressed: _next),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _StepFrame extends StatelessWidget {
  const _StepFrame({required this.title, required this.body, required this.children, this.icon});
  final String title;
  final String body;
  final List<Widget> children;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        const SizedBox(height: Space.lg),
        Center(
          child: Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [Palette.gold.withValues(alpha: 0.45), Palette.gold.withValues(alpha: 0)]),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Palette.goldGradient,
                boxShadow: Elev.glow(Palette.gold, 0.55),
              ),
              child: Icon(icon ?? Icons.nightlight_round, size: 42, color: Palette.navy),
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        Text(title, textAlign: TextAlign.center, style: t.headlineMedium?.copyWith(shadows: const [Shadow(color: Color(0x88000000), blurRadius: 12)])),
        const SizedBox(height: Space.sm),
        Text(body, textAlign: TextAlign.center, style: t.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.88))),
        const SizedBox(height: Space.lg),
        ...children,
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    return _StepFrame(
      icon: Icons.nightlight_round,
      title: l.obWelcomeTitle,
      body: l.obWelcomeBody,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.xs,
          children: [
            _LangChip(code: 'ar', label: l.arabic, selected: s.settings.localeCode == 'ar'),
            _LangChip(code: 'en', label: l.english, selected: s.settings.localeCode == 'en'),
          ],
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({required this.code, required this.label, required this.selected});
  final String code;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => context.read<SettingsController>().update((s) => s.copyWith(localeCode: code), reschedule: false),
      );
}

class _LocationStep extends StatefulWidget {
  const _LocationStep();

  @override
  State<_LocationStep> createState() => _LocationStepState();
}

class _LocationStepState extends State<_LocationStep> {
  bool _busy = false;
  String? _msg;

  Future<void> _gps() async {
    final l = context.l;
    setState(() => _busy = true);
    final (r, place) = await LocationService.currentPlace(context.lang);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _msg = switch (r) {
        LocationResult.ok => null,
        LocationResult.serviceOff => l.locationServiceOff,
        _ => l.locationDenied,
      };
    });
    if (place != null) await context.read<SettingsController>().update((s) => s.copyWith(location: place));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final loc = s.settings.location;
    return _StepFrame(
      icon: Icons.place_outlined,
      title: l.obLocationTitle,
      body: l.obLocationBody,
      children: [
        GoldButton(label: l.useGps, icon: Icons.my_location, onPressed: _busy ? null : _gps),
        const SizedBox(height: Space.sm),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CityPickerScreen())),
          icon: const Icon(Icons.list_alt),
          label: Text(l.chooseCity),
        ),
        if (_busy) const Padding(padding: EdgeInsets.all(Space.md), child: Center(child: CircularProgressIndicator())),
        if (_msg != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: Text(_msg!, style: const TextStyle(color: Palette.goldSoft)),
          ),
        if (loc != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Palette.mint),
                const SizedBox(width: Space.xs),
                Expanded(child: Text(loc.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
              ],
            ),
          ),
      ],
    );
  }
}

class _PermissionsStep extends StatefulWidget {
  const _PermissionsStep();

  @override
  State<_PermissionsStep> createState() => _PermissionsStepState();
}

class _PermissionsStepState extends State<_PermissionsStep> {
  final Map<String, bool> _ok = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!SettingsController.platformEnabled) return;
    final r = {
      'n': await AppPermissions.notifications(),
      'e': await AppPermissions.exactAlarm(),
      'b': await AppPermissions.battery(),
      'a': await AppPermissions.att(),
    };
    if (mounted) setState(() => _ok.addAll(r));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final items = <(String, IconData, String, String, Future<bool> Function())>[
      ('n', Icons.notifications_active_outlined, l.permNotifications, l.permNotificationsDesc, AppPermissions.requestNotifications),
      if (!Platform.isIOS) ('e', Icons.alarm_on_outlined, l.permExact, l.permExactDesc, () => AppPermissions.requestExactAlarm(context)),
      if (!Platform.isIOS) ('b', Icons.battery_saver_outlined, l.permBattery, l.permBatteryDesc, AppPermissions.requestBattery),
      if (Platform.isIOS) ('a', Icons.ads_click_outlined, l.permAtt, l.permAttDesc, AppPermissions.requestAtt),
    ];
    return _StepFrame(
      icon: Icons.verified_user_outlined,
      title: l.obPermsTitle,
      body: l.obPermsBody,
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: GlassCard(
              color: Colors.white.withValues(alpha: 0.1),
              child: Row(
                children: [
                  Icon(it.$2, color: Palette.gold),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(it.$3, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        Text(it.$4, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  _ok[it.$1] == true
                      ? const Icon(Icons.check_circle, color: Palette.mint)
                      : TextButton(
                          onPressed: () async {
                            await it.$5();
                            await _refresh();
                          },
                          child: Text(l.grant, style: const TextStyle(color: Palette.gold)),
                        ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AlarmsStep extends StatelessWidget {
  const _AlarmsStep();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    return Theme(
      data: AppTheme.build(AppThemeChoice.dark, Brightness.dark),
      child: _StepFrame(
        icon: Icons.alarm,
        title: l.obAlarmsTitle,
        body: l.obAlarmsBody,
        children: [
          for (final p in PrayerX.alarmable) AlarmConfigCard(prayer: p, compact: true),
          const SizedBox(height: Space.sm),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.myMosque, style: Theme.of(context).textTheme.titleMedium),
                Text(l.myMosqueDesc, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: Space.sm),
                if (s.settings.mosque != null)
                  Row(children: [
                    const Icon(Icons.check_circle, color: Palette.mint),
                    const SizedBox(width: 6),
                    Text(l.mosqueSaved),
                  ])
                else
                  OutlinedButton.icon(
                    onPressed: () => saveMosqueHere(context),
                    icon: const Icon(Icons.mosque_outlined),
                    label: Text(l.setMosqueHere),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Saves the current GPS position as "My mosque" (stored on-device only).
Future<void> saveMosqueHere(BuildContext context) async {
  final l = context.l;
  final settings = context.read<SettingsController>();
  final messenger = ScaffoldMessenger.of(context);
  final (r, place) = await LocationService.currentPlace(context.lang);
  if (place == null) {
    messenger.showSnackBar(SnackBar(content: Text(r == LocationResult.serviceOff ? l.locationServiceOff : l.locationDenied)));
    return;
  }
  await settings.update((s) => s.copyWith(mosque: place), reschedule: false);
  messenger.showSnackBar(SnackBar(content: Text(l.mosqueSaved)));
}
