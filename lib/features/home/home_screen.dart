import 'dart:async';
import 'dart:math' as math;

import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/living_sky.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models/prayer.dart';
import '../../data/ranks_achievements.dart';
import '../../services/streak_service.dart';
import '../../state/app_state.dart';
import '../achievements/achievements_screen.dart';
import '../challenge/challenge_screen.dart';
import '../checkin/checkin_flow.dart';
import '../common/ad_banner.dart';
import '../common/support_card.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_reader_screen.dart';
import '../quran/wird_screen.dart';
import '../settings/city_picker.dart';
import '../settings/settings_screen.dart';
import '../share_card/share_card_screen.dart';
import 'app_shell.dart';
import 'my_prayers_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<double> _scroll = ValueNotifier(0);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final top = MediaQuery.paddingOf(context).top;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) _scroll.value = n.metrics.pixels.clamp(0, 400);
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: LivingSky(
              times: s.today,
              scroll: _scroll,
              scrim: true,
              height: 410 + top,
              child: Padding(
                padding: EdgeInsets.fromLTRB(Space.md, top + Space.xs, Space.md, Space.xl + Space.md),
                child: const _Hero(),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            sliver: SliverList.list(children: [
              const SizedBox(height: Space.md),
              const FadeSlideIn(child: _PrayerTimeline()),
              const SizedBox(height: Space.md),
              if (s.settings.location == null) const FadeSlideIn(child: _LocationBanner()),
              const FadeSlideIn(delay: 1, child: _FajrCard()),
              const FadeSlideIn(delay: 2, child: MyPrayersCard()),
              const FadeSlideIn(delay: 2, child: _QuickActions()),
              const FadeSlideIn(delay: 3, child: _DailyMessage()),
              const SupportCard(),
              const SizedBox(height: Space.md),
              const Center(child: AdBanner()),
              const SizedBox(height: Space.lg),
            ]),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- hero
class _GlassCircle extends StatelessWidget {
  const _GlassCircle({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: Space.xs),
        child: Material(
          color: Colors.white.withValues(alpha: 0.12),
          shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.22))),
          child: IconButton(tooltip: tooltip, icon: Icon(icon, color: Colors.white), onPressed: onTap),
        ),
      );
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final now = DateTime.now();
    final h = HijriCalendar.fromDate(now);
    final white = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    const shadow = [Shadow(color: Color(0x88000000), blurRadius: 12)];
    final greeting = now.hour < 4 || now.hour >= 20
        ? l.greetingNight
        : now.hour < 12
            ? l.greetingMorning
            : l.greetingEvening;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: white.headlineSmall?.copyWith(shadows: shadow, fontWeight: FontWeight.w800)),
                  if (s.settings.location != null)
                    Row(
                      children: [
                        const Icon(Icons.place_rounded, size: 15, color: Palette.goldSoft),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(s.settings.location!.name,
                              overflow: TextOverflow.ellipsis,
                              style: white.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85), shadows: shadow)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            _GlassCircle(
              icon: Icons.explore_outlined,
              tooltip: l.qibla,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const QiblaScreen())),
            ),
            _GlassCircle(
              icon: Icons.tune_rounded,
              tooltip: l.settingsTitle,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Space.xs),
            child: FittedBox(fit: BoxFit.scaleDown, child: _CountdownRing()),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            _Pill(icon: Icons.nightlight_round, text: '${h.hDay} ${l.hijriMonth('${h.hMonth}')} ${h.hYear} ${l.hijriSuffix}', gold: true),
            _Pill(icon: Icons.calendar_today_rounded, text: Fmt.date(now, context.lang)),
          ],
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, this.gold = false});
  final IconData icon;
  final String text;
  final bool gold;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: Radii.pill,
          border: Border.all(color: (gold ? Palette.gold : Colors.white).withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: gold ? Palette.goldSoft : Colors.white70),
            const SizedBox(width: 6),
            Text(text,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: gold ? Palette.goldSoft : Colors.white)),
          ],
        ),
      );
}

