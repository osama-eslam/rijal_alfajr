import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/celebration.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../services/wird_service.dart';
import '../../state/app_state.dart';
import 'quran_reader_screen.dart';

/// Khatma planner: 30/60/90/custom days, daily portion, reminder, celebration.
class WirdScreen extends StatelessWidget {
  const WirdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final wird = context.watch<WirdController>();
    context.read<QuranController>().ensureLoaded();
    return Scaffold(
      appBar: AppBar(title: Text(l.wirdTitle)),
      body: wird.plan == null ? const _Create() : const _Plan(),
    );
  }
}

class _Create extends StatefulWidget {
  const _Create();

  @override
  State<_Create> createState() => _CreateState();
}

class _CreateState extends State<_Create> {
  int _days = 30;
  bool _custom = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final ppd = WirdMath.pagesPerDay(_days);
    return ListView(
      padding: const EdgeInsets.all(Space.md),
      children: [
        EmptyState(icon: Icons.auto_stories_outlined, message: l.wirdNone),
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          alignment: WrapAlignment.center,
          children: [
            for (final d in WirdMath.presets)
              AppChip(
                label: l.wirdDays(d),
                selected: !_custom && _days == d,
                onTap: () => setState(() {
                  _custom = false;
                  _days = d;
                }),
              ),
            AppChip(label: l.customDays, selected: _custom, onTap: () => setState(() => _custom = true)),
          ],
        ),
        if (_custom)
          Slider(
            value: _days.toDouble(),
            min: 7,
            max: 365,
            divisions: 358,
            label: l.wirdDays(_days),
            onChanged: (v) => setState(() => _days = v.round()),
          ),
        const SizedBox(height: Space.md),
        Text(l.wirdPagesPerDay(ppd, (ppd / 20).toStringAsFixed(1)), style: t.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: Space.lg),
        GoldButton(
          label: l.wirdCreate,
          icon: Icons.play_arrow_rounded,
          onPressed: () => context.read<WirdController>().create(_days, context.lang),
        ),
      ],
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final wird = context.watch<WirdController>();
    final repo = context.watch<QuranController>().repo;
    final plan = wird.plan!;
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final portion = wird.nextPortion;
    final total = WirdMath.effectiveDays(plan.days);
    final behind = wird.behind;
    return ListView(
      padding: const EdgeInsets.all(Space.md),
      children: [
        Center(
          child: ProgressRing(
            value: wird.progress,
            size: 180,
            stroke: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${(wird.progress * 100).round()}%', style: t.displayMedium),
                Text(l.wirdDayOf((wird.todayIndex + 1).clamp(1, total), total), style: t.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        if (wird.finished)
          GlassCard(child: Text(l.wirdCompleted, style: t.titleMedium, textAlign: TextAlign.center))
        else if (portion != null)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.wirdToday, style: t.titleLarge),
                Text(l.wirdPortion(portion.$1, portion.$2), style: t.titleMedium?.copyWith(color: c.accent)),
                if (repo != null) Text(l.wirdJuzRange(repo.juzOf(repo.pageStart(portion.$1))), style: t.bodySmall),
                Text(behind > 0 ? l.wirdBehind(behind) : l.wirdCaughtUp, style: t.bodySmall?.copyWith(color: c.muted)),
                const SizedBox(height: Space.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: repo == null
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(builder: (_) => QuranReaderScreen(initial: repo.pageStart(portion.$1))),
                                ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text(l.wirdRead),
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: wird.todayDone && behind == 0
                            ? null
                            : () async {
                                final w = context.read<WirdController>();
                                await w.markDone(context.lang);
                                if (!context.mounted) return;
                                if (w.finished) {
                                  await showCelebration(context, title: l.wirdCompleted, body: l.celebrateTitle);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.wirdDoneToday)));
                                }
                              },
                        icon: const Icon(Icons.check_rounded),
                        label: Text(l.wirdMarkDone, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: Space.sm),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: Text(l.wirdReminder),
                value: plan.reminderOn,
                onChanged: (v) => context.read<WirdController>().setReminder(on: v, locale: context.lang),
              ),
              ListTile(
                enabled: plan.reminderOn,
                leading: const Icon(Icons.schedule),
                title: Text(Fmt.time(DateTime(2000, 1, 1, plan.reminderMinutes ~/ 60, plan.reminderMinutes % 60), context.lang)),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: plan.reminderMinutes ~/ 60, minute: plan.reminderMinutes % 60),
                  );
                  if (picked != null && context.mounted) {
                    await context.read<WirdController>().setReminder(minutes: picked.hour * 60 + picked.minute, locale: context.lang);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        TextButton.icon(
          onPressed: () => context.read<WirdController>().reset(),
          icon: const Icon(Icons.stop_circle_outlined),
          label: Text(l.wirdReset),
        ),
      ],
    );
  }
}
