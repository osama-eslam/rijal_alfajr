import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nav_icons.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../adhkar/adhkar_hub_screen.dart';
import '../alarms/alarms_screen.dart';
import '../quran/quran_index_screen.dart';
import '../stats/stats_screen.dart';
import '../common/support_card.dart';
import 'home_screen.dart';

/// Bottom navigation shell: shared patterned backdrop + floating glass nav bar.
/// Inactive tabs keep state but their tickers are paused (battery friendly).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static final ValueNotifier<int> tab = ValueNotifier(0);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _visited = <int>{0};
  int _prev = 0;

  @override
  void initState() {
    super.initState();
    AppShell.tab.addListener(_onTab);
  }

  @override
  void dispose() {
    AppShell.tab.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() {
    final now = AppShell.tab.value;
    if (_prev == 4 && now == 0) naturalPauseAd(context); // leaving Stats → Home
    _prev = now;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppShell.tab,
      builder: (context, index, _) {
        _visited.add(index);
        const pages = [HomeScreen(), QuranIndexScreen(), AdhkarHubScreen(), AlarmsScreen(), StatsScreen()];
        return Scaffold(
          body: AppBackground(
            child: IndexedStack(
              index: index,
              children: [
                for (var i = 0; i < pages.length; i++)
                  TickerMode(enabled: i == index, child: _visited.contains(i) ? pages[i] : const SizedBox.shrink()),
              ],
            ),
          ),
          bottomNavigationBar: _NavBar(index: index),
        );
      },
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final items = [
      (NavGlyph.home, l.navHome),
      (NavGlyph.quran, l.navQuran),
      (NavGlyph.adhkar, l.navAdhkar),
      (NavGlyph.alarms, l.navAlarms),
      (NavGlyph.stats, l.navStats),
    ];
    return ColoredBox(
      color: c.bgBottom,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.sm, Space.xxs, Space.sm, Space.sm),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.lg),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  color: c.isDarkSurface ? const Color(0xFF13234D).withValues(alpha: 0.92) : Colors.white.withValues(alpha: 0.96),
                  border: Border.all(color: c.accent.withValues(alpha: 0.25)),
                  boxShadow: Elev.soft(Colors.black),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: i == index,
                          button: true,
                          label: items[i].$2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(Radii.lg),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              AppShell.tab.value = i;
                            },
                            child: _NavItem(glyph: items[i].$1, label: items[i].$2, active: i == index),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.glyph, required this.label, required this.active});
  final NavGlyph glyph;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          width: active ? 52 : 40,
          height: 34,
          decoration: BoxDecoration(
            gradient: active ? Palette.goldGradient : null,
            borderRadius: Radii.pill,
            boxShadow: active ? Elev.glow(Palette.gold, 0.35) : null,
          ),
          alignment: Alignment.center,
          child: NavIcon(glyph, color: active ? Palette.navy : c.muted, size: 24, active: active),
        ),
        const SizedBox(height: 3),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: Theme.of(context).textTheme.labelSmall!.copyWith(
                color: active ? c.accent : c.muted,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
          child: Text(label, maxLines: 1, overflow: TextOverflow.fade),
        ),
      ],
    );
  }
}
