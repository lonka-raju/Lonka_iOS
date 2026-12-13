import '../ui.dart';

/// Readable text colour for a given tile background.
Color onColor(Color background) => background.computeLuminance() > 0.45
    ? const Color(0xFF2B2250)
    : Colors.white;

/// Rounded gradient card used by every learning tile.
class TileCard extends StatelessWidget {
  const TileCard({
    super.key,
    required this.color,
    required this.child,
    this.padding = const EdgeInsets.all(10),
  });

  final Color color;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.18)!,
            color,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.38),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
