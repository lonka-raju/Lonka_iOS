import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/sfx_service.dart';
import '../../core/models/app_language.dart';
import '../../core/speech/speech_controller.dart';
import '../progress/progress_state.dart';

extension LearnTap on WidgetRef {
  /// Shared reaction to tapping a learning tile: blip, speak, award a star.
  void learnTap({
    required String itemId,
    required String text,
    required AppLang speechLang,
  }) {
    read(sfxProvider)(Sfx.tap);
    read(speechControllerProvider.notifier).speak(text, speechLang);
    read(progressProvider.notifier).recordLearn(itemId);
  }
}
