import 'package:flutter/material.dart';
import 'package:open_air/src/screens/now_playing_page.dart';
import 'package:open_air/src/state/player_controller.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:open_air/src/widgets/artwork.dart';
import 'package:provider/provider.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final current = player.current;
    if (current == null) return const SizedBox.shrink();
    final total = player.duration.inMilliseconds;
    final value = total == 0
        ? 0.0
        : (player.position.inMilliseconds / total).clamp(0.0, 1.0);

    return Material(
      color: AirColors.surface,
      child: InkWell(
        onTap: () => NowPlayingPage.open(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: value, minHeight: 2),
            SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Artwork(url: current.artworkUrl, size: 44, radius: 8),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: airBody(size: 14, weight: FontWeight.w600),
                          ),
                          Text(
                            current.offline ? '${current.artist} · On device' : current.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: airBody(size: 12, color: AirColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: player.isPlaying ? 'Pause' : 'Play',
                      onPressed: player.toggle,
                      icon: player.isBuffering
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
