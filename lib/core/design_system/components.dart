import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'tokens.dart';

/// App-wide backdrop: soft vertical gradient + a faint Islamic eight-point
/// star lattice. Painted once and cached (RepaintBoundary).
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bgTop, c.bgBottom]),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: StarLatticePainter(c.pattern)))),
          child,
        ],
      ),
    );
  }
}

class StarLatticePainter extends CustomPainter {
  StarLatticePainter(this.color, {this.cell = 72});
  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = cell * 0.34;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = 0.0; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        for (final rot in [0.0, math.pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final a = rot + i * math.pi / 2 + math.pi / 4;
            final o = c + Offset(math.cos(a) * r, math.sin(a) * r);
            i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
          }
          path.close();
          canvas.drawPath(path, p);
        }
        canvas.drawCircle(c, r * 0.42, p);
        // connector diamonds between stars
        final m = c + Offset(cell / 2, cell / 2);
        final d = Path()
          ..moveTo(m.dx, m.dy - 6)
          ..lineTo(m.dx + 6, m.dy)
          ..lineTo(m.dx, m.dy + 6)
          ..lineTo(m.dx - 6, m.dy)
          ..close();
        canvas.drawPath(d, p);
      }
    }
  }

  @override
  bool shouldRepaint(StarLatticePainter o) => o.color != color;
}

/// Wraps every page in [AppBackground] so all screens share the same
/// gradient + star-lattice identity (routes stay opaque, no ghosting).
class BackdropPageTransitionsBuilder extends PageTransitionsBuilder {
  const BackdropPageTransitionsBuilder();
  static const _inner = FadeForwardsPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _inner.buildTransitions(route, context, animation, secondaryAnimation, AppBackground(child: child));
}

/// Glass card: translucent fill, gold-tinted hairline border, large radius.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.md),
    this.onTap,
    this.gradient,
    this.color,
    this.margin,
    this.radius = Radii.lg,
    this.glow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double radius;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final br = BorderRadius.circular(radius);
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: br,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c.accent.withValues(alpha: c.isDarkSurface ? 0.38 : 0.45),
              c.cardBorder,
              c.cardBorder,
              c.accent.withValues(alpha: c.isDarkSurface ? 0.18 : 0.25),
            ],
            stops: const [0, 0.35, 0.7, 1],
          ),
          boxShadow: glow != null ? Elev.glow(glow!, 0.28) : (c.isDarkSurface ? null : Elev.soft(Palette.navy.withValues(alpha: 0.3))),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius - 1),
                color: gradient == null
                    ? (color ?? (c.isDarkSurface ? const Color(0xFF101F45).withValues(alpha: 0.92) : c.card))
                    : null,
                gradient: gradient,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(radius - 1),
                onTap: onTap == null
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        onTap!();
                      },
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Section header with a gold diamond ornament and a fading rule.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.icon});
  final String title;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xxs, Space.lg, Space.xxs, Space.sm),
      child: Row(
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(gradient: Palette.goldGradient, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(width: Space.sm),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.accent.withValues(alpha: 0.45), c.accent.withValues(alpha: 0)]),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: Space.xs), trailing!],
        ],
      ),
    );
  }
}

