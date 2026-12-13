import 'package:flutter_test/flutter_test.dart';
import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/services/archive_catalog.dart';

void main() {
  test('builds a search across the open collections', () {
    final query = buildArchiveQuery('felt piano!', SourceFilter.all);
    expect(query, contains('collection:opensource_audio'));
    expect(query, contains('collection:netlabels'));
    expect(query, contains('collection:publicdomainaudio'));
    expect(query, contains('(title:felt OR creator:felt)'));
    expect(query, contains('(title:piano OR creator:piano)'));
    expect(query, isNot(contains('!')));
  });

  test('narrows the query to one source', () {
    expect(
      buildArchiveQuery('jazz', SourceFilter.netlabels),
      startsWith('collection:netlabels AND'),
    );
  });

  test('rejects an empty search', () {
    expect(buildArchiveQuery('   + - ', SourceFilter.all), isNull);
  });

  test('parses search hits and labels the source', () {
    final page = parseSearchResponse({
      'response': {
        'numFound': 2,
        'docs': [
          {
            'identifier': 'night-piano',
            'title': 'Night Piano',
            'creator': ['Ada', 'Bo'],
            'collection': ['opensource_audio', 'netlabels'],
          },
          {
            'identifier': 'old-song',
            'title': 'Old Song',
            'collection': 'publicdomainaudio',
          },
        ],
      },
    });

    expect(page.total, 2);
    expect(page.albums.first.creator, 'Ada, Bo');
    expect(page.albums.first.source, 'Netlabel');
    expect(page.albums.last.creator, 'Unknown artist');
    expect(page.albums.last.source, 'Public domain');
  });

  test('keeps the better mp3 when an item has two encodes', () {
    const album = AlbumSummary(
      identifier: 'demo-album',
      title: 'Demo',
      creator: 'Ada',
      source: 'Netlabel',
    );
    final tracks = parseTrackFiles(
      album: album,
      metadata: {
        'files': [
          {
            'name': 'song.mp3',
            'format': '64Kbps MP3',
            'size': '40000',
            'length': '30',
            'title': 'Song',
            'original': 'song.wav',
          },
          {
            'name': 'song_vbr.mp3',
            'format': 'VBR MP3',
            'size': '120000',
            'length': '30.5',
            'title': 'Song',
            'original': 'song.wav',
          },
          {
            'name': 'notes.txt',
            'format': 'Text',
            'size': '20',
          },
        ],
      },
    );

    expect(tracks, hasLength(1));
    expect(tracks.single.title, 'Song');
    expect(tracks.single.sizeBytes, 120000);
    expect(tracks.single.duration, const Duration(milliseconds: 30500));
    expect(
      tracks.single.uri.toString(),
      'https://archive.org/download/demo-album/song_vbr.mp3',
    );
  });

  test('encodes spaces in download urls', () {
    expect(
      trackUri('demo album', 'My Song.mp3').toString(),
      'https://archive.org/download/demo%20album/My%20Song.mp3',
    );
  });
}
