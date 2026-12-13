import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:open_air/src/models/catalog.dart';

class ArchiveException implements Exception {
  ArchiveException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SearchPageResult {
  const SearchPageResult({required this.total, required this.albums});

  final int total;
  final List<AlbumSummary> albums;
}

String? buildArchiveQuery(String raw, SourceFilter filter) {
  final cleaned = raw.replaceAll(
    RegExp(r'''[+\-&|!(){}\[\]^"~*?:\\/]'''),
    ' ',
  );
  final terms = cleaned
      .split(RegExp(r'\s+'))
      .where((term) => term.isNotEmpty)
      .take(6)
      .toList();
  if (terms.isEmpty) return null;
  final text = terms.map((term) => '(title:$term OR creator:$term)').join(' AND ');
  return '${_collectionClause(filter)} AND mediatype:audio AND format:(MP3) AND ($text)';
}

String friendlyError(Object error) {
  if (error is ArchiveException) return error.message;
  final text = error.toString();
  if (text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('XMLHttpRequest') ||
      text.contains('ClientException') ||
      text.contains('NetworkError') ||
      text.contains('Connection refused') ||
      text.contains('Connection closed')) {
    return 'You are offline. Saved songs in Library still play.';
  }
  if (text.contains('TimeoutException')) {
    return 'The archive took too long to answer. Try again.';
  }
  return 'Something went wrong. Try again.';
}

String asText(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is List) {
    final joined = value
        .map((item) => '$item'.trim())
        .where((item) => item.isNotEmpty)
        .join(', ');
    return joined.isEmpty ? fallback : joined;
  }
  final text = '$value'.trim();
  return text.isEmpty ? fallback : text;
}

String sourceLabel(dynamic collection) {
  final values = <String>[];
  if (collection is List) {
    values.addAll(collection.map((item) => '$item'));
  } else if (collection != null) {
    values.add('$collection');
  }
  if (values.contains('publicdomainaudio')) return 'Public domain';
  if (values.contains('netlabels')) return 'Netlabel';
  if (values.contains('opensource_audio')) return 'Open source';
  return 'Internet Archive';
}

SearchPageResult parseSearchResponse(Map<String, dynamic> json) {
  final response = json['response'];
  if (response is! Map) {
    throw ArchiveException('Unexpected archive response.');
  }
  final total = response['numFound'];
  final docs = response['docs'];
  final albums = <AlbumSummary>[];
  if (docs is List) {
    for (final doc in docs) {
      if (doc is! Map) continue;
      final identifier = asText(doc['identifier']);
      if (identifier.isEmpty) continue;
      albums.add(
        AlbumSummary(
          identifier: identifier,
          title: asText(doc['title'], fallback: identifier),
          creator: asText(doc['creator'], fallback: 'Unknown artist'),
          source: sourceLabel(doc['collection']),
        ),
      );
    }
  }
  return SearchPageResult(
    total: total is int ? total : albums.length,
    albums: albums,
  );
}

Uri trackUri(String identifier, String fileName) {
  return Uri.parse(
    'https://archive.org/download/${Uri.encodeComponent(identifier)}/${Uri.encodeComponent(fileName)}',
  );
}

List<RemoteTrack> parseTrackFiles({
  required AlbumSummary album,
  required Map<String, dynamic> metadata,
}) {
  final files = metadata['files'];
  if (files is! List) return const [];

  final bestByGroup = <String, _Candidate>{};
  for (final raw in files) {
    if (raw is! Map) continue;
    final file = Map<String, dynamic>.from(raw);
    final name = asText(file['name']);
    final format = asText(file['format']);
    if (name.isEmpty || !_isMp3(format, name) || _isJunk(name)) continue;
    final candidate = _Candidate(
      group: _groupKey(file, name),
      score: _formatScore(format),
      size: _asInt(file['size']) ?? 0,
      name: name,
      file: file,
    );
    final current = bestByGroup[candidate.group];
    if (current == null ||
        candidate.score > current.score ||
        (candidate.score == current.score && candidate.size > current.size)) {
      bestByGroup[candidate.group] = candidate;
    }
  }

  final tracks = bestByGroup.values.map((candidate) {
    final title = asText(candidate.file['title'], fallback: _titleFromName(candidate.name));
    final artist = asText(candidate.file['creator'], fallback: album.creator);
    return RemoteTrack(
      id: '${album.identifier}::${candidate.name}',
      title: title.isEmpty ? album.title : title,
      artist: artist,
      album: album.title,
      source: album.source,
      artworkUrl: album.artworkUrl,
      uri: trackUri(album.identifier, candidate.name),
      sizeBytes: candidate.size == 0 ? null : candidate.size,
      duration: _parseLength(candidate.file['length']),
    );
  }).toList();

  tracks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  final substantial = tracks
      .where((track) => (track.sizeBytes ?? 0) >= 30000)
      .toList();
  return substantial.isEmpty ? tracks : substantial;
}

