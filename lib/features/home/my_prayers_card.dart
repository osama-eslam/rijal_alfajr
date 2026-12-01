import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models/prayer.dart';
import '../../core/design_system/celebration.dart';
import '../../services/ads_service.dart';
import '../../services/system_channel.dart';
import '../../state/app_state.dart';
import '../checkin/checkin_flow.dart';

/// "My prayers today": the five obligatory prayers, each with a clear ✓ / ✗.
/// Long-press a row for details (late / in congregation).
class MyPrayersCard extends StatelessWidget {
  const MyPrayersCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final s = context.watch<SettingsController>();
    final progress = context.watch<ProgressController>();
    final now = DateTime.now();
    final times = s.today;
    final entries = {for (final p in PrayerX.obligatory) p: progress.entry(now, p)};
    final done = entries.values.where((e) => e.prayed).length;
    final anyMissed = entries.values.any((e) => e.missed);

    final message = done == 5
        ? l.myPrayersAll
        : anyMissed
            ? l.missedComfort
            : done == 0
                ? l.myPrayersNone
                : l.myPrayersSome(done);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l.myPrayersTitle,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 3),
            decoration: BoxDecoration(
              gradient: done == 5 ? Palette.goldGradient : null,
              color: done == 5 ? null : c.accent.withValues(alpha: 0.14),
              borderRadius: Radii.pill,
            ),
            child: Text('$done / 5',
                textDirection: TextDirection.ltr,
                style: t.labelMedium?.copyWith(color: done == 5 ? Palette.navy : c.accent, fontWeight: FontWeight.w800)),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.sm),
          child: Column(
            children: [
              // The ayah, with a child's recitation.
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '﴿${PrayerAyah.text}﴾',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(fontFamily: TypeScale.quran, fontSize: 20, height: 1.9, color: c.quranInk),
                        ),
                        Text(PrayerAyah.source.of(context.lang), style: t.labelSmall?.copyWith(color: c.accent)),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Material(
                    color: c.accent.withValues(alpha: 0.16),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: l.listenAyah,
                      icon: Icon(Icons.play_arrow_rounded, color: c.accent),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        SystemChannel.playAsset(AyahVoice.random().asset);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Divider(color: c.cardBorder, height: 1),
              for (final p in PrayerX.obligatory)
                _PrayerCheckRow(prayer: p, time: times.of(p), entry: entries[p]!, arrived: !times.of(p).isAfter(now)),
              const SizedBox(height: Space.xs),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Text(
                  message,
                  key: ValueKey(message),
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(
                    color: done == 5 ? c.accent : (anyMissed ? Palette.rose.withValues(alpha: 0.95) : c.muted),
                    fontWeight: done == 5 ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: Space.xs),
            ],
          ),
        ),
      ],
    );
  }
}

class _PrayerCheckRow extends StatelessWidget {
  const _PrayerCheckRow({required this.prayer, required this.time, required this.entry, required this.arrived});
  final Prayer prayer;
  final DateTime time;
  final PrayerEntry entry;
  final bool arrived;

  Future<void> _mark(BuildContext context, PrayerStatus status) async {
    final progress = context.read<ProgressController>();
    final now = DateTime.now();
    if (status == PrayerStatus.onTime) {
      if (prayer == Prayer.fajr && !entry.prayed) {
        await startFajrCheckin(context);
        return;
      }
      if (entry.prayed) {
        await progress.setPrayer(now, prayer, const PrayerEntry()); // toggle off
        return;
      }
      HapticFeedback.mediumImpact();
      await progress.setPrayer(now, prayer, PrayerEntry(status: PrayerStatus.onTime, at: now));
      final all = PrayerX.obligatory.every((p) => progress.entry(now, p).prayed);
      if (all && context.mounted) {
        // Completing the day: a child recites {إن الصلاة كانت على المؤمنين كتابا موقوتا}.
        SystemChannel.playAsset(AyahVoice.random().asset);
        AdsService.instance.lastCelebration = DateTime.now();
        await showCelebration(context, title: context.l.myPrayersAll, body: '﴿${PrayerAyah.text}﴾');
      }
    } else {
      HapticFeedback.lightImpact();
      await progress.setPrayer(now, prayer, entry.missed ? const PrayerEntry() : PrayerEntry(status: PrayerStatus.missed, at: now));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: Radii.chip,
      onLongPress: arrived ? () => showPrayerStatusSheet(context, day: DateTime.now(), prayer: prayer) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: Palette.prayerGradient(prayer.index)),
              child: Icon(prayerIcon(prayer.index), color: Colors.white, size: 21),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.prayer(prayer), style: t.titleMedium),
                  Text(
                    arrived
                        ? (entry.mosqueOnTime
                            ? '${Fmt.time(time, context.lang)} · ${l.checkinAtMosque}'
                            : entry.congregation
                                ? '${Fmt.time(time, context.lang)} · ${l.inCongregation}'
                                : Fmt.time(time, context.lang))
                        : '${Fmt.time(time, context.lang)} · ${l.notYetTime}',
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
            _MarkButton(
              icon: Icons.check_rounded,
              label: l.markDone,
              selected: entry.prayed,
              color: c.success,
              enabled: arrived,
              onTap: () => _mark(context, PrayerStatus.onTime),
            ),
            const SizedBox(width: Space.xs),
            _MarkButton(
              icon: Icons.close_rounded,
              label: l.markMissed,
              selected: entry.missed,
              color: Palette.rose,
              enabled: arrived,
              onTap: () => _mark(context, PrayerStatus.missed),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarkButton extends StatelessWidget {
  const _MarkButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            width: selected ? 46 : 40,
            height: selected ? 46 : 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? color : Colors.transparent,
              border: Border.all(color: selected ? color : c.cardBorder, width: 1.6),
              boxShadow: selected ? Elev.glow(color, 0.45) : null,
            ),
            child: Icon(icon, size: selected ? 26 : 22, color: selected ? Colors.white : c.muted),
          ),
        ),
      ),
    );
  }
}
