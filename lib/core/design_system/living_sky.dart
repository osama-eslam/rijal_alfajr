import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../data/models/prayer.dart';

/// Sky palette keyframe.
class SkyKey {
  const SkyKey(this.top, this.mid, this.bottom, this.stars);
  final Color top;
  final Color mid;
  final Color bottom;
  final double stars;

  static SkyKey lerp(SkyKey a, SkyKey b, double t) => SkyKey(
        Color.lerp(a.top, b.top, t)!,
        Color.lerp(a.mid, b.mid, t)!,
        Color.lerp(a.bottom, b.bottom, t)!,
        a.stars + (b.stars - a.stars) * t,
      );

  static const night = SkyKey(Color(0xFF040A18), Color(0xFF0B1E3F), Color(0xFF1B2452), 1);
  static const predawn = SkyKey(Color(0xFF0B1E3F), Color(0xFF2B2A66), Color(0xFF8A5A86), 0.6);
  static const sunrise = SkyKey(Color(0xFF2E4A8A), Color(0xFFE9967A), Color(0xFFFFC27A), 0);
  static const day = SkyKey(Color(0xFF2F6FC4), Color(0xFF6FA8DC), Color(0xFFC6E4F7), 0);
  static const sunset = SkyKey(Color(0xFF2B2A66), Color(0xFFE0745A), Color(0xFFF2B84B), 0);
  static const dusk = SkyKey(Color(0xFF0B1E3F), Color(0xFF3B2E6E), Color(0xFF8A4E6E), 0.5);
}

/// Computes the sky for [now] from real prayer times (pure, testable).
class SkyModel {
  SkyModel(this.now, this.t, {this.fixed});
  final DateTime now;
  final DayTimes t;
  final SkyKey? fixed;

  SkyKey get key => fixed ?? _computed;

  SkyKey get _computed {
    final frames = <(DateTime, SkyKey)>[
      (t.fajr.subtract(const Duration(minutes: 45)), SkyKey.night),
      (t.fajr.add(const Duration(minutes: 15)), SkyKey.predawn),
      (t.sunrise, SkyKey.sunrise),
      (t.sunrise.add(const Duration(minutes: 60)), SkyKey.day),
      (t.maghrib.subtract(const Duration(minutes: 45)), SkyKey.day),
      (t.maghrib, SkyKey.sunset),
      (t.maghrib.add(const Duration(minutes: 30)), SkyKey.dusk),
      (t.isha.add(const Duration(minutes: 20)), SkyKey.night),
    ];
    if (now.isBefore(frames.first.$1) || !now.isBefore(frames.last.$1)) return SkyKey.night;
    for (var i = 0; i < frames.length - 1; i++) {
      final a = frames[i], b = frames[i + 1];
      if (!now.isBefore(a.$1) && now.isBefore(b.$1)) {
        final span = b.$1.difference(a.$1).inSeconds;
        final r = span <= 0 ? 1.0 : now.difference(a.$1).inSeconds / span;
        return SkyKey.lerp(a.$2, b.$2, r.clamp(0, 1));
      }
    }
    return SkyKey.night;
  }

  /// Sun progress 0..1 across the sky, or null when below the horizon.
  double? get sun {
    if (fixed != null) return null;
    if (now.isBefore(t.sunrise) || now.isAfter(t.maghrib)) return null;
    return now.difference(t.sunrise).inSeconds / t.maghrib.difference(t.sunrise).inSeconds;
  }
}

/// Hero background: animated sky driven by real prayer times.
class LivingSky extends StatefulWidget {
  const LivingSky({super.key, required this.times, this.scroll, this.height = 360, this.child, this.fixed, this.scrim = false});
  final DayTimes times;
  final SkyKey? fixed;
  final bool scrim;
  final ValueListenable<double>? scroll;
  final double height;
  final Widget? child;

  @override
  State<LivingSky> createState() => _LivingSkyState();
}

class _LivingSkyState extends State<LivingSky> with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle =
      AnimationController(vsync: this, duration: const Duration(seconds: 8));
  Timer? _minute;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _syncAnim();
  }

  void _syncAnim() {
    final stars = SkyModel(_now, widget.times, fixed: widget.fixed).key.stars;
    if (stars > 0.05) {
      if (!_twinkle.isAnimating) _twinkle.repeat();
    } else {
      _twinkle.stop();
    }
  }

  @override
  void didUpdateWidget(LivingSky old) {
    super.didUpdateWidget(old);
    _syncAnim();
  }

  @override
  void dispose() {
    _minute?.cancel();
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncAnim();
    final model = SkyModel(_now, widget.times, fixed: widget.fixed);
    return SizedBox(
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: SkyPainter(
                model: model,
                twinkle: _twinkle,
                scroll: widget.scroll ?? const AlwaysStoppedAnimation(0.0),
              ),
            ),
          ),
          if (widget.scrim)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99040A18), Color(0x00040A18), Color(0x00040A18), Color(0xCC060E22)],
                  stops: [0, 0.35, 0.6, 1],
                ),
              ),
            ),
          ?widget.child,
        ],
      ),
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.r, this.phase);
  final double x, y, r, phase;
}

