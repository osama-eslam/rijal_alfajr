import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/prayer.dart';
import '../../data/models/settings.dart';
import '../../services/alarm_service.dart';
import '../../services/system_channel.dart';
import '../../state/app_state.dart';
import 'diagnostics_screen.dart';

class AlarmsScreen extends StatefulWidget {
  const AlarmsScreen({super.key});

  @override
  State<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends State<AlarmsScreen> {
  Future<List<AlarmSettings>>? _upcoming;

  void _reload() {
    if (!SettingsController.platformEnabled) return;
    setState(() => _upcoming = Future.delayed(const Duration(milliseconds: 900), AlarmService.instance.upcoming));
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final st = s.settings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l.alarmsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          for (final p in PrayerX.alarmable) AlarmConfigCard(prayer: p, onChanged: _reload),
          SectionHeader(l.remindersTitle, icon: Icons.notifications_none_rounded),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l.dhuhrReminder),
                  subtitle: Text(l.reminderDesc),
                  value: st.dhuhrReminder,
                  onChanged: (v) => s.update((x) => x.copyWith(dhuhrReminder: v)),
                ),
                SwitchListTile(
                  title: Text(l.ishaReminder),
                  subtitle: Text(l.reminderDesc),
                  value: st.ishaReminder,
                  onChanged: (v) => s.update((x) => x.copyWith(ishaReminder: v)),
                ),
                SwitchListTile(
                  title: Text(l.adhkarReminder),
                  subtitle: Text(l.adhkarReminderDesc),
                  value: st.adhkarReminder,
                  onChanged: (v) => s.update((x) => x.copyWith(adhkarReminder: v)),
                ),
              ],
            ),
          ),
          SectionHeader(l.stopChallengeTitle, icon: Icons.psychology_alt_outlined),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final c in StopChallenge.values)
                AppChip(
                  label: switch (c) {
                    StopChallenge.none => l.stopNone,
                    StopChallenge.hold => l.stopHold,
                    StopChallenge.math => l.stopMath,
                    StopChallenge.dua => l.stopDua,
                  },
                  selected: st.stopChallenge == c,
                  onTap: () => s.update((x) => x.copyWith(stopChallenge: c), reschedule: false),
                ),
            ],
          ),
          const SizedBox(height: Space.lg),
          GoldButton(
            label: l.testAlarm,
            icon: Icons.play_circle_outline,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await AlarmService.instance.testAlarm(
                title: l.testAlarmTitle,
                body: l.alarmRingTitle(l.prayerFajr),
                stop: l.stopAlarm,
                cfg: st.alarmFor(Prayer.fajr),
              );
              messenger.showSnackBar(SnackBar(content: Text(l.testAlarmScheduled)));
            },
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const DiagnosticsScreen())),
            icon: const Icon(Icons.healing_outlined),
            label: Text(l.alarmNotRinging),
          ),
          SectionHeader(l.upcomingAlarms, icon: Icons.event_note_outlined),
          FutureBuilder<List<AlarmSettings>>(
            future: _upcoming,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Skeleton(height: 48, count: 3);
              final list = (snap.data ?? []).where((a) => a.dateTime.isAfter(DateTime.now())).take(9).toList();
              if (list.isEmpty) return EmptyState(icon: Icons.alarm_off_rounded, message: l.noUpcoming);
              return GlassCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Column(
                  children: [
                    for (final a in list)
                      ListTile(
                        dense: true,
                        leading: Icon(Icons.alarm, color: AppColors.of(context).accent),
                        title: Text(() {
                          final (p, _) = AlarmPlanner.decode(a.id);
                          return p == null ? l.testAlarmTitle : l.alarmFor(l.prayer(p));
                        }()),
                        trailing: Text(l.nextScheduledAt(Fmt.shortDate(a.dateTime, context.lang), Fmt.time(a.dateTime, context.lang))),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Per-prayer alarm configuration card (also used in onboarding).
class AlarmConfigCard extends StatelessWidget {
  const AlarmConfigCard({super.key, required this.prayer, this.compact = false, this.onChanged});
  final Prayer prayer;
  final bool compact;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final cfg = s.settings.alarmFor(prayer);
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    void set(AlarmConfig n) {
      s.update((x) => x.copyWith(alarms: {...x.alarms, prayer: n}));
      onChanged?.call();
    }

    final adhan = s.today.of(prayer);
    return GlassCard(
      margin: const EdgeInsets.only(top: Space.sm),
      glow: cfg.enabled && prayer == Prayer.fajr ? Palette.gold : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Palette.prayerGradient(prayer.index),
                  boxShadow: cfg.enabled ? Elev.glow(Palette.gold, 0.3) : null,
                ),
                child: Icon(prayerIcon(prayer.index), color: Colors.white, size: 26),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.alarmFor(l.prayer(prayer)), style: t.titleMedium),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: (t.headlineMedium ?? const TextStyle()).copyWith(
                        color: cfg.enabled ? c.accent : c.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        height: 1.15,
                      ),
                      child: Text(Fmt.time(adhan.subtract(Duration(minutes: cfg.enabled ? cfg.minutesBefore : 0)), context.lang)),
                    ),
                    Text(
                      cfg.enabled
                          ? '${cfg.minutesBefore == 0 ? l.atAdhan : l.minutesBefore(cfg.minutesBefore)} · ${l.adhanAt(Fmt.time(adhan, context.lang))}'
                          : l.adhanAt(Fmt.time(adhan, context.lang)),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(value: cfg.enabled, onChanged: (v) => set(cfg.copyWith(enabled: v))),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: !cfg.enabled
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(l.minutesBeforeAdhan, style: t.bodySmall),
                          Expanded(
                            child: Slider(
                              value: cfg.minutesBefore.toDouble(),
                              min: 0,
                              max: 90,
                              divisions: 18,
                              label: l.minutesShort(cfg.minutesBefore),
                              onChanged: (v) => set(cfg.copyWith(minutesBefore: v.round())),
                            ),
                          ),
                          SizedBox(width: 48, child: Text(l.minutesShort(cfg.minutesBefore), style: t.labelMedium)),
                        ],
                      ),
                      if (!compact) ...[
                        Material(
                          color: c.accent.withValues(alpha: 0.1),
                          borderRadius: Radii.chip,
                          child: ListTile(
                            leading: Icon(AlarmSound.byId(cfg.sound).adhan ? Icons.mosque_rounded : Icons.music_note_rounded),
                            title: Text(l.sound, style: t.bodySmall),
                            subtitle: Text(l.soundName(cfg.sound), style: t.titleSmall?.copyWith(color: c.accent)),
                            trailing: const Icon(Icons.expand_more_rounded),
                            onTap: () async {
                              final picked = await showModalBottomSheet<String>(
                                context: context,
                                builder: (ctx) => _SoundPicker(selected: cfg.sound),
                              );
                              SystemChannel.stopAsset();
                              if (picked != null) set(cfg.copyWith(sound: picked));
                            },
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(l.vibrate),
                                value: cfg.vibrate,
                                onChanged: (v) => set(cfg.copyWith(vibrate: v)),
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(l.snooze),
                                subtitle: Text(l.snoozeDesc, style: t.labelSmall),
                                value: cfg.snooze,
                                onChanged: (v) => set(cfg.copyWith(snooze: v)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}


/// Ordered sound list with a preview button for each voice.
class _SoundPicker extends StatelessWidget {
  const _SoundPicker({required this.selected});
  final String selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        children: [
          Text(l.sound, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Space.sm),
          for (final snd in AlarmSound.all)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
                onTap: () => Navigator.pop(context, snd.id),
                child: Row(
                  children: [
                    Icon(
                      snd.id == selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                      color: snd.id == selected ? c.accent : c.muted,
                    ),
                    const SizedBox(width: Space.sm),
                    Icon(snd.adhan ? Icons.mosque_rounded : Icons.music_note_rounded, size: 20, color: c.accent),
                    const SizedBox(width: Space.xs),
                    Expanded(child: Text(l.soundName(snd.id), style: Theme.of(context).textTheme.titleSmall)),
                    if (snd.id == AlarmSound.randomAdhanId)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Icon(Icons.shuffle_rounded, color: c.accent),
                      )
                    else
                      IconButton(
                        tooltip: l.play,
                        icon: Icon(Icons.play_circle_fill_rounded, color: c.accent),
                        onPressed: () => SystemChannel.playAsset(snd.asset),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
