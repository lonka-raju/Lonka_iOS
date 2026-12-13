import 'package:open_air/src/storage/audio_cache.dart';
import 'package:open_air/src/storage/audio_cache_io.dart'
    if (dart.library.html) 'package:open_air/src/storage/audio_cache_web.dart'
    as impl;

AudioCache createAudioCache() => impl.createAudioCache();
