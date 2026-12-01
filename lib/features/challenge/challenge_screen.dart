import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';
import '../../services/streak_service.dart';
import '../../state/app_state.dart';
import '../common/ad_banner.dart';
import '../common/support_card.dart';

/// "Rijal Al-Fajr" campaign challenge with a progress ring.
class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final progress = context.watch<ProgressController>();
    final st = s.settings;
    final now = DateTime.now();
    final done = StreakService.challengeProgress(progress.logs, st.challengeStart, st.challengeDays, now);
    final elapsed = (Dates.daysBetween(st.challengeStart, now) + 1).clamp(0, st.challengeDays);
    final left = st.challengeDays - elapsed;
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) naturalPauseAd(context);
      },
      child: Scaffold(
      appBar: AppBar(title: Text(l.challengeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          Text(l.challengeCampaign, style: t.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: Space.lg),
          Center(
            child: ProgressRing(
              value: done / st.challengeDays,
              size: 220,
              stroke: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$done', style: t.displayLarge),
                  Text(l.challengeProgress(done, st.challengeDays), style: t.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          Text(done >= st.challengeDays ? l.challengeDone : l.challengeEncourage, textAlign: TextAlign.center, style: t.titleMedium),
          if (left > 0) Text(l.challengeDaysLeft(left), textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: c.muted)),
          SectionHeader(l.challengeLength, icon: Icons.timelapse),
          Wrap(
            spacing: Space.xs,
            children: [
              for (final d in AppConstants.challengeOptions)
                AppChip(
                  label: l.wirdDays(d),
                  selected: st.challengeDays == d,
                  onTap: () => s.update((x) => x.copyWith(challengeDays: d), reschedule: false),
                ),
            ],
          ),
          SectionHeader(l.challengeStart, icon: Icons.event),
          GlassCard(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: st.challengeStart,
                firstDate: DateTime(2024),
                lastDate: DateTime(now.year + 2),
              );
              if (d != null) await s.update((x) => x.copyWith(challengeStart: d), reschedule: false);
            },
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: c.accent),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(Fmt.date(st.challengeStart, context.lang))),
                const Icon(Icons.edit_calendar_outlined),
              ],
            ),
          ),
          const Center(child: AdBanner()),
        ],
      ),
    ),
    );
  }
}