class ArchiveCatalog {
  ArchiveCatalog({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<SearchPageResult> search({
    required String query,
    required SourceFilter filter,
    int start = 0,
  }) async {
    final archiveQuery = buildArchiveQuery(query, filter);
    if (archiveQuery == null) {
      throw ArchiveException('Type an artist, album, or title.');
    }
    final uri = Uri.parse(
      'https://archive.org/advancedsearch.php'
      '?q=${Uri.encodeQueryComponent(archiveQuery)}'
      '&fl[]=identifier&fl[]=title&fl[]=creator&fl[]=collection'
      '&output=json&rows=20&start=$start',
    );
    final json = await _getJson(uri);
    return parseSearchResponse(json);
  }

  Future<List<RemoteTrack>> tracksFor(AlbumSummary album) async {
    final uri = Uri.parse(
      'https://archive.org/metadata/${Uri.encodeComponent(album.identifier)}',
    );
    final json = await _getJson(uri);
    return parseTrackFiles(album: album, metadata: json);
  }

  void close() => _client.close();

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw ArchiveException('The archive returned ${response.statusCode}.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw ArchiveException('Unexpected archive response.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Map<String, String> _headers() {
    if (kIsWeb) return const {};
    return const {'User-Agent': 'OpenAir/1.0 (open audio player)'};
  }
}

class _Candidate {
  const _Candidate({
    required this.group,
    required this.score,
    required this.size,
    required this.name,
    required this.file,
  });

  final String group;
  final int score;
  final int size;
  final String name;
  final Map<String, dynamic> file;
}

String _collectionClause(SourceFilter filter) {
  switch (filter) {
    case SourceFilter.netlabels:
      return 'collection:netlabels';
    case SourceFilter.publicDomain:
      return 'collection:publicdomainaudio';
    case SourceFilter.openSource:
      return 'collection:opensource_audio';
    case SourceFilter.all:
      return '(collection:opensource_audio OR collection:netlabels OR collection:publicdomainaudio)';
  }
}

bool _isMp3(String format, String name) {
  return name.toLowerCase().endsWith('.mp3') || format.toLowerCase().contains('mp3');
}

bool _isJunk(String name) {
  final lower = name.toLowerCase();
  const endings = [
    '.xml',
    '.sqlite',
    '.torrent',
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.pdf',
    '.zip',
    '.json',
    '.txt',
  ];
  return endings.any(lower.endsWith) ||
      lower.contains('spectrogram') ||
      lower.endsWith('_sample.mp3');
}

String _groupKey(Map<String, dynamic> file, String name) {
  final original = asText(file['original']);
  if (original.isNotEmpty) return original;
  return name;
}

int _formatScore(String format) {
  final lower = format.toLowerCase();
  final match = RegExp(r'(\d+)\s*kbps').firstMatch(lower);
  if (match != null) return int.parse(match.group(1)!);
  if (lower.contains('vbr')) return 160;
  if (lower.contains('mp3')) return 128;
  return 0;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

Duration? _parseLength(dynamic value) {
  if (value == null) return null;
  final text = '$value'.trim();
  final seconds = double.tryParse(text);
  if (seconds != null) {
    return Duration(milliseconds: (seconds * 1000).round());
  }
  final parts = text.split(':');
  if (parts.length < 2 || parts.length > 3) return null;
  final numbers = parts.map(double.tryParse).toList();
  if (numbers.any((part) => part == null)) return null;
  final safe = numbers.cast<double>();
  if (safe.length == 2) {
    return Duration(
      minutes: safe[0].floor(),
      seconds: safe[1].floor(),
    );
  }
  return Duration(
    hours: safe[0].floor(),
    minutes: safe[1].floor(),
    seconds: safe[2].floor(),
  );
}

String _titleFromName(String name) {
  final slash = name.lastIndexOf('/');
  final base = slash == -1 ? name : name.substring(slash + 1);
  final dot = base.toLowerCase().lastIndexOf('.mp3');
  final stripped = dot == -1 ? base : base.substring(0, dot);
  return stripped.replaceAll('_', ' ').trim();
}
