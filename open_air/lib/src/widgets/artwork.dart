import 'package:flutter/material.dart';
import 'package:open_air/src/theme/air_theme.dart';

class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.url,
    required this.size,
    this.radius = 12,
  });

  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AirColors.surfaceHigh),
          child: url.isEmpty
              ? const _Fallback()
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const _Fallback(),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const _Fallback();
                  },
                ),
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AirColors.surfaceHigh,
      child: Icon(Icons.music_note, color: AirColors.amber),
    );
  }
}
