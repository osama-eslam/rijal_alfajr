import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';

/// Free digital tasbih with haptics.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int _count = 0;
  int _target = 33;

  void _tap() {
    setState(() => _count++);
    if (_count % _target == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.freeTasbih),
        actions: [IconButton(tooltip: l.reset, onPressed: () => setState(() => _count = 0), icon: const Icon(Icons.refresh))],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Column(
          children: [
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.xs,
              children: [
                for (final t in [33, 99, 100, 1000])
                  AppChip(label: '$t', selected: _target == t, onTap: () => setState(() => _target = t)),
              ],
            ),
            Expanded(
              child: Center(
                child: ProgressRing(
                  value: (_count % _target) / _target,
                  size: 240,
                  stroke: 16,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$_count', style: Theme.of(context).textTheme.displayLarge),
                      Text(l.countOf(_count % _target, _target), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Text(l.tapToCount, style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
      ),
    );
  }
}
