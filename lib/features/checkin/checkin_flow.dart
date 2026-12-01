import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/celebration.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/prayer.dart';
import '../../services/ads_service.dart';
import '../../services/location_service.dart';
import '../../services/streak_service.dart';
import '../../state/app_state.dart';

void _snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));

/// Full Fajr check-in flow: window check -> place -> optional proximity -> save -> celebrate -> (maybe) interstitial.
Future<void> startFajrCheckin(BuildContext context) async {
  final l = context.l;
  final settings = context.read<SettingsController>();
  final progress = context.read<ProgressController>();
  final now = DateTime.now();
  final t = settings.today;
  final w = StreakService.window(now, t);
  if (w == CheckinWindow.notYet) {
    _snack(context, l.checkinNotYet);
    return;
  }
  final place = await showModalBottomSheet<FajrPlace>(
    context: context,
    builder: (ctx) => _PlaceSheet(late: w == CheckinWindow.late),
  );
  if (place == null || !context.mounted) return;

  final s = settings.settings;
  if (place == FajrPlace.mosque && w == CheckinWindow.onTime && s.proximityCheck && s.mosque != null) {
    final d = await LocationService.distanceTo(s.mosque!);
    if (!context.mounted) return;
    if (d == null) {
      _snack(context, l.locationUnavailable);
      return;
    }
    if (d > AppConstants.mosqueRadiusMeters) {
      _snack(context, l.tooFar(d.round().toString()));
      return;
    }
  }

  await progress.checkinFajr(t, place);
  if (!context.mounted) return;
  AdsService.instance.lastCelebration = DateTime.now(); // never an ad right after celebrating
  await showCelebration(context, title: l.celebrateTitle, body: l.celebrateBody);
}

class _PlaceSheet extends StatelessWidget {
  const _PlaceSheet({required this.late});
  final bool late;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    Widget option(FajrPlace p, IconData icon, String title, String desc) => GlassCard(
          margin: const EdgeInsets.only(bottom: Space.sm),
          onTap: () => Navigator.pop(context, p),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(Space.sm),
                decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(icon, color: c.accent),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(desc, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.checkinTitle, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Space.md),
            if (late)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: Text(l.checkinLateNote, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.muted)),
              ),
            option(FajrPlace.mosque, Icons.mosque_rounded, l.checkinAtMosque, l.checkinAtMosqueDesc),
            option(FajrPlace.home, Icons.home_rounded, l.checkinAtHome, l.checkinAtHomeDesc),
          ],
        ),
      ),
    );
  }
}

/// Today / manual edit sheet for a prayer status (on time / late / congregation).
Future<void> showPrayerStatusSheet(BuildContext context, {required DateTime day, required Prayer prayer, bool manual = false}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _StatusSheet(day: day, prayer: prayer, manual: manual),
  );
}

class _StatusSheet extends StatefulWidget {
  const _StatusSheet({required this.day, required this.prayer, required this.manual});
  final DateTime day;
  final Prayer prayer;
  final bool manual;

  @override
  State<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<_StatusSheet> {
  late PrayerEntry e = context.read<ProgressController>().entry(widget.day, widget.prayer);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final isFajr = widget.prayer == Prayer.fajr;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.markPrayer(l.prayer(widget.prayer)), style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              alignment: WrapAlignment.center,
              children: [
                for (final st in PrayerStatus.values)
                  AppChip(
                    label: switch (st) {
                      PrayerStatus.none => l.statusNone,
                      PrayerStatus.onTime => l.statusOnTime,
                      PrayerStatus.late => l.statusLate,
                      PrayerStatus.missed => l.statusMissed,
                    },
                    selected: e.status == st,
                    onTap: () => setState(() => e = PrayerEntry(
                          status: st,
                          congregation: st == PrayerStatus.none || st == PrayerStatus.missed ? false : e.congregation,
                          place: isFajr && (st == PrayerStatus.onTime || st == PrayerStatus.late) ? (e.place ?? FajrPlace.home) : null,
                          at: e.at,
                        )),
                  ),
              ],
            ),
            if (isFajr && e.prayed) ...[
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                alignment: WrapAlignment.center,
                children: [
                  AppChip(
                    icon: Icons.mosque_rounded,
                    label: l.checkinAtMosque,
                    selected: e.place == FajrPlace.mosque,
                    onTap: () => setState(() => e = e.copyWith(place: FajrPlace.mosque, congregation: true)),
                  ),
                  AppChip(
                    icon: Icons.home_rounded,
                    label: l.checkinAtHome,
                    selected: e.place == FajrPlace.home,
                    onTap: () => setState(() => e = PrayerEntry(status: e.status, place: FajrPlace.home, at: e.at)),
                  ),
                ],
              ),
            ],
            if (!isFajr && e.prayed)
              SwitchListTile(
                title: Text(l.inCongregation),
                value: e.congregation,
                onChanged: (v) => setState(() => e = e.copyWith(congregation: v)),
              ),
            const SizedBox(height: Space.md),
            GoldButton(
              label: l.save,
              onPressed: () async {
                final progress = context.read<ProgressController>();
                final nav = Navigator.of(context);
                if (widget.manual) {
                  await progress.manualEdit(widget.day, widget.prayer, e);
                } else {
                  await progress.setPrayer(widget.day, widget.prayer, e);
                }
                nav.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