class _CountdownRing extends StatefulWidget {
  const _CountdownRing();

  @override
  State<_CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<_CountdownRing> {
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && TickerMode.valuesOf(context).enabled) setState(() {});
    });
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final now = DateTime.now();
    final (p, at) = s.calc.next(now);
    final today = s.today;
    final cur = today.currentAt(now);
    final prev = cur == null ? s.timesFor(Dates.addDays(now, -1)).isha : today.of(cur);
    final span = at.difference(prev).inSeconds;
    final progress = span <= 0 ? 0.0 : now.difference(prev).inSeconds / span;
    final white = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    const shadow = [Shadow(color: Color(0x99000000), blurRadius: 16)];
    return Semantics(
      label: '${l.nextPrayer}: ${l.prayer(p)} ${Fmt.time(at, context.lang)}',
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            Palette.navy.withValues(alpha: 0.78),
            Palette.indigo.withValues(alpha: 0.55),
          ]),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          boxShadow: Elev.glow(Palette.gold, 0.22),
        ),
        child: ProgressRing(
          value: progress,
          size: 226,
          stroke: 9,
          track: Colors.white.withValues(alpha: 0.16),
          color: Palette.gold,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(prayerIcon(p.index), color: Palette.goldSoft, size: 26),
              Text(l.nextPrayer, style: white.labelMedium?.copyWith(color: Colors.white70)),
              Text(l.prayer(p), style: white.headlineMedium?.copyWith(shadows: shadow, height: 1.1)),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  Dates.countdown(at.difference(now)),
                  style: white.displaySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: shadow,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
                decoration: BoxDecoration(gradient: Palette.goldGradient, borderRadius: Radii.pill),
                child: Text(Fmt.time(at, context.lang),
                    style: white.labelLarge?.copyWith(color: Palette.navy, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- prayer timeline
class _PrayerTimeline extends StatelessWidget {
  const _PrayerTimeline();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final progress = context.watch<ProgressController>();
    final now = DateTime.now();
    final t = s.today;
    final current = t.currentAt(now);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.md),
      child: Row(
        children: [
          for (final p in Prayer.values)
            Expanded(
              child: _TimelineItem(
                prayer: p,
                time: t.of(p),
                current: p == current,
                past: t.of(p).isBefore(now) && p != current,
                entry: progress.entry(now, p),
                onTap: p == Prayer.sunrise || t.of(p).isAfter(now)
                    ? null
                    : p == Prayer.fajr && !progress.entry(now, p).prayed
                        ? () => startFajrCheckin(context)
                        : () => showPrayerStatusSheet(context, day: now, prayer: p),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.prayer,
    required this.time,
    required this.current,
    required this.past,
    required this.entry,
    required this.onTap,
  });

  final Prayer prayer;
  final DateTime time;
  final bool current;
  final bool past;
  final PrayerEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final timeText = Fmt.time(time, context.lang).replaceAll(RegExp(r'\s?(AM|PM|ص|م)$'), '');
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.md),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.md),
          gradient: current
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.accent.withValues(alpha: 0.32), c.accent.withValues(alpha: 0.06)],
                )
              : null,
          border: current ? Border.all(color: c.accent.withValues(alpha: 0.7)) : null,
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Palette.prayerGradient(prayer.index),
                boxShadow: current ? Elev.glow(Palette.gold, 0.5) : null,
              ),
              child: Icon(prayerIcon(prayer.index), size: 19, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(l.prayer(prayer),
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: t.labelMedium?.copyWith(color: current ? c.accent : null, fontWeight: FontWeight.w800)),
            Text(timeText,
                style: t.labelSmall?.copyWith(
                  color: past ? c.muted : c.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
            const SizedBox(height: 4),
            if (prayer == Prayer.sunrise)
              const SizedBox(height: 12)
            else if (entry.prayed)
              Icon(
                entry.mosqueOnTime || entry.congregation ? Icons.mosque_rounded : Icons.check_circle_rounded,
                size: 14,
                color: entry.status == PrayerStatus.late ? c.muted : c.success,
              )
            else
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: past ? Palette.rose.withValues(alpha: 0.7) : c.cardBorder,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- location banner
class _LocationBanner extends StatelessWidget {
  const _LocationBanner();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    return GlassCard(
      margin: const EdgeInsets.only(bottom: Space.md),
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CityPickerScreen())),
      child: Row(
        children: [
          const IconBadge(Icons.location_searching_rounded, size: 40),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(l.noLocationBanner, style: Theme.of(context).textTheme.titleSmall)),
          Text(l.setLocation, style: TextStyle(color: c.accent, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- fajr card
class _FajrCard extends StatelessWidget {
  const _FajrCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final progress = context.watch<ProgressController>();
    final st = context.watch<SettingsController>().settings;
    final stats = progress.stats;
    final now = DateTime.now();
    final entry = progress.entry(now, Prayer.fajr);
    final done = StreakService.challengeProgress(progress.logs, st.challengeStart, st.challengeDays, now);
    final rank = rankFor(stats.longest);
    final t = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final String? doneText = !entry.prayed
        ? null
        : entry.mosqueOnTime
            ? l.checkedInMosque
            : entry.status == PrayerStatus.late
                ? l.checkedInLate
                : l.checkedInHome;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.xl),
      child: Container(
        decoration: BoxDecoration(
          gradient: Palette.dawnGradient,
          borderRadius: BorderRadius.circular(Radii.xl),
          border: Border.all(color: Palette.gold.withValues(alpha: 0.4)),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _DawnArtPainter())),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.challengeCampaign,
                                style: t.titleLarge?.copyWith(color: Palette.goldSoft, fontWeight: FontWeight.w800)),
                            Text(rank == null ? l.noRankYet : l.rank(rank), style: t.bodySmall?.copyWith(color: Colors.white70)),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: l.shareCard,
                          icon: const Icon(Icons.ios_share_rounded, color: Colors.white),
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ShareCardScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      _Flame(streak: stats.current),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.currentStreak, style: t.bodySmall?.copyWith(color: Colors.white70)),
                            Text(l.streakDays(stats.current), style: t.displaySmall),
                            Text('${l.longestStreak}: ${l.streakDays(stats.longest)}',
                                style: t.bodySmall?.copyWith(color: Colors.white70)),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ChallengeScreen())),
                        child: ProgressRing(
                          value: done / st.challengeDays,
                          size: 78,
                          stroke: 7,
                          track: Colors.white.withValues(alpha: 0.18),
                          color: Palette.gold,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('$done', style: t.titleLarge?.copyWith(height: 1)),
                              Text(l.streakDays(st.challengeDays), style: t.labelSmall?.copyWith(color: Colors.white70)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: doneText == null
                        ? GoldButton(
                            key: const ValueKey('btn'),
                            big: true,
                            label: l.fajrCheckin,
                            icon: Icons.mosque_rounded,
                            onPressed: () => startFajrCheckin(context),
                          )
                        : Container(
                            key: const ValueKey('done'),
                            padding: const EdgeInsets.all(Space.md),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: Radii.pill,
                              border: Border.all(color: c.success.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.verified_rounded, color: c.success),
                                const SizedBox(width: Space.sm),
                                Expanded(child: Text(doneText, style: t.titleSmall)),
                              ],
                            ),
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

/// Faint stars + mosque skyline art inside the Fajr card.
class _DawnArtPainter extends CustomPainter {
  static final _stars = () {
    final r = math.Random(5);
    return List.generate(26, (_) => (r.nextDouble(), r.nextDouble() * 0.45, 0.6 + r.nextDouble()));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), r, p);
    }
    final w = size.width, b = size.height;
    final sil = Paint()..color = const Color(0xFF0B1336).withValues(alpha: 0.35);
    final path = Path()..moveTo(0, b);
    path.lineTo(0, b - 30);
    path.lineTo(w * 0.62, b - 30);
    path.lineTo(w * 0.62, b - 92);
    path.lineTo(w * 0.635, b - 108);
    path.lineTo(w * 0.65, b - 92);
    path.lineTo(w * 0.65, b - 44);
    path.lineTo(w * 0.7, b - 44);
    path.cubicTo(w * 0.7, b - 104, w * 0.9, b - 104, w * 0.9, b - 44);
    path.lineTo(w, b - 40);
    path.lineTo(w, b);
    path.close();
    canvas.drawPath(path, sil);
  }

  @override
  bool shouldRepaint(_DawnArtPainter oldDelegate) => false;
}

