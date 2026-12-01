import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';
import '../../data/models/prayer.dart';
import '../../data/ranks_achievements.dart';
import '../../services/streak_service.dart';
import '../../state/app_state.dart';
import '../achievements/achievements_screen.dart';
import '../checkin/checkin_flow.dart';
import '../common/ad_banner.dart';
import '../share_card/share_card_screen.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _range = 7;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final progress = context.watch<ProgressController>();
    final settings = context.watch<SettingsController>().settings;
    final stats = progress.stats;
    final now = DateTime.now();
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final allDays = math.max(1, Dates.daysBetween(settings.firstUse, now) + 1);
    final (prayed, mosque) = StreakService.adherence(progress.logs, now, _range == 0 ? allDays : _range);
    final rank = rankFor(stats.longest);
    final next = nextRank(stats.longest);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l.statsTitle),
        actions: [
          IconButton(
            tooltip: l.achievements,
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AchievementsScreen())),
          ),
          IconButton(
            tooltip: l.shareCard,
            icon: const Icon(Icons.ios_share),
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ShareCardScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.lg),
        children: [
          GlassCard(
            gradient: LinearGradient(colors: [c.accent.withValues(alpha: 0.25), c.accent.withValues(alpha: 0.05)]),
            child: Row(
              children: [
                const Icon(Icons.shield_moon_rounded, size: 44, color: Palette.gold),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.rankLabel, style: t.bodySmall),
                      Text(rank == null ? l.noRankYet : l.rank(rank), style: t.titleLarge),
                      if (next != null && rank != null)
                        Text(l.nextRankIn(next.minStreak - stats.longest, l.rank(next)), style: t.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(child: StatTile(label: l.currentStreak, value: '${stats.current}', icon: Icons.local_fire_department_rounded)),
              const SizedBox(width: Space.sm),
              Expanded(child: StatTile(label: l.longestStreak, value: '${stats.longest}', icon: Icons.military_tech_rounded)),
              const SizedBox(width: Space.sm),
              Expanded(child: StatTile(label: l.atMosque, value: '${stats.mosqueDays}', icon: Icons.mosque_rounded)),
            ],
          ),
          SectionHeader(l.adherence, icon: Icons.insights_rounded),
          Wrap(
            spacing: Space.xs,
            children: [
              AppChip(label: l.week, selected: _range == 7, onTap: () => setState(() => _range = 7)),
              AppChip(label: l.month, selected: _range == 30, onTap: () => setState(() => _range = 30)),
              AppChip(label: l.allTime, selected: _range == 0, onTap: () => setState(() => _range = 0)),
            ],
          ),
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(child: _Percent(label: l.fajrPrayed, value: prayed)),
              const SizedBox(width: Space.sm),
              Expanded(child: _Percent(label: l.atMosque, value: mosque, color: Palette.gold)),
            ],
          ),
          SectionHeader(l.calendarTitle, icon: Icons.calendar_month_rounded),
          GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        Fmt.monthYear(_month, context.lang),
                        textAlign: TextAlign.center,
                        style: t.titleSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Center(
                          child: Text(
                            Fmt.weekday(DateTime(2026, 11, 29 + i), context.lang),
                            style: t.labelSmall?.copyWith(color: c.muted),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Space.xs),
                _Heatmap(month: _month, onDay: (d) => _edit(context, d)),
                const SizedBox(height: Space.sm),
                Wrap(
                  spacing: Space.md,
                  children: [
                    _Legend(color: Palette.gold, label: l.legendMosque),
                    _Legend(color: c.success, label: l.legendHome),
                    _Legend(color: c.muted, label: l.legendLate),
                  ],
                ),
                const SizedBox(height: Space.xs),
                Text(progress.editsLeft > 0 ? l.editsLeft(progress.editsLeft) : l.noEditsLeft, style: t.bodySmall),
              ],
            ),
          ),
          SectionHeader(l.last8Weeks, icon: Icons.bar_chart_rounded),
          GlassCard(child: SizedBox(height: 170, child: _WeeklyBars(logs: progress.logs))),
          if (progress.logs.isEmpty) EmptyState(icon: Icons.nightlight_outlined, message: l.emptyStats),
          const SizedBox(height: Space.md),
          const Center(child: AdBanner()),
        ],
      ),
    );
  }

  void _edit(BuildContext context, DateTime day) {
    final l = context.l;
    final progress = context.read<ProgressController>();
    final now = DateTime.now();
    if (Dates.daysBetween(day, now) == 0) {
      startFajrCheckin(context);
      return;
    }
    if (!StreakService.isEditableDay(day, now)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.editOnlyRecent)));
      return;
    }
    if (progress.editsLeft <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.noEditsLeft)));
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.editDay(Fmt.shortDate(day, context.lang)), style: Theme.of(ctx).textTheme.titleLarge),
            Text(l.editsLeft(progress.editsLeft), style: Theme.of(ctx).textTheme.bodySmall),
            for (final p in PrayerX.obligatory)
              ListTile(
                title: Text(l.prayer(p)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () {
                  Navigator.pop(ctx);
                  showPrayerStatusSheet(context, day: day, prayer: p, manual: true);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Percent extends StatelessWidget {
  const _Percent({required this.label, required this.value, this.color});
  final String label;
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          ProgressRing(
            value: value,
            size: 58,
            stroke: 6,
            color: color,
            child: Text('${(value * 100).round()}%', style: Theme.of(context).textTheme.labelSmall),
          ),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.titleSmall)),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.month, required this.onDay});
  final DateTime month;
  final void Function(DateTime) onDay;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final c = AppColors.of(context);
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday first
    final today = Dates.dateOnly(DateTime.now());
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
      itemCount: lead + days,
      itemBuilder: (context, i) {
        if (i < lead) return const SizedBox.shrink();
        final d = DateTime(month.year, month.month, i - lead + 1);
        final log = progress.dayLog(d);
        final f = log.of(Prayer.fajr);
        final intensity = log.prayedCount / 5;
        final Color base = f.mosqueOnTime
            ? Palette.gold
            : f.status == PrayerStatus.late
                ? c.muted
                : f.prayed
                    ? c.success
                    : c.accent;
        final alpha = f.prayed ? 0.45 + 0.55 * intensity : (log.prayedCount > 0 ? 0.08 + 0.2 * intensity : 0.05);
        final isToday = d == today;
        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: d.isAfter(today) ? null : () => onDay(d),
          child: Container(
            decoration: BoxDecoration(
              color: base.withValues(alpha: alpha),
              borderRadius: BorderRadius.circular(8),
              border: isToday ? Border.all(color: c.accent, width: 2) : null,
            ),
            alignment: Alignment.center,
            child: Text('${d.day}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: f.mosqueOnTime ? Palette.navy : null, fontWeight: isToday ? FontWeight.w800 : null)),
          ),
        );
      },
    );
  }
}

