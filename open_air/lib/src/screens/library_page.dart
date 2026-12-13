import 'package:flutter/material.dart';
import 'package:open_air/src/format.dart';
import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/state/library_controller.dart';
import 'package:open_air/src/state/player_controller.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:open_air/src/widgets/artwork.dart';
import 'package:open_air/src/widgets/messages.dart';
import 'package:provider/provider.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  Future<void> _play(BuildContext context, int index) async {
    final library = context.read<LibraryController>();
    final player = context.read<PlayerController>();
    try {
      final queue = <Playable>[];
      for (final track in library.tracks) {
        final uri = await library.playbackUri(track.id);
        queue.add(track.toPlayable(uri));
      }
      if (!context.mounted) return;
      await player.playQueue(queue, index);
    } catch (error) {
      if (!context.mounted) return;
      showAirMessage(context, friendlyError(error));
    }
  }

  Future<void> _delete(BuildContext context, SavedTrack track) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove download?'),
          content: Text('“${track.title}” will be deleted from this device.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    final player = context.read<PlayerController>();
    final library = context.read<LibraryController>();
    if (player.current?.id == track.id) await player.stop();
    await library.delete(track.id);
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryController>();
    final top = MediaQuery.paddingOf(context).top;
    final tracks = library.tracks;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 18, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Library', style: airDisplay()),
                const SizedBox(height: 8),
                Text(
                  tracks.isEmpty
                      ? 'Songs you save show up here and play offline.'
                      : '${tracks.length} saved on this device',
                  style: airBody(color: AirColors.muted),
                ),
              ],
            ),
          ),
        ),
        if (tracks.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyLibrary(),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _LibraryTile(
                track: tracks[index],
                onPlay: () => _play(context, index),
                onDelete: () => _delete(context, tracks[index]),
              ),
              childCount: tracks.length,
            ),
          ),
      ],
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.track,
    required this.onPlay,
    required this.onDelete,
  });

  final SavedTrack track;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final playing = context.select<PlayerController, bool>(
      (player) => player.current?.id == track.id,
    );
    final meta = formatTrackMeta(track.duration, track.sizeBytes);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Artwork(url: track.artworkUrl, size: 52, radius: 10),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: airBody(
          weight: FontWeight.w600,
          color: playing ? AirColors.amber : AirColors.ink,
        ),
      ),
      subtitle: Text(
        meta.isEmpty ? track.artist : '${track.artist} · $meta',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: airBody(size: 12, color: AirColors.muted),
      ),
      onTap: onPlay,
      trailing: IconButton(
        tooltip: 'Remove download',
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline, color: AirColors.muted),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.download_done_rounded, color: AirColors.amber, size: 36),
          const SizedBox(height: 12),
          Text(
            'Nothing saved yet',
            style: airBody(size: 18, weight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'Search an open recording, then tap the download icon.',
            textAlign: TextAlign.center,
            style: airBody(color: AirColors.muted),
          ),
        ],
      ),
    );
  }
}
