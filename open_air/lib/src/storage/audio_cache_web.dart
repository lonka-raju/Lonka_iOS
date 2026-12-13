import 'dart:js_interop';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:idb_shim/idb_browser.dart';
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/storage/audio_cache.dart';
import 'package:web/web.dart' as web;

AudioCache createAudioCache() => WebAudioCache();

const _webDownloadLimit = 80 * 1024 * 1024;

class WebAudioCache implements AudioCache {
  Database? _database;
  final http.Client _client = http.Client();
  final Map<String, String> _blobUrls = {};

  @override
  Future<void> init() async {
    _database = await idbFactoryBrowser.open(
      'open_air',
      version: 1,
      onUpgradeNeeded: (event) {
        final database = event.database;
        if (!database.objectStoreNames.contains('audio')) {
          database.createObjectStore('audio');
        }
      },
    );
  }

  @override
  Future<bool> exists(String id) async {
    final database = _db();
    final txn = database.transaction('audio', idbModeReadOnly);
    final count = await txn.objectStore('audio').count(id);
    await txn.completed;
    return count > 0;
  }

  @override
  Future<void> download(
    String id,
    Uri url,
    void Function(double progress) onProgress,
  ) async {
    final request = http.Request('GET', url);
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw ArchiveException('The archive returned ${response.statusCode}.');
    }
    final total = response.contentLength ?? 0;
    if (total > _webDownloadLimit) {
      throw ArchiveException(
        'This recording is too large to store in the browser. Play it online, or save it in the iOS or Android app.',
      );
    }
    final builder = BytesBuilder(copy: false);
    var received = 0;
    var lastReport = 0.0;
    await for (final chunk in response.stream) {
      received += chunk.length;
      if (received > _webDownloadLimit) {
        throw ArchiveException(
          'This recording is too large to store in the browser. Play it online, or save it in the iOS or Android app.',
        );
      }
      builder.add(chunk);
      final value = total > 0 ? received / total : 0.0;
      if (value == 1 || value - lastReport >= 0.01) {
        lastReport = value;
        onProgress(value.clamp(0, 1));
      }
    }
    if (received == 0) {
      throw ArchiveException('The download was empty.');
    }
    await _put(id, builder.takeBytes());
    onProgress(1);
  }

  @override
  Future<Uri> playbackUri(String id) async {
    final cached = _blobUrls[id];
    if (cached != null) return Uri.parse(cached);
    final bytes = await _read(id);
    if (bytes == null) {
      throw ArchiveException('That download is missing. Save it again.');
    }
    final url = _blobUrl(bytes);
    _blobUrls[id] = url;
    return Uri.parse(url);
  }

  @override
  Future<void> delete(String id) async {
    final cached = _blobUrls.remove(id);
    if (cached != null) web.URL.revokeObjectURL(cached);
    final database = _db();
    final txn = database.transaction('audio', idbModeReadWrite);
    await txn.objectStore('audio').delete(id);
    await txn.completed;
  }

  Future<void> _put(String id, Uint8List bytes) async {
    final database = _db();
    final txn = database.transaction('audio', idbModeReadWrite);
    await txn.objectStore('audio').put(bytes, id);
    await txn.completed;
  }

  Future<Uint8List?> _read(String id) async {
    final database = _db();
    final txn = database.transaction('audio', idbModeReadOnly);
    final value = await txn.objectStore('audio').getObject(id);
    await txn.completed;
    if (value == null) return null;
    if (value is Uint8List) return value;
    if (value is List<int>) return Uint8List.fromList(value);
    return null;
  }

  Database _db() {
    final database = _database;
    if (database == null) {
      throw ArchiveException('Storage is not ready yet.');
    }
    return database;
  }

  String _blobUrl(Uint8List bytes) {
    final parts = <web.BlobPart>[bytes.toJS].toJS;
    final blob = web.Blob(parts, web.BlobPropertyBag(type: 'audio/mpeg'));
    return web.URL.createObjectURL(blob);
  }
}
