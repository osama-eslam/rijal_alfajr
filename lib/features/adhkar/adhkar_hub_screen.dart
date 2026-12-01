import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models/prayer.dart';
import '../../state/app_state.dart';
import 'adhkar_flow_screen.dart';
import 'tasbih_screen.dart';

class AdhkarHubScreen extends StatelessWidget {
  const AdhkarHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final now = DateTime.now();
    final current = s.today.currentAt(now);
    final suggested = (current == null || current == Prayer.sunrise) ? Prayer.fajr : current;
    final morningTime = now.hour < 12;
    void push(Widget w) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l.adhkarTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          _BigCard(
            icon: Icons.mosque_rounded,
            title: l.afterPrayerFor(l.prayer(suggested)),
            subtitle: l.adhkarSourceNote,
            onTap: () => push(AdhkarFlowScreen.afterPrayer(prayer: suggested)),
          ),
          SectionHeader(l.choosePrayer, icon: Icons.access_time),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final p in PrayerX.obligatory)
                AppChip(
                  label: l.prayer(p),
                  selected: p == suggested,
                  onTap: () => push(AdhkarFlowScreen.afterPrayer(prayer: p)),
                ),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(l.sabahMasaHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(
                child: _BigCard(
                  icon: Icons.wb_sunny_rounded,
                  title: l.morningAdhkar,
                  highlight: morningTime,
                  onTap: () => push(AdhkarFlowScreen(title: l.morningAdhkar, items: AdhkarRepository.morning)),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: _BigCard(
                  icon: Icons.nights_stay_rounded,
                  title: l.eveningAdhkar,
                  highlight: !morningTime,
                  onTap: () => push(AdhkarFlowScreen(title: l.eveningAdhkar, items: AdhkarRepository.evening)),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          _BigCard(icon: Icons.touch_app_rounded, title: l.freeTasbih, onTap: () => push(const TasbihScreen())),
        ],
      ),
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard({required this.icon, required this.title, this.subtitle, required this.onTap, this.highlight = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return GlassCard(
      margin: const EdgeInsets.only(top: Space.sm),
      onTap: onTap,
      gradient: highlight
          ? LinearGradient(colors: [c.accent.withValues(alpha: 0.22), c.accent.withValues(alpha: 0.06)])
          : null,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: c.accent),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleMedium),
                if (subtitle != null) Text(subtitle!, style: t.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