class SkyPainter extends CustomPainter {
  SkyPainter({required this.model, required this.twinkle, required this.scroll})
      : super(repaint: Listenable.merge([twinkle, scroll]));

  final SkyModel model;
  final Animation<double> twinkle;
  final ValueListenable<double> scroll;

  static final List<_Star> _stars = () {
    final r = math.Random(42);
    return List.generate(90, (_) => _Star(r.nextDouble(), r.nextDouble() * 0.7, 0.5 + r.nextDouble() * 1.3, r.nextDouble() * math.pi * 2));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final k = model.key;
    final rect = Offset.zero & size;
    final off = scroll.value;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [k.top, k.mid, k.bottom],
          stops: const [0, 0.6, 1],
        ).createShader(rect),
    );

    // stars with twinkle + subtle parallax
    if (k.stars > 0.02) {
      final paint = Paint();
      final tv = twinkle.value * math.pi * 2;
      for (final s in _stars) {
        final a = k.stars * (0.55 + 0.45 * math.sin(tv + s.phase));
        paint.color = Colors.white.withValues(alpha: a.clamp(0, 1));
        canvas.drawCircle(Offset(s.x * size.width, s.y * size.height - off * 0.15), s.r, paint);
      }
    }

    // sun or moon
    final sun = model.sun;
    if (sun != null) {
      final x = size.width * (0.08 + 0.84 * sun);
      final y = size.height * (0.62 - math.sin(sun * math.pi) * 0.5) - off * 0.25;
      final c = Offset(x, y);
      canvas.drawCircle(c, 30, Paint()..color = const Color(0xFFFFE2A0).withValues(alpha: 0.14));
      canvas.drawCircle(c, 19, Paint()..color = const Color(0xFFFFE9B5).withValues(alpha: 0.3));
      canvas.drawCircle(c, 12, Paint()..color = const Color(0xFFFFF1C9));
    } else {
      // Full-screen fixed skies (splash/onboarding/alarm): moon tucked in the top corner.
      final c = model.fixed != null
          ? Offset(size.width * 0.86, size.height * 0.075)
          : Offset(size.width * 0.88, size.height * 0.42 - off * 0.2);
      final moon = Path()..addOval(Rect.fromCircle(center: c, radius: 18));
      final cut = Path()..addOval(Rect.fromCircle(center: c.translate(8, -5), radius: 16));
      canvas.drawCircle(c, 34, Paint()..color = const Color(0xFFF2B84B).withValues(alpha: 0.08));
      canvas.drawPath(Path.combine(PathOperation.difference, moon, cut), Paint()..color = const Color(0xFFF7D48D));
    }

    // mosque skyline silhouette with parallax
    final base = size.height + off * 0.1;
    final sil = Paint()..color = Color.lerp(k.top, Colors.black, 0.55)!.withValues(alpha: 0.9);
    canvas.drawPath(_skyline(size.width, base), sil);
  }

  Path _skyline(double w, double base) {
    final p = Path()..moveTo(0, base);
    p.lineTo(0, base - 22);
    p.lineTo(w * 0.18, base - 22);
    // minaret 1
    p.lineTo(w * 0.18, base - 70);
    p.lineTo(w * 0.195, base - 84);
    p.lineTo(w * 0.21, base - 70);
    p.lineTo(w * 0.21, base - 34);
    // main dome
    p.lineTo(w * 0.3, base - 34);
    p.cubicTo(w * 0.3, base - 78, w * 0.46, base - 78, w * 0.46, base - 34);
    p.lineTo(w * 0.52, base - 34);
    // small dome
    p.cubicTo(w * 0.52, base - 56, w * 0.6, base - 56, w * 0.6, base - 30);
    p.lineTo(w * 0.72, base - 30);
    // minaret 2
    p.lineTo(w * 0.72, base - 60);
    p.lineTo(w * 0.733, base - 72);
    p.lineTo(w * 0.746, base - 60);
    p.lineTo(w * 0.746, base - 26);
    p.lineTo(w, base - 18);
    p.lineTo(w, base);
    p.close();
    return p;
  }

  @override
  bool shouldRepaint(SkyPainter o) => o.model.now != model.now || o.model.t != model.t || o.model.fixed != model.fixed;
}
