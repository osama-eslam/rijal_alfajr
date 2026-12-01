import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/celebration.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models/prayer.dart';
import '../../data/models/quran_models.dart';
import '../../state/app_state.dart';

/// Card flow with a digital tasbih: tap anywhere on the card to count,
/// auto-advances when the target is reached. No ads in this flow.
class AdhkarFlowScreen extends StatefulWidget {
  const AdhkarFlowScreen({super.key, required this.title, required this.items, this.prayer});

  factory AdhkarFlowScreen.afterPrayer({Key? key, required Prayer prayer}) =>
      AdhkarFlowScreen(key: key, title: '', items: AdhkarRepository.forPrayer(prayer), prayer: prayer);

  final String title;
  final List<Dhikr> items;
  final Prayer? prayer;

  @override
  State<AdhkarFlowScreen> createState() => _AdhkarFlowScreenState();
}

class _AdhkarFlowScreenState extends State<AdhkarFlowScreen> {
  final _pc = PageController();
  late final List<int> _counts = List.filled(widget.items.length, 0);
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<QuranController>().ensureLoaded();
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  Future<void> _tap(int i) async {
    final target = widget.items[i].countFor(widget.prayer);
    if (_counts[i] >= target) return;
    setState(() => _counts[i]++);
    if (_counts[i] >= target) {
      HapticFeedback.mediumImpact();
      if (i < widget.items.length - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (mounted) _pc.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
      } else if (mounted) {
        final l = context.l;
        await showCelebration(context, title: l.adhkarDone, body: l.celebrateTitle);
        if (mounted) Navigator.of(context).maybePop();
      }
    } else {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final title = widget.prayer != null ? l.afterPrayerFor(l.prayer(widget.prayer!)) : widget.title;
    final done = _counts.asMap().entries.where((e) => e.value >= widget.items[e.key].countFor(widget.prayer)).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: done / widget.items.length),
            duration: const Duration(milliseconds: 400),
            builder: (context, v, _) => LinearProgressIndicator(value: v, minHeight: 4),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _DhikrCard(
                dhikr: widget.items[i],
                count: _counts[i],
                target: widget.items[i].countFor(widget.prayer),
                onTap: () => _tap(i),
                onReset: () => setState(() => _counts[i] = 0),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Text('${_index + 1} / ${widget.items.length}',
                textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({required this.dhikr, required this.count, required this.target, required this.onTap, required this.onReset});
  final Dhikr dhikr;
  final int count;
  final int target;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = AppColors.of(context);
    final repo = context.watch<QuranController>().repo;
    final lang = context.lang;
    String text;
    if (dhikr.text != null) {
      text = dhikr.text!;
    } else if (repo == null) {
      text = '…';
    } else {
      final parts = <String>[];
      for (final r in dhikr.quran!) {
        for (var a = r.from; a <= r.to; a++) {
          parts.add(repo.displayText(AyahRef(r.surah, a)));
        }
      }
      text = parts.join(' ۝ ');
    }
    final isQuran = dhikr.quran != null;
    final doneCard = count >= target;
    return Padding(
      padding: const EdgeInsets.all(Space.md),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: GlassCard(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (isQuran && repo != null && dhikr.quran!.first.from == 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.xs),
                            child: Text(repo.bismillah,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(fontFamily: TypeScale.quran, fontSize: 20, color: c.muted)),
                          ),
                        if (text.length < 40)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.md),
                            child: Icon(Icons.auto_awesome_rounded, color: c.accent.withValues(alpha: 0.6), size: 28),
                          ),
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: TypeScale.quran,
                            // short adhkar (e.g. 33× tasbih) are shown large and clear
                            fontSize: text.length < 40 ? 40 : (text.length < 160 ? 26 : 23),
                            height: 2,
                            color: c.quranInk,
                          ),
                        ),
                        const SizedBox(height: Space.md),
                        Text(
                          dhikr.source.of(lang) + AdhkarRepository.hisnSuffix(lang),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.md),
              Semantics(
                button: true,
                label: l.tapToCount,
                child: ProgressRing(
                  value: target == 0 ? 0 : count / target,
                  size: 128,
                  stroke: 10,
                  color: doneCard ? c.success : null,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                    child: Column(
                      key: ValueKey(count),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$count', style: Theme.of(context).textTheme.headlineMedium),
                        Text(l.times(target), style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l.tapToCount, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.muted)),
                  IconButton(tooltip: l.reset, onPressed: onReset, icon: const Icon(Icons.refresh, size: 20)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
