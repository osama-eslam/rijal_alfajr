import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/geo.dart';
import '../../services/qibla_service.dart';
import '../../state/app_state.dart';

/// Animated Qibla compass with accuracy hint and calibration tip.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  bool _wasAligned = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final loc = context.watch<SettingsController>().settings.location;
    final lat = loc?.lat ?? 30.0444, lng = loc?.lng ?? 31.2357;
    final stream = QiblaService.stream(lat, lng);
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final bearing = Geo.qibla(lat, lng);
    return Scaffold(
      appBar: AppBar(title: Text(l.qibla)),
      body: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          children: [
            Text(l.qiblaBearing(bearing.toStringAsFixed(0)), style: t.titleMedium),
            if (loc != null) Text(loc.name, style: t.bodySmall),
            Expanded(
              child: stream == null
                  ? EmptyState(icon: Icons.explore_off_outlined, message: l.compassUnavailable)
                  : StreamBuilder<QiblaReading>(
                      stream: stream,
                      builder: (context, snap) {
                        final r = snap.data;
                        if (r == null) return const Center(child: CircularProgressIndicator());
                        if (r.aligned && !_wasAligned) HapticFeedback.mediumImpact();
                        _wasAligned = r.aligned;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedOpacity(
                              opacity: r.aligned ? 1 : 0,
                              duration: const Duration(milliseconds: 250),
                              child: Text(l.qiblaAligned, style: t.titleLarge?.copyWith(color: c.success)),
                            ),
                            const SizedBox(height: Space.md),
                            AspectRatio(
                              aspectRatio: 1,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(end: -r.heading),
                                duration: const Duration(milliseconds: 250),
                                builder: (context, rot, _) => CustomPaint(
                                  painter: _CompassPainter(
                                    rotation: rot * math.pi / 180,
                                    qibla: r.qibla * math.pi / 180,
                                    aligned: r.aligned,
                                    accent: c.accent,
                                    ink: Theme.of(context).colorScheme.onSurface,
                                    ring: c.cardBorder,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: Space.md),
                            if (r.lowAccuracy)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: Palette.sunrise),
                                  const SizedBox(width: 6),
                                  Text(l.compassLowAccuracy, style: t.titleSmall),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
            ),
            GlassCard(
              child: Row(
                children: [
                  Icon(Icons.all_inclusive_rounded, color: c.accent),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(l.compassCalibrate, style: t.bodySmall)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.rotation,
    required this.qibla,
    required this.aligned,
    required this.accent,
    required this.ink,
    required this.ring,
  });

  final double rotation;
  final double qibla;
  final bool aligned;
  final Color accent;
  final Color ink;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.92;
    canvas.drawCircle(c, r, Paint()..color = accent.withValues(alpha: aligned ? 0.16 : 0.06));
    canvas.drawCircle(c, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = ring);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    // ticks
    for (var i = 0; i < 72; i++) {
      final a = i * math.pi / 36;
      final len = i % 18 == 0 ? 16.0 : (i % 2 == 0 ? 9.0 : 5.0);
      final p1 = Offset(math.sin(a) * r, -math.cos(a) * r);
      final p2 = Offset(math.sin(a) * (r - len), -math.cos(a) * (r - len));
      canvas.drawLine(p1, p2, Paint()
        ..color = i == 0 ? Palette.rose : ink.withValues(alpha: 0.5)
        ..strokeWidth = i % 18 == 0 ? 3 : 1.5);
    }
    final tp = TextPainter(
      text: TextSpan(text: 'N', style: TextStyle(color: Palette.rose, fontWeight: FontWeight.w800, fontSize: r * 0.12)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -r + 20));
    // qibla needle
    canvas.rotate(qibla);
    final needle = Path()
      ..moveTo(0, -r * 0.78)
      ..lineTo(r * 0.07, 0)
      ..lineTo(0, r * 0.12)
      ..lineTo(-r * 0.07, 0)
      ..close();
    canvas.drawPath(
      needle,
      Paint()
        ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Palette.gold, Palette.sunrise])
            .createShader(Rect.fromLTWH(-r * 0.07, -r * 0.78, r * 0.14, r * 0.9)),
    );
    // kaaba glyph at the needle tip
    final k = Rect.fromCenter(center: Offset(0, -r * 0.86), width: r * 0.12, height: r * 0.12);
    canvas.drawRRect(RRect.fromRectAndRadius(k, const Radius.circular(3)), Paint()..color = Palette.navy);
    canvas.drawRect(Rect.fromLTWH(k.left, k.top + k.height * 0.25, k.width, k.height * 0.12), Paint()..color = Palette.gold);
    canvas.restore();
    canvas.drawCircle(c, 8, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_CompassPainter o) => o.rotation != rotation || o.aligned != aligned || o.accent != accent;
}