class _Flame extends StatefulWidget {
  const _Flame({required this.streak});
  final int streak;

  @override
  State<_Flame> createState() => _FlameState();
}

class _FlameState extends State<_Flame> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.streak > 0;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.scale(scale: on ? 1 + _c.value * 0.06 : 1, child: child),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: on
              ? const RadialGradient(colors: [Color(0xFFFFF1C9), Palette.gold, Palette.sunrise])
              : null,
          color: on ? null : Colors.white.withValues(alpha: 0.12),
          boxShadow: on ? Elev.glow(Palette.sunrise, 0.6) : null,
        ),
        child: Icon(Icons.local_fire_department_rounded, size: 42, color: on ? const Color(0xFF7A2E12) : Colors.white54),
      ),
    );
  }
}

// ---------------------------------------------------------------- quick actions
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final wird = context.watch<WirdController>();
    void push(Widget w) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    final actions = <(IconData, String, String?, Gradient, VoidCallback)>[
      (
        Icons.mosque_rounded,
        l.nearestMosque,
        null,
        Palette.prayerGradient(0),
        () => launchUrl(Uri.parse(AppConstants.nearestMosqueUrl), mode: LaunchMode.externalApplication)
      ),
      (Icons.auto_awesome_rounded, l.navAdhkar, null, Palette.prayerGradient(3), () => AppShell.tab.value = 2),
      (
        Icons.menu_book_rounded,
        l.continueReading,
        quran.lastRead == null ? null : '${quran.lastRead!.surah}:${quran.lastRead!.ayah}',
        const LinearGradient(colors: [Color(0xFF248F6B), Color(0xFF59C3A3)]),
        () => push(QuranReaderScreen(initial: quran.lastRead))
      ),
      (
        Icons.donut_large_rounded,
        l.wirdProgress,
        wird.plan == null ? null : '${(wird.progress * 100).round()}%',
        Palette.prayerGradient(4),
        () => push(const WirdScreen())
      ),
      (Icons.explore_rounded, l.qibla, null, Palette.prayerGradient(2), () => push(const QiblaScreen())),
      (Icons.emoji_events_rounded, l.achievements, null, Palette.prayerGradient(5), () => push(const AchievementsScreen())),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.quickActions),
        GridView.count(
          crossAxisCount: 3,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Space.sm,
          crossAxisSpacing: Space.sm,
          childAspectRatio: 1.02,
          children: [
            for (final a in actions)
              GlassCard(
                onTap: a.$5,
                padding: const EdgeInsets.all(Space.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(shape: BoxShape.circle, gradient: a.$4, boxShadow: Elev.soft(Colors.black)),
                      child: Icon(a.$1, color: Colors.white, size: 26),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(a.$2,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(height: 1.25)),
                    if (a.$3 != null)
                      Text(a.$3!, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.of(context).accent)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- daily message
class _DailyMessage extends StatelessWidget {
  const _DailyMessage();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (text, source) = DailyMessages.forDate(DateTime.now());
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.dailyMessageTitle),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg),
          child: Column(
            children: [
              Icon(Icons.format_quote_rounded, color: c.accent.withValues(alpha: 0.7), size: 34),
              Text(
                text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: TypeScale.quran, fontSize: 23, height: 2, color: c.quranInk),
              ),
              const SizedBox(height: Space.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 4),
                decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.14), borderRadius: Radii.pill),
                child: Text(source.of(context.lang),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.accent)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
