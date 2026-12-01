import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nav_icons.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../adhkar/adhkar_hub_screen.dart';
import '../alarms/alarms_screen.dart';
import '../quran/quran_index_screen.dart';
import '../stats/stats_screen.dart';
import 'home_screen.dart';

/// Bottom navigation shell with custom-painted icons. Inactive tabs keep state
/// but their tickers are paused (battery friendly).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static final ValueNotifier<int> tab = ValueNotifier(0);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _visited = <int>{0};

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppShell.tab,
      builder: (context, index, _) {
        _visited.add(index);
        const pages = [HomeScreen(), QuranIndexScreen(), AdhkarHubScreen(), AlarmsScreen(), StatsScreen()];
        return Scaffold(
          extendBody: false,
          body: IndexedStack(
            index: index,
            children: [
              for (var i = 0; i < pages.length; i++)
                TickerMode(enabled: i == index, child: _visited.contains(i) ? pages[i] : const SizedBox.shrink()),
            ],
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
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: c.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].$2,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        AppShell.tab.value = i;
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: i == index ? c.accent.withValues(alpha: 0.16) : Colors.transparent,
                              borderRadius: BorderRadius.circular(Radii.md),
                            ),
                            child: NavIcon(items[i].$1, color: i == index ? c.accent : c.muted, active: i == index),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: i == index ? c.accent : c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
