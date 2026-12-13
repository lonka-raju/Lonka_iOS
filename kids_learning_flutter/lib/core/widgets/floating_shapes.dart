import 'dart:math' as math;

import '../theme/app_theme.dart';
import '../ui.dart';
import 'motion_scope.dart';

/// Soft shapes drifting up the screen behind the content.
class FloatingShapes extends StatefulWidget {
  const FloatingShapes({super.key});

  @override
  State<FloatingShapes> createState() => _FloatingShapesState();
}

class _FloatingShapesState extends State<FloatingShapes>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );
  bool _running = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    if (reduce && _running) {
      _c.stop();
      _running = false;
    } else if (!reduce && !_running) {
      _c.repeat();
      _running = true;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ShapesPainter(_c, dark),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Shape {
  const _Shape(this.fx, this.fy, this.size, this.lift, this.sway, this.phase,
      this.kind, this.color);
  final double fx, fy, size, phase;
  final int lift, sway, kind, color;
}

final List<_Shape> _shapes = () {
  final r = math.Random(7);
  return List.generate(
    16,
    (i) => _Shape(
      r.nextDouble(),
      r.nextDouble(),
      18 + r.nextDouble() * 34,
      1 + r.nextInt(2),
      2 + r.nextInt(3),
      r.nextDouble() * math.pi * 2,
      i % 4,
      i % Palette.tileColors.length,
    ),
  );
}();

class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.t, this.dark) : super(repaint: t);

  final Animation<double> t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final s in _shapes) {
      final y = ((s.fy - t.value * s.lift) % 1.0) * (size.height + 80) - 40;
      final x = s.fx * size.width +
          math.sin(t.value * math.pi * 2 * s.sway + s.phase) * 18;
      paint.color = Palette.tileColors[s.color].withValues(alpha: dark ? 0.16 : 0.2);
      final c = Offset(x, y);
      final r = s.size / 2;
      switch (s.kind) {
        case 0:
          canvas.drawCircle(c, r, paint);
        case 1:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: c, width: s.size, height: s.size),
                Radius.circular(r * 0.4)),
            paint,
          );
        case 2:
          canvas.drawPath(_star(c, r * 1.15), paint);
        default:
          canvas.drawPath(_triangle(c, r * 1.1), paint);
      }
    }
  }

  Path _star(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  Path _triangle(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..lineTo(c.dx + r, c.dy + r * 0.8)
    ..lineTo(c.dx - r, c.dy + r * 0.8)
    ..close();

  @override
  bool shouldRepaint(_ShapesPainter old) => old.dark != dark;
}
