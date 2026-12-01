import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Celebratory burst shown after a check-in / khatma completion.
Future<void> showCelebration(BuildContext context, {required String title, required String body}) {
  HapticFeedback.heavyImpact();
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, a, b) => _Celebration(title: title, body: body),
    transitionBuilder: (context, a, b, child) =>
        FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: child)),
  );
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.title, required this.body});
  final String title;
  final String body;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: SizedBox(
        width: 320,
        height: 360,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Burst(_c))),
            Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Palette.goldSoft, Palette.gold, Palette.sunrise]),
                    ),
                    child: const Icon(Icons.nightlight_round, size: 52, color: Palette.navy),
                  ),
                  const SizedBox(height: Space.md),
                  Text(widget.title, style: t.headlineSmall?.copyWith(color: Colors.white), textAlign: TextAlign.center),
                  const SizedBox(height: Space.xs),
                  Text(widget.body, style: t.bodyMedium?.copyWith(color: Colors.white70), textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Burst extends CustomPainter {
  _Burst(this.a) : super(repaint: a);
  final Animation<double> a;
  static final _parts = () {
    final r = math.Random(9);
    return List.generate(36, (i) => (r.nextDouble() * math.pi * 2, 0.6 + r.nextDouble() * 0.6, r.nextInt(3)));
  }();
  static const _colors = [Palette.gold, Palette.sunrise, Palette.goldSoft];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero).translate(0, -60);
    final v = Curves.easeOutCubic.transform(a.value);
    final fade = (1 - a.value).clamp(0.0, 1.0);
    for (final (ang, sp, ci) in _parts) {
      final d = 150 * v * sp;
      final o = c + Offset(math.cos(ang) * d, math.sin(ang) * d + 40 * a.value * a.value);
      canvas.drawCircle(o, 3.2, Paint()..color = _colors[ci].withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(_Burst o) => false;
}
