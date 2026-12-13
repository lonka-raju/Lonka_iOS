enum SourceFilter { all, netlabels, publicDomain, openSource }

class AlbumSummary {
  const AlbumSummary({
    required this.identifier,
    required this.title,
    required this.creator,
    required this.source,
  });

  final String identifier;
  final String title;
  final String creator;
  final String source;

  String get artworkUrl =>
      'https://archive.org/services/img/${Uri.encodeComponent(identifier)}';
}

class RemoteTrack {
  const RemoteTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.source,
    required this.artworkUrl,
    required this.uri,
    required this.sizeBytes,
    required this.duration,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String source;
  final String artworkUrl;
  final Uri uri;
  final int? sizeBytes;
  final Duration? duration;

  Playable toPlayable() {
    return Playable(
      id: id,
      title: title,
      artist: artist,
      album: album,
      artworkUrl: artworkUrl,
      uri: uri,
      offline: false,
    );
  }
}

class SavedTrack {
  const SavedTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.source,
    required this.artworkUrl,
    required this.sizeBytes,
    required this.duration,
    required this.downloadedAt,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String source;
  final String artworkUrl;
  final int? sizeBytes;
  final Duration? duration;
  final DateTime downloadedAt;

  Playable toPlayable(Uri uri) {
    return Playable(
      id: id,
      title: title,
      artist: artist,
      album: album,
      artworkUrl: artworkUrl,
      uri: uri,
      offline: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'source': source,
      'artworkUrl': artworkUrl,
      'sizeBytes': sizeBytes,
      'durationMs': duration?.inMilliseconds,
      'downloadedAt': downloadedAt.millisecondsSinceEpoch,
    };
  }

  factory SavedTrack.fromJson(Map<String, dynamic> json) {
    final durationMs = json['durationMs'];
    final downloadedAt = json['downloadedAt'];
    return SavedTrack(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? 'Untitled'}',
      artist: '${json['artist'] ?? 'Unknown artist'}',
      album: '${json['album'] ?? ''}',
      source: '${json['source'] ?? 'Internet Archive'}',
      artworkUrl: '${json['artworkUrl'] ?? ''}',
      sizeBytes: json['sizeBytes'] is int ? json['sizeBytes'] as int : null,
      duration: durationMs is int ? Duration(milliseconds: durationMs) : null,
      downloadedAt: downloadedAt is int
          ? DateTime.fromMillisecondsSinceEpoch(downloadedAt)
          : DateTime.now(),
    );
  }

  factory SavedTrack.fromRemote(RemoteTrack track, DateTime downloadedAt) {
    return SavedTrack(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      source: track.source,
      artworkUrl: track.artworkUrl,
      sizeBytes: track.sizeBytes,
      duration: track.duration,
      downloadedAt: downloadedAt,
    );
  }
}

class Playable {
  const Playable({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.artworkUrl,
    required this.uri,
    required this.offline,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  final Uri uri;
  final bool offline;
}
