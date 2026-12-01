import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/living_sky.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../state/app_state.dart';

/// Animated intro shown right after the native splash: the emblem breathes in a
/// golden glow while an orbiting ring loader preloads the Quran in the background.
class IntroSplash extends StatefulWidget {
  const IntroSplash({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<IntroSplash> createState() => _IntroSplashState();
}

class _IntroSplashState extends State<IntroSplash> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..forward();

  @override
  void initState() {
    super.initState();
    final quran = context.read<QuranController>();
    Future.wait([
      quran.ensureLoaded(),
      Future<void>.delayed(const Duration(milliseconds: 2600)),
    ]).then((_) {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.read<SettingsController>();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          LivingSky(times: s.today, height: double.infinity, fixed: SkyKey.predawn),
          AnimatedBuilder(
            animation: Listenable.merge([_spin, _enter]),
            builder: (context, _) {
              final e = Curves.easeOutCubic.transform(_enter.value);
              final logoIn = Curves.easeOutBack.transform((_enter.value / 0.55).clamp(0, 1));
              final textIn = ((_enter.value - 0.35) / 0.4).clamp(0.0, 1.0);
              final breathe = 1 + math.sin(_spin.value * math.pi * 2) * 0.02;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // soft golden halo
                        Container(
                          width: 230 * e,
                          height: 230 * e,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [
                              Palette.gold.withValues(alpha: 0.42 * e),
                              Palette.gold.withValues(alpha: 0),
                            ]),
                          ),
                        ),
                        // orbiting loader + filling progress ring
                        CustomPaint(
                          size: const Size.square(218),
                          painter: _OrbitPainter(spin: _spin.value, progress: e),
                        ),
                        Transform.scale(
                          scale: logoIn * breathe,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(38),
                              boxShadow: Elev.glow(Palette.gold, 0.55),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(38),
                              child: Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  Opacity(
                    opacity: textIn,
                    child: Transform.translate(
                      offset: Offset(0, (1 - textIn) * 16),
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (r) => Palette.goldGradient.createShader(r),
                            child: Text(
                              l.appName,
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: Colors.white,
                                shadows: const [Shadow(color: Color(0x66000000), blurRadius: 18)],
                              ),
                            ),
                          ),
                          const SizedBox(height: Space.xs),
                          Text(
                            l.splashTagline,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Three gold comets orbiting the emblem, over a progress ring that fills as the app loads.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.spin, required this.progress});
  final double spin;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.12));
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Palette.gold.withValues(alpha: 0.55),
    );
    for (var k = 0; k < 3; k++) {
      final start = spin * math.pi * 2 + k * math.pi * 2 / 3;
      canvas.drawArc(
        rect,
        start,
        0.9,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            startAngle: start,
            endAngle: start + 0.9,
            colors: [Palette.gold.withValues(alpha: 0), Palette.goldSoft],
            tileMode: TileMode.clamp,
          ).createShader(rect),
      );
      final head = c + Offset(math.cos(start + 0.9) * r, math.sin(start + 0.9) * r);
      canvas.drawCircle(head, 7, Paint()..color = Palette.gold.withValues(alpha: 0.35));
      canvas.drawCircle(head, 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter o) => o.spin != spin || o.progress != progress;
}
