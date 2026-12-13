import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/app.dart';
import 'package:kids_learning/core/audio/sfx_service.dart';
import 'package:kids_learning/core/speech/speech_controller.dart';
import 'package:kids_learning/core/speech/speech_service.dart';
import 'package:kids_learning/core/storage/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SpokenLine {
  SpokenLine(this.text, this.locale, this.rate, this.pitch);
  final String text;
  final String locale;
  final double rate;
  final double pitch;
}

class FakeSpeechService implements SpeechService {
  FakeSpeechService({this.availabilityResult = VoiceAvailability.available});

  final VoiceAvailability availabilityResult;
  final List<SpokenLine> spoken = [];

  @override
  Future<void> speak(
    String text, {
    required String locale,
    required double rate,
    required double pitch,
  }) async {
    spoken.add(SpokenLine(text, locale, rate, pitch));
  }

  @override
  Future<void> stop() async {}

  @override
  Future<VoiceAvailability> availability(String locale) async =>
      availabilityResult;
}

class Harness {
  Harness(this.speech, this.container);
  final FakeSpeechService speech;
  final ProviderContainer container;
}

/// Pumps the whole app with fake speech/audio and in-memory preferences.
/// Motion is reduced by default so `pumpAndSettle` can finish.
Future<Harness> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  FakeSpeechService? speech,
  DateTime? now,
  Size size = const Size(430, 1700),
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'settings.reduceMotion': true,
    ...prefs,
  });
  final sp = await SharedPreferences.getInstance();
  final fake = speech ?? FakeSpeechService();
  final container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    speechServiceProvider.overrideWithValue(fake),
    sfxServiceProvider.overrideWithValue(silentSfx()),
    if (now != null) clockProvider.overrideWithValue(() => now),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const KidsLearningApp(),
    ),
  );
  await tester.pumpAndSettle();
  return Harness(fake, container);
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
}
