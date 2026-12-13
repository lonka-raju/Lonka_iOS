import 'dart:math' as math;

import '../theme/app_theme.dart';
import '../ui.dart';
import 'motion_scope.dart';

/// Wraps a child with a springy squash-and-bounce when tapped, plus an
/// optional "+1 star" that floats up. Honours reduce-motion.
class BouncyTap extends StatefulWidget {
  const BouncyTap({
    super.key,
    required this.child,
    required this.onTap,
    this.starPop = false,
    this.semanticLabel,
    this.borderRadius = 28,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool starPop;
  final String? semanticLabel;
  final double borderRadius;

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> with TickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final AnimationController _star = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _down = false;

  @override
  void dispose() {
    _bounce.dispose();
    _star.dispose();
    super.dispose();
  }

  double _scaleAt(double t) {
    // Quick squash, overshoot, then settle.
    if (t < 0.15) return 1 - 0.1 * (t / 0.15);
    final k = (t - 0.15) / 0.85;
    return 1 + 0.14 * math.sin(k * math.pi * 2.2) * math.pow(1 - k, 1.5);
  }

  void _handleTap(bool reduce) {
    if (!reduce) {
      _bounce.forward(from: 0);
      if (widget.starPop) _star.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () => _handleTap(reduce),
        child: AnimatedBuilder(
          animation: Listenable.merge([_bounce, _star]),
          builder: (context, child) {
            final scale =
                (_bounce.isAnimating ? _scaleAt(_bounce.value) : 1.0) *
                    (_down && !reduce ? 0.95 : 1.0);
            return Stack(
              clipBehavior: Clip.none,
              fit: StackFit.passthrough,
              alignment: Alignment.center,
              children: [
                Transform.scale(scale: scale, child: child),
                if (_star.isAnimating)
                  Positioned(
                    top: -10 - 46 * Curves.easeOut.transform(_star.value),
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: (1 - _star.value).clamp(0.0, 1.0),
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(text: '⭐', style: emojiStyle(22)),
                            TextSpan(text: ' +1', style: _starStyle),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

final _starStyle = funStyle(size: 20, weight: 700, color: const Color(0xFFFFB300))
    .copyWith(shadows: const [Shadow(color: Colors.black38, blurRadius: 4)]);
