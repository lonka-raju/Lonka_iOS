import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/core/audio/tone_synth.dart';
import 'package:kids_learning/core/l10n/strings.dart';
import 'package:kids_learning/core/models/app_language.dart';
import 'package:kids_learning/data/english_alphabet.dart';
import 'package:kids_learning/data/script_letters.dart';
import 'package:kids_learning/data/things.dart';
import 'package:kids_learning/features/games/quiz_engine.dart';

void main() {
  test('English alphabet has 26 letters with capital and small phrases', () {
    expect(englishAlphabet.length, 26);
    final a = englishAlphabet.first;
    expect(a.capitalSentence, 'It is a capital A');
    expect(a.smallSentence, 'It is a small a');
    expect(a.example, 'A for Apple');
    expect(englishAlphabet.map((e) => e.upper).join(), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
  });

  test('Telugu and Hindi alphabets have vowels and consonants', () {
    for (final list in [teluguAlphabet, hindiAlphabet]) {
      expect(list.where((l) => l.group == LetterGroup.vowel), isNotEmpty);
      expect(list.where((l) => l.group == LetterGroup.consonant).length, greaterThan(30));
      expect(list.map((l) => l.glyph).toSet().length, list.length);
    }
    expect(teluguAlphabet.first.sentence(AppLang.te), 'అ. అ అంటే అమ్మ');
    expect(hindiAlphabet.first.sentence(AppLang.hi), 'अ. अ से अजगर');
  });

  test('thing sentences follow "This is an apple. Apple"', () {
    final apple = fruitThings.firstWhere((t) => t.id == 'apple');
    expect(apple.sentence(AppLang.en), 'This is an apple. Apple');
    final grapes = fruitThings.firstWhere((t) => t.id == 'grapes');
    expect(grapes.sentence(AppLang.en), 'These are grapes. Grapes');
    final red = colorThings.first;
    expect(red.sentence(AppLang.en), 'This is red. Red');
    expect(apple.sentence(AppLang.hi), 'यह सेब है। सेब');
  });

  test('every UI label has English, Telugu and Hindi text', () {
    for (final key in L10n.keys) {
      final entry = L10n.entry(key)!;
      expect(entry.length, 3, reason: key);
      for (final text in entry) {
        expect(text.trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('quiz rounds have 4 unique options including the answer', () {
    for (final kind in QuizKind.values) {
      for (final ui in AppLang.values) {
        final rounds = buildQuiz(kind, ui);
        expect(rounds.length, quizRoundsPerGame, reason: '$kind $ui');
        for (final r in rounds) {
          expect(r.options.length, 4);
          expect(r.options.map((o) => o.id).toSet().length, 4);
          expect(r.options.any((o) => o.id == r.correct.id), isTrue);
          expect(r.prompt, isNotEmpty);
        }
      }
    }
  });

  test('generated sound effects are valid WAV data', () {
    final bytes = ToneSynth.correct;
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
    expect(bytes.length, greaterThan(1000));
  });
}
