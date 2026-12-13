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

class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key, required this.album});

  final AlbumSummary album;

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  List<RemoteTrack> _tracks = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tracks = await context.read<ArchiveCatalog>().tracksFor(widget.album);
      if (!mounted) return;
      setState(() => _tracks = tracks);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _play(int index) async {
    final player = context.read<PlayerController>();
    try {
      await player.playQueue(
        [for (final track in _tracks) track.toPlayable()],
        index,
      );
    } catch (error) {
      if (!mounted) return;
      showAirMessage(context, friendlyError(error));
    }
  }

  Future<void> _download(RemoteTrack track) async {
    final library = context.read<LibraryController>();
    final message = await library.download(track);
    if (!mounted) return;
    if (message != null) {
      showAirMessage(context, message);
    } else if (library.isSaved(track.id)) {
      showAirMessage(context, 'Saved on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.album.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_tracks.isNotEmpty)
            IconButton(
              tooltip: 'Play all',
              onPressed: () => _play(0),
              icon: const Icon(Icons.play_arrow_rounded),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _Status(text: _error!, onRetry: _load)
              : _tracks.isEmpty
                  ? const _Status(text: 'This recording has no MP3 files to save.')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        Row(
                          children: [
                            Artwork(url: widget.album.artworkUrl, size: 92, radius: 16),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.album.creator,
                                    style: airBody(size: 16, weight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    widget.album.source,
                                    style: airBody(
                                      size: 13,
                                      weight: FontWeight.w600,
                                      color: AirColors.amber,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_tracks.length} file${_tracks.length == 1 ? '' : 's'}',
                                    style: airBody(size: 13, color: AirColors.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        for (var i = 0; i < _tracks.length; i++)
                          _TrackRow(
                            track: _tracks[i],
                            saved: library.isSaved(_tracks[i].id),
                            progress: library.progressFor(_tracks[i].id),
                            onPlay: () => _play(i),
                            onDownload: () => _download(_tracks[i]),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          'Saved files stay on this device. The recording’s open license stays with its creator.',
                          style: airBody(size: 12, color: AirColors.muted),
                        ),
                      ],
                    ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.track,
    required this.saved,
    required this.progress,
    required this.onPlay,
    required this.onDownload,
  });

  final RemoteTrack track;
  final bool saved;
  final double? progress;
  final VoidCallback onPlay;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final meta = formatTrackMeta(track.duration, track.sizeBytes);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPlay,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: airBody(weight: FontWeight.w600),
                    ),
                    if (meta.isNotEmpty)
                      Text(meta, style: airBody(size: 12, color: AirColors.muted)),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Play',
            onPressed: onPlay,
            icon: const Icon(Icons.play_arrow_rounded),
          ),
          _SaveButton(saved: saved, progress: progress, onDownload: onDownload),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.saved,
    required this.progress,
    required this.onDownload,
  });

  final bool saved;
  final double? progress;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    if (progress != null) {
      return SizedBox(
        width: 48,
        height: 48,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: CircularProgressIndicator(
            value: progress == 0 ? null : progress,
            strokeWidth: 2.4,
          ),
        ),
      );
    }
    if (saved) {
      return const IconButton(
        tooltip: 'Saved',
        onPressed: null,
        icon: Icon(Icons.check_circle, color: AirColors.amber),
      );
    }
    return IconButton(
      tooltip: 'Save for offline',
      onPressed: onDownload,
      icon: const Icon(Icons.download_rounded),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center, style: airBody(color: AirColors.muted)),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
