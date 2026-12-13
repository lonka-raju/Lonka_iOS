import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/storage/audio_cache.dart';
import 'package:open_air/src/storage/storage_name.dart';
import 'package:path_provider/path_provider.dart';

AudioCache createAudioCache() => IoAudioCache();

class IoAudioCache implements AudioCache {
  Directory? _folder;
  final http.Client _client = http.Client();

  @override
  Future<void> init() async {
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory('${root.path}/audio');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    _folder = folder;
  }

  @override
  Future<bool> exists(String id) async {
    return File(_path(id)).exists();
  }

  @override
  Future<void> download(
    String id,
    Uri url,
    void Function(double progress) onProgress,
  ) async {
    final file = File(_path(id));
    final partial = File('${file.path}.part');
    if (await partial.exists()) await partial.delete();
    try {
      final request = http.Request('GET', url);
      request.headers['User-Agent'] = 'OpenAir/1.0 (open audio player)';
      final response = await _client.send(request);
      if (response.statusCode != 200) {
        throw ArchiveException('The archive returned ${response.statusCode}.');
      }
      final total = response.contentLength ?? 0;
      var received = 0;
      var lastReport = 0.0;
      final sink = partial.openWrite();
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          final value = total > 0 ? received / total : 0.0;
          if (value == 1 || value - lastReport >= 0.01) {
            lastReport = value;
            onProgress(value.clamp(0, 1));
          }
        }
      } finally {
        await sink.close();
      }
      if (received == 0) {
        throw ArchiveException('The download was empty.');
      }
      if (await file.exists()) await file.delete();
      await partial.rename(file.path);
      onProgress(1);
    } catch (error) {
      if (await partial.exists()) await partial.delete();
      rethrow;
    }
  }

  @override
  Future<Uri> playbackUri(String id) async {
    final file = File(_path(id));
    if (!await file.exists()) {
      throw ArchiveException('That download is missing. Save it again.');
    }
    return file.uri;
  }

  @override
  Future<void> delete(String id) async {
    final file = File(_path(id));
    if (await file.exists()) await file.delete();
  }

  String _path(String id) {
    final folder = _folder;
    if (folder == null) {
      throw ArchiveException('Storage is not ready yet.');
    }
    return '${folder.path}/${storageName(id)}.mp3';
  }
}
