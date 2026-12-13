# Little Learners (kids_learning)

A kid-safe Flutter app (iOS, Android and web from one codebase) where toddlers and
preschoolers tap a tile and it speaks.

**Content:** English alphabet (capital and small letters are separate tap targets:
"It is a capital A" / "It is a small a", then "A for Apple"), Telugu alphabet
(vowels and consonants), Hindi alphabet (swar and vyanjan), numbers 1 to 100
("It is twenty five"), colors, fruits and vegetables ("This is an apple. Apple").

**Engagement:** a CustomPainter mascot (Lumi) that waves and cheers, bouncy tiles,
stars, daily streak, a "Learn 10 things today" goal, 15 collectible stickers,
confetti, and "Find the letter / Which number / color / fruit" mini-games with
audio prompts and no fail screens (a wrong answer only dims the tile and says
"Try again!").

**Settings (behind a parent gate):** UI language (English / Telugu / Hindi), theme
(system / light / dark), voice on/off, speech speed and pitch (default is slow),
sound effects, reduce motion, parent gate on/off.

**Privacy:** no ads, no analytics, no accounts, no network calls and no external
links. Progress and settings stay on the device (`shared_preferences`). The web build
loads no third-party resources (fonts, emoji and CanvasKit are bundled).

## Requirements

Flutter **3.50+** (tested on 3.50.3 / Dart 3.14.3). In this SDK Material ships as
`package:material_ui`. The whole app imports it through one file,
`lib/core/ui.dart`. On an older SDK, change that file's single export to
`export 'package:flutter/material.dart';` and drop the `material_ui` dependency
from `pubspec.yaml`.

## Run

```bash
flutter pub get

# Web (Chrome)
flutter run -d chrome

# Android (device or emulator)
flutter run -d <android-device-id>

# iOS (macOS + Xcode only)
cd ios && pod install && cd ..
flutter run -d <ios-device-id>
```

Build for release:

```bash
flutter build web --release --no-web-resources-cdn   # fully offline / self-hosted
flutter build apk --release
flutter build ios --release
```

`--no-web-resources-cdn` bundles CanvasKit locally so nothing is fetched from Google.
Serve `build/web` with any static server, for example
`python3 -m http.server 8080 -d build/web`.

Checks:

```bash
flutter analyze
flutter test
```

## Speech (text-to-speech) and voices

The app uses `flutter_tts` with `en-US`, `te-IN` and `hi-IN`. It speaks with whatever
voice the device or browser has, so Telugu and Hindi need a voice installed.

If a voice is missing the app still tries to speak, and shows a friendly note once per
language: "Ask a grown-up to install it in the device Text-to-speech settings."

- **Android:** install or update *Speech Services by Google*, then Settings >
  System > Languages > Text-to-speech output > Google > Install voice data, and
  download Telugu (India) and Hindi (India). The manifest already declares the
  `TTS_SERVICE` query that Android 11+ needs.
- **iOS:** Settings > Accessibility > Spoken Content > Voices > add Telugu and Hindi
  voices (a few are bundled; others are a download).
- **Web:** uses the browser's Web Speech API. Chrome on desktop/Android and Safari
  usually include Hindi; Telugu depends on the OS voices. Browsers need a first tap
  before they will speak, which is natural in this app. Headless browsers usually
  have no voices.

Use Settings > "Test voice" to try each language.

## Project structure

```
lib/
  main.dart, app.dart            entry, MaterialApp, themes, global SnackBar, celebrations
  core/
    l10n/strings.dart            UI labels for English / Telugu / Hindi
    models/app_language.dart     AppLang (locale codes, native names)
    speech/                      SpeechService (flutter_tts), SpeechController (Riverpod)
    audio/                       ToneSynth (sfx generated in code, no audio assets), SfxService
    storage/prefs.dart           SharedPreferences + clock providers
    theme/app_theme.dart         palette, fonts, emoji font family
    utils/                       number_words.dart, streak.dart (pure, unit tested)
    widgets/                     BouncyTap, Mascot, FloatingShapes, StatsBar, FunScaffold, ...
  data/                          english_alphabet, script_letters (te/hi), things (colors/fruits/veg)
  features/
    home/  learn/  games/  progress/  settings/
assets/fonts/                    Fredoka, Noto Sans Telugu, Noto Sans Devanagari, KidsEmoji (subset)
assets/licenses/                 SIL OFL texts for the bundled fonts
tool/subset_emoji.sh             regenerates the web emoji font
test/                            unit + widget tests
```

State management is Riverpod (`Notifier` / `NotifierProvider`). Speech, sfx, prefs and
the clock are injectable providers, which is how the tests fake them.

## Extending content

- **A new fruit / vegetable / color:** add a `Thing(...)` to the matching list in
  `lib/data/things.dart` (English, Telugu and Hindi names, emoji, color). It appears
  in its grid and in the quiz pool automatically.
- **Letters:** edit `lib/data/english_alphabet.dart` or `lib/data/script_letters.dart`
  (glyph, group, example word, emoji).
- **UI text:** add a key to `_labels` in `lib/core/l10n/strings.dart` as
  `[English, Telugu, Hindi]`. There is a test that every key has all three.
- **Another language:** add an `AppLang` value (locale code and native name), extend
  `_labels`, number words in `number_words.dart`, and the data files. Bundle a font
  for its script under `assets/fonts` and register it in `pubspec.yaml`.
- **A badge:** add a `BadgeDef` in `lib/features/progress/badges.dart` and award it in
  `ProgressNotifier` (`progress_state.dart`).
- **Emoji on the web:** emoji are drawn from the bundled `KidsEmoji` subset font on
  web (mobile uses the system emoji). After adding emoji, run `tool/subset_emoji.sh`
  (`tool/subset_emoji.sh /path/to/NotoColorEmoji.ttf`; needs Python `fonttools` and `brotli`).

## Notes and caveats

- Telugu and Hindi sentences, example words and number words are written for young
  learners, but please have a native speaker review them before publishing.
- Fonts are SIL OFL 1.1 (texts in `assets/licenses`). Emoji artwork comes from the
  device, or from Noto Color Emoji on web (OFL).
- App icons are the Flutter defaults; replace them (for example with
  `flutter_launcher_icons`) before store release.
- The application id is `com.lonka.kids_learning`; change it before publishing.
- Android and iOS builds were not run in the development environment (Linux VM, no Android SDK or Xcode). The Android manifest and iOS `Info.plist` need no special permissions. Web was built and tested.
