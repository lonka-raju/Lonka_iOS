import 'dart:math' as math;

import '../ui.dart';
import 'motion_scope.dart';

enum MascotMood { happy, cheer, oops }

/// Lets screens make the mascot react (wave, cheer, gentle "oops").
class MascotController extends ChangeNotifier {
  MascotMood mood = MascotMood.happy;
  int _tick = 0;
  int get tick => _tick;

  void wave() => _fire(MascotMood.happy);
  void cheer() => _fire(MascotMood.cheer);
  void oops() => _fire(MascotMood.oops);

  void _fire(MascotMood m) {
    mood = m;
    _tick++;
    notifyListeners();
  }
}

/// "Lumi", the friendly star-blob mascot, drawn entirely with CustomPainter.
class Mascot extends StatefulWidget {
  const Mascot({super.key, this.size = 140, this.controller, this.onTap});

  final double size;
  final MascotController? controller;
  final VoidCallback? onTap;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final MascotController _own = MascotController();
  MascotController get _ctrl => widget.controller ?? _own;
  MascotMood _mood = MascotMood.happy;
  bool _idleRunning = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onReact);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MotionScope.reduceOf(context)) _play(MascotMood.happy);
    });
  }

  @override
  void didUpdateWidget(Mascot old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own).removeListener(_onReact);
      _ctrl.addListener(_onReact);
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onReact);
    _own.dispose();
    _idle.dispose();
    _react.dispose();
    super.dispose();
  }

  void _onReact() => _play(_ctrl.mood);

  void _play(MascotMood mood) {
    _mood = mood;
    if (MotionScope.reduceOf(context)) {
      _react.value = 0;
      setState(() {});
      return;
    }
    _react.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    if (reduce && _idleRunning) {
      _idle.stop();
      _idleRunning = false;
    } else if (!reduce && !_idleRunning) {
      _idle.repeat();
      _idleRunning = true;
    }
    return Semantics(
      label: 'Lumi the mascot',
      button: widget.onTap != null,
      child: GestureDetector(
        onTap: () {
          _ctrl.cheer();
          widget.onTap?.call();
        },
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _MascotPainter(
              idle: _idle,
              react: _react,
              mood: () => _mood,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.idle,
    required this.react,
    required this.mood,
    required this.dark,
  }) : super(repaint: Listenable.merge([idle, react]));

  final Animation<double> idle;
  final Animation<double> react;
  final MascotMood Function() mood;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final m = mood();
    final i = idle.value;
    final r = react.isAnimating || react.value > 0 && react.value < 1
        ? react.value
        : 0.0;
    final active = r > 0;

    final bob = math.sin(i * math.pi * 2) * 3;
    final jump = (active && m == MascotMood.cheer)
        ? math.sin(r * math.pi * 3).abs() * 16 * (1 - r)
        : 0.0;
    final tilt = (active && m == MascotMood.oops)
        ? math.sin(r * math.pi * 2) * 0.12
        : math.sin(i * math.pi * 2) * 0.02;
    final blinkPhase = (i * 2) % 1.0;
    final blink = blinkPhase > 0.92
        ? (1 - (blinkPhase - 0.96).abs() / 0.04).clamp(0.0, 1.0)
        : 0.0;
    final waveAmount = active && m != MascotMood.oops ? math.sin(r * math.pi) : 0.0;

    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);

    // Ground shadow shrinks while jumping.
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(100, 186),
        width: 96 - jump * 1.5,
        height: 12,
      ),
      Paint()..color = Colors.black.withValues(alpha: dark ? 0.35 : 0.14),
    );

    canvas.translate(100, 110);
    canvas.rotate(tilt);
    canvas.translate(-100, -110 - bob - jump);

    const bodyTop = Color(0xFFFFD84D);
    const bodyBottom = Color(0xFFFF9F1C);
    final bodyRect = Rect.fromCenter(
        center: const Offset(100, 112), width: 132, height: 122);

    // Feet.
    final footPaint = Paint()..color = const Color(0xFFE5791A);
    canvas.drawOval(Rect.fromCenter(center: const Offset(76, 172), width: 34, height: 18), footPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(124, 172), width: 34, height: 18), footPaint);

    // Antenna with a little star.
    canvas.drawLine(
      const Offset(100, 52),
      Offset(100 + math.sin(i * math.pi * 2) * 3, 28),
      Paint()
        ..color = const Color(0xFFE5791A)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      _star(Offset(100 + math.sin(i * math.pi * 2) * 3, 22), 11),
      Paint()..color = const Color(0xFFFF5FA8),
    );

    // Ears.
    final earPaint = Paint()..color = bodyBottom;
    canvas.drawCircle(const Offset(48, 70), 17, earPaint);
    canvas.drawCircle(const Offset(152, 70), 17, earPaint);
    final innerEar = Paint()..color = const Color(0xFFFFC2D9);
    canvas.drawCircle(const Offset(48, 70), 9, innerEar);
    canvas.drawCircle(const Offset(152, 70), 9, innerEar);

    // Left arm (resting) and right arm (waves).
    _arm(canvas, const Offset(40, 124), 0.5 + (m == MascotMood.cheer ? -waveAmount * 1.6 : 0), bodyBottom);
    _arm(canvas, const Offset(160, 124),
        -0.5 - waveAmount * 1.2 + math.sin(r * math.pi * 8) * 0.35 * waveAmount, bodyBottom,
        mirror: true);

    // Body.
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bodyTop, bodyBottom],
        ).createShader(bodyRect),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 132), width: 76, height: 56),
      Paint()..color = const Color(0xFFFFF1B8).withValues(alpha: 0.75),
    );

    // Eyes.
    final eyeH = 17.0 * (1 - blink * 0.92);
    for (final x in [78.0, 122.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 100), width: 28, height: eyeH * 2),
        Paint()..color = Colors.white,
      );
      if (eyeH > 6) {
        canvas.drawCircle(Offset(x + math.sin(i * math.pi * 2) * 2, 102), 8.5,
            Paint()..color = const Color(0xFF2B2250));
        canvas.drawCircle(Offset(x + 2.5, 98), 3, Paint()..color = Colors.white);
      }
    }

    // Cheeks.
    final cheek = Paint()..color = const Color(0xFFFF6B8B).withValues(alpha: 0.45);
    canvas.drawCircle(const Offset(62, 124), 9, cheek);
    canvas.drawCircle(const Offset(138, 124), 9, cheek);

    // Mouth.
    final mouthPaint = Paint()
      ..color = const Color(0xFF8A2B3D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final cheering = active && m == MascotMood.cheer;
    if (cheering) {
      final mouth = Path()
        ..moveTo(82, 122)
        ..quadraticBezierTo(100, 158, 118, 122)
        ..close();
      canvas.drawPath(mouth, Paint()..color = const Color(0xFF8A2B3D));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(100, 138), width: 16, height: 9),
        Paint()..color = const Color(0xFFFF7A93),
      );
    } else if (active && m == MascotMood.oops) {
      canvas.drawPath(
        Path()
          ..moveTo(90, 130)
          ..quadraticBezierTo(100, 136, 110, 130),
        mouthPaint,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(86, 124)
          ..quadraticBezierTo(100, 142, 114, 124),
        mouthPaint,
      );
    }

    canvas.restore();
  }

  void _arm(Canvas canvas, Offset shoulder, double angle, Color color,
      {bool mirror = false}) {
    canvas.save();
    canvas.translate(shoulder.dx, shoulder.dy);
    canvas.rotate(mirror ? angle : -angle);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(mirror ? 8 : -8, 14),
        width: 20,
        height: 40,
      ),
      Paint()..color = color,
    );
    canvas.restore();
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

  @override
  bool shouldRepaint(_MascotPainter old) => old.dark != dark;
}
