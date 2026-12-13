import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/services/archive_catalog.dart';

enum RepeatSetting { off, all, one }

class PlayerController extends ChangeNotifier {
  PlayerController(this._player);

  final AudioPlayer _player;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<Playable> _queue = [];
  int _index = 0;
  Playable? _current;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  PlayerState? _state;
  RepeatSetting _loop = RepeatSetting.off;
  String? _error;
  bool _handlingComplete = false;

  Playable? get current => _current;
  Duration get position => _position;
  Duration get duration => _duration;
  RepeatSetting get loop => _loop;
  String? get error => _error;
  bool get isPlaying => _state?.playing ?? false;
  bool get isBuffering {
    final processing = _state?.processingState;
    return processing == ProcessingState.loading ||
        processing == ProcessingState.buffering;
  }

  Future<void> init() async {
    _subscriptions.add(
      _player.positionStream.listen((position) {
        _position = position;
        notifyListeners();
      }),
    );
    _subscriptions.add(
      _player.durationStream.listen((duration) {
        _duration = duration ?? Duration.zero;
        notifyListeners();
      }),
    );
    _subscriptions.add(
      _player.playerStateStream.listen((state) {
        _state = state;
        if (state.processingState == ProcessingState.completed &&
            !_handlingComplete) {
          _handlingComplete = true;
          unawaited(
            _onTrackCompleted().whenComplete(() => _handlingComplete = false),
          );
        }
        notifyListeners();
      }),
    );
  }

  Future<void> playQueue(List<Playable> queue, int index) async {
    if (queue.isEmpty) return;
    _queue = queue;
    await _load(index.clamp(0, queue.length - 1));
  }

  Future<void> toggle() async {
    if (_current == null) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> skipNext() async {
    if (_queue.isEmpty || _current == null) return;
    if (_index + 1 < _queue.length) {
      await _load(_index + 1);
    } else if (_loop == RepeatSetting.all) {
      await _load(0);
    }
  }

  Future<void> skipPrevious() async {
    if (_current == null) return;
    if (_position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    if (_index > 0) {
      await _load(_index - 1);
      return;
    }
    await seek(Duration.zero);
  }

  void cycleLoop() {
    _loop = switch (_loop) {
      RepeatSetting.off => RepeatSetting.all,
      RepeatSetting.all => RepeatSetting.one,
      RepeatSetting.one => RepeatSetting.off,
    };
    notifyListeners();
  }

  Future<void> stop() async {
    _queue = [];
    _current = null;
    _position = Duration.zero;
    _duration = Duration.zero;
    _error = null;
    notifyListeners();
    await _player.stop();
  }

  Future<void> _load(int index) async {
    final track = _queue[index];
    _index = index;
    _current = track;
    _position = Duration.zero;
    _duration = Duration.zero;
    _error = null;
    notifyListeners();
    try {
      final artwork = Uri.tryParse(track.artworkUrl);
      await _player.setAudioSource(
        AudioSource.uri(
          track.uri,
          tag: MediaItem(
            id: track.id,
            title: track.title,
            album: track.album,
            artist: track.artist,
            artUri: artwork != null && artwork.hasScheme ? artwork : null,
          ),
        ),
      );
      await _player.play();
    } catch (error) {
      _error = friendlyError(error);
      notifyListeners();
      throw ArchiveException(_error!);
    }
  }

  Future<void> _onTrackCompleted() async {
    if (_current == null) return;
    if (_loop == RepeatSetting.one) {
      await _player.seek(Duration.zero);
      await _player.play();
      return;
    }
    await skipNext();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
