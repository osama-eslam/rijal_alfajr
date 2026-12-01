import 'dart:async';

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
import '../../state/app_state.dart';
import '../achievements/achievements_screen.dart';
import '../challenge/challenge_screen.dart';
import '../checkin/checkin_flow.dart';
import '../common/ad_banner.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_reader_screen.dart';
import '../quran/wird_screen.dart';
import '../settings/city_picker.dart';
import '../settings/settings_screen.dart';
import '../share_card/share_card_screen.dart';
import 'app_shell.dart';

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
    final today = s.today;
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
              times: today,
              scroll: _scroll,
              height: 330 + top,
              child: Padding(
                padding: EdgeInsets.fromLTRB(Space.md, top + Space.xs, Space.md, Space.md),
                child: const _HeroContent(),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            sliver: SliverList.list(children: [
              if (s.settings.location == null) const FadeSlideIn(child: _LocationBanner()),
              const FadeSlideIn(child: _FajrCard()),
              const FadeSlideIn(delay: 1, child: _TodayPrayers()),
              const FadeSlideIn(delay: 2, child: _QuickActions()),
              const FadeSlideIn(delay: 3, child: _DailyMessage()),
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

class _HeroContent extends StatelessWidget {
  const _HeroContent();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final now = DateTime.now();
    final h = HijriCalendar.fromDate(now);
    final white = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final greeting = now.hour < 4 || now.hour >= 20
        ? l.greetingNight
        : now.hour < 12
            ? l.greetingMorning
            : l.greetingEvening;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: white.titleLarge),
                  Text('${h.hDay} ${l.hijriMonth('${h.hMonth}')} ${h.hYear} ${l.hijriSuffix}',
                      style: white.bodyMedium?.copyWith(color: Palette.goldSoft)),
                  Text(Fmt.date(now, context.lang), style: white.bodySmall?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
            IconButton(
              tooltip: l.qibla,
              icon: const Icon(Icons.explore_outlined, color: Colors.white),
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const QiblaScreen())),
            ),
            IconButton(
              tooltip: l.settingsTitle,
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
        const Spacer(),
        const _Countdown(),
        const SizedBox(height: Space.xs),
        if (s.settings.location != null)
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(s.settings.location!.name,
                    overflow: TextOverflow.ellipsis, style: white.bodySmall?.copyWith(color: Colors.white70)),
              ),
            ],
          ),
        const SizedBox(height: Space.xl),
      ],
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown();

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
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
    final white = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    return Semantics(
      liveRegion: false,
      label: '${l.nextPrayer}: ${l.prayer(p)} ${Fmt.time(at, context.lang)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.nextPrayerIn(l.prayer(p)), style: white.titleMedium?.copyWith(color: Colors.white70)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(Dates.countdown(at.difference(now)),
                style: white.displayMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ),
          Text(Fmt.time(at, context.lang), style: white.titleSmall?.copyWith(color: Palette.goldSoft)),
        ],
      ),
    );
  }
}

