import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum NavGlyph { home, quran, adhkar, alarms, stats }

/// Consistent custom line icons for the bottom navigation (24x24 grid, 1.8 stroke).
class NavIcon extends StatelessWidget {
  const NavIcon(this.glyph, {super.key, required this.color, this.size = 26, this.active = false});
  final NavGlyph glyph;
  final Color color;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _NavPainter(glyph, color, active)),
      );
}

class _NavPainter extends CustomPainter {
  _NavPainter(this.g, this.color, this.active);
  final NavGlyph g;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 2.1 : 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color.withValues(alpha: active ? 0.22 : 0);
    switch (g) {
      case NavGlyph.home:
        // house with a small dome on top
        final body = Path()
          ..moveTo(4, 11)
          ..lineTo(4, 20)
          ..lineTo(20, 20)
          ..lineTo(20, 11);
        final dome = Path()
          ..moveTo(4, 11)
          ..quadraticBezierTo(12, 1.5, 20, 11)
          ..close();
        canvas.drawPath(dome, fill);
        canvas.drawPath(body, p);
        canvas.drawPath(dome, p);
        canvas.drawLine(const Offset(12, 4.2), const Offset(12, 2.2), p);
        final door = Path()
          ..moveTo(10, 20)
          ..lineTo(10, 16)
          ..quadraticBezierTo(12, 13.5, 14, 16)
          ..lineTo(14, 20);
        canvas.drawPath(door, p);
      case NavGlyph.quran:
        // open book
        final left = Path()
          ..moveTo(12, 6.5)
          ..quadraticBezierTo(8, 4.2, 3, 5)
          ..lineTo(3, 18.5)
          ..quadraticBezierTo(8, 17.8, 12, 20)
          ..close();
        final right = Path()
          ..moveTo(12, 6.5)
          ..quadraticBezierTo(16, 4.2, 21, 5)
          ..lineTo(21, 18.5)
          ..quadraticBezierTo(16, 17.8, 12, 20)
          ..close();
        canvas.drawPath(left, fill);
        canvas.drawPath(right, fill);
        canvas.drawPath(left, p);
        canvas.drawPath(right, p);
      case NavGlyph.adhkar:
        // tasbih beads on a loop with a tassel
        const c = Offset(12, 10);
        for (var i = 0; i < 9; i++) {
          final a = -math.pi / 2 + i * (math.pi * 2 / 10) + math.pi / 10;
          final o = Offset(c.dx + 6.5 * math.cos(a), c.dy + 6.5 * math.sin(a));
          canvas.drawCircle(o, 1.35, active ? (Paint()..color = color) : p);
        }
        canvas.drawLine(const Offset(12, 16.5), const Offset(12, 21), p);
        canvas.drawLine(const Offset(12, 21), const Offset(10.5, 22.5), p);
        canvas.drawLine(const Offset(12, 21), const Offset(13.5, 22.5), p);
      case NavGlyph.alarms:
        // alarm clock
        const c = Offset(12, 13);
        canvas.drawCircle(c, 7.5, fill);
        canvas.drawCircle(c, 7.5, p);
        canvas.drawLine(c, const Offset(12, 9), p);
        canvas.drawLine(c, const Offset(14.8, 14.6), p);
        canvas.drawArc(Rect.fromCircle(center: const Offset(5, 5.5), radius: 2.6), math.pi, math.pi / 2, false, p);
        canvas.drawArc(Rect.fromCircle(center: const Offset(19, 5.5), radius: 2.6), -math.pi / 2, math.pi / 2, false, p);
        canvas.drawLine(const Offset(7, 20), const Offset(5.5, 21.8), p);
        canvas.drawLine(const Offset(17, 20), const Offset(18.5, 21.8), p);
      case NavGlyph.stats:
        // bars with crescent dot
        final bars = [(5.0, 14.0), (10.0, 10.0), (15.0, 6.5)];
        for (final (x, top) in bars) {
          final r = RRect.fromRectAndRadius(Rect.fromLTRB(x - 1.6, top, x + 1.6, 20), const Radius.circular(1.6));
          canvas.drawRRect(r, fill);
          canvas.drawRRect(r, p);
        }
        canvas.drawCircle(const Offset(19.5, 5), 1.6, p);
        canvas.drawLine(const Offset(3, 20.5), const Offset(21, 20.5), p);
    }
  }

  @override
  bool shouldRepaint(_NavPainter o) => o.color != color || o.active != active || o.g != g;
}
