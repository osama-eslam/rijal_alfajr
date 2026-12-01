import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/ad_config.dart';
import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/prayer.dart';
import '../../data/models/settings.dart';
import '../../state/app_state.dart';
import '../alarms/diagnostics_screen.dart';
import '../challenge/challenge_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../common/ad_banner.dart';
import '../common/support_card.dart';
import '../../services/system_channel.dart';
import 'about_screen.dart';
import 'city_picker.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final st = s.settings;
    final t = Theme.of(context).textTheme;

    Widget group(List<Widget> children) => GlassCard(padding: const EdgeInsets.symmetric(vertical: Space.xs), child: Column(children: children));

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          SectionHeader(l.general, icon: Icons.tune),
          group([
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(l.language),
              trailing: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'ar', label: Text(l.arabic)),
                  ButtonSegment(value: 'en', label: Text(l.english)),
                ],
                selected: {st.localeCode},
                showSelectedIcon: false,
                onSelectionChanged: (v) => s.update((x) => x.copyWith(localeCode: v.first)),
              ),
            ),
            ListTile(leading: const Icon(Icons.palette_outlined), title: Text(l.theme)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
              child: Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final th in AppThemeChoice.values)
                    AppChip(
                      label: switch (th) {
                        AppThemeChoice.system => l.themeSystem,
                        AppThemeChoice.light => l.themeLight,
                        AppThemeChoice.dark => l.themeDark,
                        AppThemeChoice.sepia => l.themeSepia,
                      },
                      selected: st.theme == th,
                      onTap: () => s.update((x) => x.copyWith(theme: th), reschedule: false),
                    ),
                ],
              ),
            ),
          ]),
          SectionHeader(l.prayerSettings, icon: Icons.schedule),
          group([
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(l.location),
              subtitle: Text(st.location?.name ?? l.noLocationBanner),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CityPickerScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.calculate_outlined),
              title: Text(l.calcMethod),
              subtitle: Text(l.methodName(st.method.name)),
              onTap: () async {
                final m = await showModalBottomSheet<CalcMethodChoice>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final m in CalcMethodChoice.values)
                          ListTile(
                            title: Text(l.methodName(m.name)),
                            trailing: m == st.method ? const Icon(Icons.check) : null,
                            onTap: () => Navigator.pop(ctx, m),
                          ),
                      ],
                    ),
                  ),
                );
                if (m != null) await s.update((x) => x.copyWith(method: m));
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.wb_sunny_outlined),
              title: Text(l.asrMadhab),
              subtitle: Text(st.hanafiAsr ? l.asrHanafi : l.asrStandard),
              value: st.hanafiAsr,
              onChanged: (v) => s.update((x) => x.copyWith(hanafiAsr: v)),
            ),
            ExpansionTile(
              leading: const Icon(Icons.more_time),
              title: Text(l.adjustments, style: t.titleSmall),
              children: [
                for (final p in Prayer.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    child: Row(
                      children: [
                        SizedBox(width: 72, child: Text(l.prayer(p))),
                        Expanded(
                          child: Slider(
                            value: (st.adjustments[p] ?? 0).toDouble(),
                            min: -10,
                            max: 10,
                            divisions: 20,
                            label: '${st.adjustments[p] ?? 0}',
                            onChanged: (v) => s.update((x) => x.copyWith(adjustments: {...x.adjustments, p: v.round()})),
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '${(st.adjustments[p] ?? 0) > 0 ? '+' : ''}${st.adjustments[p] ?? 0} · ${Fmt.time(s.today.of(p), context.lang)}',
                            style: t.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ]),
          SectionHeader(l.alarmsAndReminders, icon: Icons.alarm),
          group([
            ListTile(
              leading: const Icon(Icons.healing_outlined),
              title: Text(l.alarmNotRinging),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const DiagnosticsScreen())),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.auto_awesome_outlined),
              title: Text(l.adhkarReminder),
              subtitle: Text(l.adhkarReminderDesc),
              value: st.adhkarReminder,
              onChanged: (v) => s.update((x) => x.copyWith(adhkarReminder: v)),
            ),
          ]),
          SectionHeader(l.mosqueSection, icon: Icons.mosque_outlined),
          group([
            ListTile(
              leading: const Icon(Icons.mosque),
              title: Text(l.myMosque),
              subtitle: Text(st.mosque?.name ?? l.noMosque),
              trailing: st.mosque == null
                  ? null
                  : IconButton(
                      tooltip: l.clearMosque,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => s.update((x) => x.copyWith(clearMosque: true, proximityCheck: false), reschedule: false),
                    ),
              onTap: () => saveMosqueHere(context),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.radar),
              title: Text(l.proximityCheck),
              subtitle: Text(l.proximityDesc),
              value: st.proximityCheck && st.mosque != null,
              onChanged: st.mosque == null ? null : (v) => s.update((x) => x.copyWith(proximityCheck: v), reschedule: false),
            ),
          ]),
          SectionHeader(l.challengeSettings, icon: Icons.flag_outlined),
          group([
            ListTile(
              leading: const Icon(Icons.flag),
              title: Text(l.challengeTitle),
              subtitle: Text('${l.wirdDays(st.challengeDays)} · ${Fmt.shortDate(st.challengeStart, context.lang)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ChallengeScreen())),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
              child: TextFormField(
                initialValue: st.displayName,
                maxLength: 30,
                decoration: InputDecoration(labelText: l.displayName, hintText: l.shareNameHint),
                onChanged: (v) => s.update((x) => x.copyWith(displayName: v.trim()), reschedule: false),
              ),
            ),
          ]),
          SectionHeader(l.quranSettings, icon: Icons.menu_book_outlined),
          group([
            ListTile(
              leading: const Icon(Icons.record_voice_over_rounded),
              title: Text(l.reciter),
              subtitle: Text('${l.reciterName(st.reciter)}\n${l.recitationSource}'),
              isThreeLine: true,
              onTap: () async {
                final id = await showModalBottomSheet<String>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final r in Reciter.all)
                          ListTile(
                            title: Text(l.reciterName(r.id)),
                            trailing: r.id == st.reciter ? const Icon(Icons.check_rounded) : null,
                            onTap: () => Navigator.pop(ctx, r.id),
                          ),
                      ],
                    ),
                  ),
                );
                if (id != null) await s.update((x) => x.copyWith(reciter: id), reschedule: false);
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.light_mode_outlined),
              title: Text(l.keepScreenOn),
              value: st.keepScreenOn,
              onChanged: (v) => s.update((x) => x.copyWith(keepScreenOn: v), reschedule: false),
            ),
          ]),
          const SupportCard(),
          SectionHeader(l.about, icon: Icons.info_outline),
          group([
            const AdChoicesTile(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l.about),
              subtitle: Text(l.version('1.0.0')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Palette.rose),
              title: Text(l.resetData, style: const TextStyle(color: Palette.rose)),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l.resetData),
                    content: Text(l.resetConfirm),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
                    ],
                  ),
                );
                if (ok != true || !context.mounted) return;
                final progress = context.read<ProgressController>();
                final wird = context.read<WirdController>();
                await progress.clear();
                await wird.reset();
                await s.store.clearAll();
                await s.update((_) => AppSettings(localeCode: st.localeCode));
                if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ]),
          const SizedBox(height: Space.md),
          Text('${AppConstants.nameAr} · ${AppConstants.nameEn}', textAlign: TextAlign.center, style: t.bodySmall),
          const Center(child: AdBanner()),
          // TEMPORARY sound lab — hidden in release (REAL_ADS) builds.
          if (!AdConfig.useRealAds) SectionHeader(l.soundLab, icon: Icons.graphic_eq_rounded),
          if (!AdConfig.useRealAds) group([
            for (final snd in AlarmSound.all)
              _SoundRow(label: l.soundName(snd.id), asset: snd.asset),
            for (var i = 0; i < AyahVoice.all.length; i++)
              _SoundRow(label: l.ayahVoice('${i + 1}'), asset: AyahVoice.all[i].asset),
          ]),
        ],
      ),
    );
  }
}


class _SoundRow extends StatelessWidget {
  const _SoundRow({required this.label, required this.asset});
  final String label;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListTile(
      leading: const Icon(Icons.music_note_rounded),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(tooltip: l.play, icon: const Icon(Icons.play_circle_fill_rounded), onPressed: () => SystemChannel.playAsset(asset)),
          IconButton(tooltip: l.stop, icon: const Icon(Icons.stop_circle_outlined), onPressed: SystemChannel.stopAsset),
        ],
      ),
    );
  }
}