class _LocationBanner extends StatelessWidget {
  const _LocationBanner();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return GlassCard(
      margin: const EdgeInsets.only(top: Space.md),
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CityPickerScreen())),
      child: Row(
        children: [
          Icon(Icons.location_searching, color: AppColors.of(context).accent),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(l.noLocationBanner)),
          Text(l.setLocation, style: TextStyle(color: AppColors.of(context).accent, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _FajrCard extends StatelessWidget {
  const _FajrCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final progress = context.watch<ProgressController>();
    final stats = progress.stats;
    final entry = progress.entry(DateTime.now(), Prayer.fajr);
    final t = Theme.of(context).textTheme;
    final String? doneText = !entry.prayed
        ? null
        : entry.mosqueOnTime
            ? l.checkedInMosque
            : entry.status == PrayerStatus.late
                ? l.checkedInLate
                : l.checkedInHome;
    return GlassCard(
      margin: const EdgeInsets.only(top: Space.md),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: c.isDarkSurface
            ? [Palette.indigo.withValues(alpha: 0.65), Palette.navy.withValues(alpha: 0.85)]
            : [const Color(0xFFFFF6E3), const Color(0xFFFFFFFF)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Flame(streak: stats.current),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.currentStreak, style: t.bodySmall),
                    Text(l.streakDays(stats.current), style: t.headlineMedium),
                    Text('${l.longestStreak}: ${l.streakDays(stats.longest)}', style: t.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.shareCard,
                icon: Icon(Icons.ios_share, color: c.accent),
                onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ShareCardScreen())),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: doneText == null
                ? GoldButton(
                    key: const ValueKey('btn'),
                    label: l.fajrCheckin,
                    icon: Icons.mosque_outlined,
                    onPressed: () => startFajrCheckin(context),
                  )
                : Container(
                    key: const ValueKey('done'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(Space.md),
                    decoration: BoxDecoration(
                      color: c.success.withValues(alpha: 0.14),
                      borderRadius: Radii.chip,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: c.success),
                        const SizedBox(width: Space.sm),
                        Expanded(child: Text(doneText, style: t.titleSmall)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Flame extends StatelessWidget {
  const _Flame({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    final on = streak > 0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: on
              ? const RadialGradient(colors: [Palette.goldSoft, Palette.gold, Palette.sunrise])
              : null,
          color: on ? null : AppColors.of(context).cardBorder,
        ),
        child: Icon(Icons.local_fire_department_rounded, size: 36, color: on ? Palette.navy : AppColors.of(context).muted),
      ),
    );
  }
}

class _TodayPrayers extends StatelessWidget {
  const _TodayPrayers();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<SettingsController>();
    final progress = context.watch<ProgressController>();
    final now = DateTime.now();
    final t = s.today;
    final current = t.currentAt(now);
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.todayPrayers, icon: Icons.access_time_rounded),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          child: Column(
            children: [
              for (final p in Prayer.values)
                _PrayerRow(
                  prayer: p,
                  time: t.of(p),
                  current: p == current,
                  entry: progress.entry(now, p),
                  onTap: p == Prayer.sunrise || t.of(p).isAfter(now)
                      ? null
                      : p == Prayer.fajr && !progress.entry(now, p).prayed
                          ? () => startFajrCheckin(context)
                          : () => showPrayerStatusSheet(context, day: now, prayer: p),
                  accent: c.accent,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.current,
    required this.entry,
    required this.onTap,
    required this.accent,
  });

  final Prayer prayer;
  final DateTime time;
  final bool current;
  final PrayerEntry entry;
  final VoidCallback? onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    Widget status;
    if (prayer == Prayer.sunrise) {
      status = Icon(Icons.wb_sunny_outlined, size: 20, color: c.muted);
    } else if (entry.prayed) {
      status = Icon(
        entry.mosqueOnTime || entry.congregation ? Icons.mosque_rounded : Icons.check_circle_rounded,
        size: 22,
        color: entry.status == PrayerStatus.late ? c.muted : c.success,
      );
    } else {
      status = Icon(Icons.radio_button_unchecked, size: 20, color: c.cardBorder);
    }
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        decoration: current
            ? BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                border: BorderDirectional(start: BorderSide(color: accent, width: 3)),
              )
            : null,
        child: Row(
          children: [
            status,
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(l.prayer(prayer),
                  style: current ? t.titleMedium?.copyWith(color: accent) : t.titleSmall),
            ),
            Text(Fmt.time(time, context.lang), style: t.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final wird = context.watch<WirdController>();
    void push(Widget w) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    final actions = <(IconData, String, String?, VoidCallback)>[
      (
        Icons.mosque_outlined,
        l.nearestMosque,
        null,
        () => launchUrl(Uri.parse(AppConstants.nearestMosqueUrl), mode: LaunchMode.externalApplication)
      ),
      (Icons.auto_awesome_outlined, l.navAdhkar, null, () => AppShell.tab.value = 2),
      (
        Icons.menu_book_outlined,
        l.continueReading,
        quran.lastRead == null ? null : '${quran.lastRead!.surah}:${quran.lastRead!.ayah}',
        () => push(QuranReaderScreen(initial: quran.lastRead))
      ),
      (
        Icons.donut_large_rounded,
        l.wirdProgress,
        wird.plan == null ? null : '${(wird.progress * 100).round()}%',
        () => push(const WirdScreen())
      ),
      (Icons.flag_outlined, l.challenge, null, () => push(const ChallengeScreen())),
      (Icons.emoji_events_outlined, l.achievements, null, () => push(const AchievementsScreen())),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.quickActions, icon: Icons.bolt_rounded),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth > 520 ? 3 : 2;
          final w = (box.maxWidth - (cols - 1) * Space.sm) / cols;
          return Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final a in actions)
                SizedBox(
                  width: w,
                  child: GlassCard(
                    onTap: a.$4,
                    padding: const EdgeInsets.all(Space.sm + 2),
                    child: Row(
                      children: [
                        Icon(a.$1, color: AppColors.of(context).accent),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                              if (a.$3 != null) Text(a.$3!, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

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
        SectionHeader(l.dailyMessageTitle, icon: Icons.format_quote_rounded),
        GlassCard(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: TypeScale.quran, fontSize: 22, height: 1.9, color: c.quranInk),
              ),
              const SizedBox(height: Space.sm),
              Text(source.of(context.lang), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.accent)),
            ],
          ),
        ),
      ],
    );
  }
}