/// Simple bar chart drawn with CustomPaint (no chart package).
class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({required this.logs});
  final Map<String, DayLog> logs;

  @override
  Widget build(BuildContext context) {
    final now = Dates.dateOnly(DateTime.now());
    final values = <int>[];
    for (var w = 7; w >= 0; w--) {
      var n = 0;
      for (var d = 0; d < 7; d++) {
        if (StreakService.counts(logs[Dates.key(Dates.addDays(now, -(w * 7 + d)))])) n++;
      }
      values.add(n);
    }
    final c = AppColors.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => CustomPaint(
        painter: _BarsPainter(values, v, c.accent, c.cardBorder, Theme.of(context).textTheme.labelSmall!),
        size: Size.infinite,
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.values, this.t, this.color, this.grid, this.label);
  final List<int> values;
  final double t;
  final Color color;
  final Color grid;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    const bottomPad = 18.0;
    final h = size.height - bottomPad;
    final gp = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      canvas.drawLine(Offset(0, h - h * f), Offset(size.width, h - h * f), gp);
    }
    final n = values.length;
    final slot = size.width / n;
    final bw = slot * 0.5;
    for (var i = 0; i < n; i++) {
      final x = slot * i + (slot - bw) / 2;
      final bh = h * (values[i] / 7) * t;
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, h - bh, bw, bh), const Radius.circular(6));
      canvas.drawRRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color.withValues(alpha: 0.5), color, Palette.sunrise],
          ).createShader(r.outerRect.inflate(1)),
      );
      final tp = TextPainter(text: TextSpan(text: '${values[i]}', style: label), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(x + bw / 2 - tp.width / 2, h + 2));
    }
  }

  @override
  bool shouldRepaint(_BarsPainter o) => o.t != t || o.values != values || o.color != color;
}