/// Circular icon badge with gradient fill.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 44, this.gradient, this.iconColor});
  final IconData icon;
  final double size;
  final Gradient? gradient;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient ??
            LinearGradient(colors: [c.accent.withValues(alpha: 0.28), c.accent.withValues(alpha: 0.08)]),
        border: Border.all(color: c.accent.withValues(alpha: 0.35)),
      ),
      child: Icon(icon, size: size * 0.5, color: iconColor ?? c.accent),
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.selected = false, this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final fg = selected ? (c.isDarkSurface ? Palette.navy : Colors.white) : c.ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: selected ? Palette.goldGradient : null,
        color: selected ? null : c.card,
        borderRadius: Radii.pill,
        border: Border.all(color: selected ? Colors.transparent : c.cardBorder),
        boxShadow: selected ? Elev.glow(Palette.gold, 0.25) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: Radii.pill,
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md + 2, vertical: Space.xs + 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: selected ? fg : c.accent), const SizedBox(width: 6)],
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Big gold call-to-action button with a slow shimmer.
class GoldButton extends StatefulWidget {
  const GoldButton({super.key, required this.label, required this.onPressed, this.icon, this.expanded = true, this.big = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool big;

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat();

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: widget.label,
      child: AnimatedBuilder(
        animation: _shine,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: Radii.pill,
            gradient: enabled ? Palette.goldGradient : null,
            color: enabled ? null : Colors.grey.withValues(alpha: 0.3),
            boxShadow: enabled ? Elev.glow(Palette.gold, 0.35) : null,
          ),
          child: ClipRRect(
            borderRadius: Radii.pill,
            child: Stack(
              children: [
                if (enabled)
                  Positioned.fill(
                    child: FractionallySizedBox(
                      widthFactor: 0.35,
                      alignment: Alignment(-1.6 + _shine.value * 3.2, 0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.35),
                            Colors.white.withValues(alpha: 0),
                          ]),
                        ),
                      ),
                    ),
                  ),
                child!,
              ],
            ),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: !enabled
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    widget.onPressed!();
                  },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Space.lg, vertical: widget.big ? Space.md + 4 : Space.md - 1),
              child: Row(
                mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: Palette.navy, size: widget.big ? 28 : 22),
                    const SizedBox(width: Space.xs),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: (widget.big ? t.titleLarge : t.titleMedium)?.copyWith(color: Palette.navy, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated circular progress ring.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 120, this.stroke = 10, this.child, this.color, this.track});

  final double value;
  final double size;
  final double stroke;
  final Widget? child;
  final Color? color;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(v, stroke, color ?? c.accent, track ?? c.cardBorder),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(r, 0, math.pi * 2, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track);
    if (v <= 0) return;
    final sweep = math.pi * 2 * v;
    canvas.drawArc(
      r,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [color.withValues(alpha: 0.55), color, Palette.sunrise, color.withValues(alpha: 0.55)],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
    // glowing head dot
    final a = -math.pi / 2 + sweep;
    final head = Offset(r.center.dx + math.cos(a) * r.width / 2, r.center.dy + math.sin(a) * r.height / 2);
    canvas.drawCircle(head, stroke * 0.9, Paint()..color = color.withValues(alpha: 0.35));
    canvas.drawCircle(head, stroke * 0.45, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color || o.track != track;
}

/// Friendly empty state.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(Space.lg),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c.accent.withValues(alpha: 0.25), c.accent.withValues(alpha: 0.02)]),
            ),
            child: Icon(icon, size: 48, color: c.accent),
          ),
          const SizedBox(height: Space.md),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.muted)),
          if (action != null) ...[const SizedBox(height: Space.md), action!],
        ],
      ),
    );
  }
}

/// Shimmering skeleton placeholder.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 64, this.count = 6});
  final double height;
  final int count;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.of(context).cardBorder;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Column(
        children: [
          for (var i = 0; i < widget.count; i++)
            Container(
              height: widget.height,
              margin: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
              decoration: BoxDecoration(
                borderRadius: Radii.card,
                gradient: LinearGradient(
                  begin: Alignment(-1 + _c.value * 3, 0),
                  end: Alignment(_c.value * 3, 0),
                  colors: [base.withValues(alpha: 0.4), base.withValues(alpha: 0.9), base.withValues(alpha: 0.4)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Stat tile used on Home / Stats.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon, this.color});
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.md),
      child: Column(
        children: [
          if (icon != null) IconBadge(icon!, size: 40),
          const SizedBox(height: Space.xs),
          Text(value, style: t.headlineMedium),
          Text(label, style: t.bodySmall, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

/// Fades/slides children in on first build.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.delay = 0});
  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + delay * 90),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 22), child: child),
      ),
      child: child,
    );
  }
}

/// Prayer-specific icon.
IconData prayerIcon(int index) => switch (index) {
      0 => Icons.nights_stay_rounded,
      1 => Icons.wb_twilight_rounded,
      2 => Icons.wb_sunny_rounded,
      3 => Icons.light_mode_outlined,
      4 => Icons.brightness_6_rounded,
      _ => Icons.bedtime_rounded,
    };
