import 'dart:convert';

import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/storage/audio_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LibraryRepository {
  LibraryRepository(this._prefs, this._cache);

  static const _key = 'open_air.library.v1';

  final SharedPreferences _prefs;
  final AudioCache _cache;

  Future<List<SavedTrack>> read() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final tracks = <SavedTrack>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      final track = SavedTrack.fromJson(Map<String, dynamic>.from(item));
      if (track.id.isEmpty) continue;
      if (await _cache.exists(track.id)) tracks.add(track);
    }
    tracks.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return tracks;
  }

  Future<SavedTrack> download(
    RemoteTrack track,
    void Function(double progress) onProgress,
  ) async {
    try {
      await _cache.download(track.id, track.uri, onProgress);
      final saved = SavedTrack.fromRemote(track, DateTime.now());
      final all = await read();
      all.removeWhere((item) => item.id == saved.id);
      all.insert(0, saved);
      await _write(all);
      return saved;
    } catch (error) {
      await _cache.delete(track.id);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    await _cache.delete(id);
    final all = await read();
    all.removeWhere((track) => track.id == id);
    await _write(all);
  }

  Future<Uri> playbackUri(String id) => _cache.playbackUri(id);

  Future<void> _write(List<SavedTrack> tracks) {
    final payload = jsonEncode(tracks.map((track) => track.toJson()).toList());
    return _prefs.setString(_key, payload);
  }
}
