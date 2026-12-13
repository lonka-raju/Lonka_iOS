import 'package:flutter/foundation.dart';
import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/storage/library_repository.dart';

class LibraryController extends ChangeNotifier {
  LibraryController(this._repository);

  final LibraryRepository _repository;
  List<SavedTrack> _tracks = [];
  final Map<String, double> _progress = {};

  List<SavedTrack> get tracks => List.unmodifiable(_tracks);

  bool isSaved(String id) => _tracks.any((track) => track.id == id);

  double? progressFor(String id) => _progress[id];

  Future<void> load() async {
    _tracks = await _repository.read();
    notifyListeners();
  }

  Future<String?> download(RemoteTrack track) async {
    if (isSaved(track.id) || _progress.containsKey(track.id)) return null;
    if (_progress.isNotEmpty) {
      return 'Finish the current download first.';
    }
    _progress[track.id] = 0;
    notifyListeners();
    try {
      final saved = await _repository.download(track, (value) {
        _progress[track.id] = value;
        notifyListeners();
      });
      _tracks.removeWhere((item) => item.id == saved.id);
      _tracks.insert(0, saved);
      _progress.remove(track.id);
      notifyListeners();
      return null;
    } catch (error) {
      _progress.remove(track.id);
      notifyListeners();
      return friendlyError(error);
    }
  }

  Future<void> delete(String id) async {
    _tracks.removeWhere((track) => track.id == id);
    _progress.remove(id);
    notifyListeners();
    await _repository.delete(id);
    _tracks = await _repository.read();
    notifyListeners();
  }

  Future<Uri> playbackUri(String id) => _repository.playbackUri(id);
}
