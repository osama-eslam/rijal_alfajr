import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/ranks_achievements.dart';
import '../../state/app_state.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final stats = context.watch<ProgressController>().stats;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.achievements)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          SectionHeader(l.rankLabel, icon: Icons.shield_moon_outlined),
          for (final r in ranks)
            _Row(
              icon: Icons.shield_moon_rounded,
              title: l.rank(r),
              subtitle: l.streakDays(r.minStreak),
              unlocked: stats.longest >= r.minStreak,
            ),
          SectionHeader(l.achievements, icon: Icons.emoji_events_outlined),
          for (final a in achievements)
            Builder(builder: (context) {
              final (title, desc) = l.achievement(a.id);
              return _Row(icon: a.icon, title: title, subtitle: desc, unlocked: a.unlocked(stats));
            }),
          const SizedBox(height: Space.md),
          Text('${l.currentStreak}: ${stats.current} · ${l.longestStreak}: ${stats.longest}',
              textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.subtitle, required this.unlocked});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    return GlassCard(
      margin: const EdgeInsets.only(bottom: Space.xs),
      child: Opacity(
        opacity: unlocked ? 1 : 0.5,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: unlocked ? const LinearGradient(colors: [Palette.goldSoft, Palette.gold, Palette.sunrise]) : null,
                color: unlocked ? null : c.cardBorder,
              ),
              child: Icon(unlocked ? icon : Icons.lock_outline, color: unlocked ? Palette.navy : c.muted),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text(unlocked ? l.achUnlocked : l.achLocked, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
