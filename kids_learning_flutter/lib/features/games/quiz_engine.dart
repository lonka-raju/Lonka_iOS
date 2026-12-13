import 'dart:math' as math;

import '../../core/models/app_language.dart';
import '../../core/utils/number_words.dart';
import '../../data/english_alphabet.dart';
import '../../data/script_letters.dart';
import '../../data/things.dart';

enum QuizKind {
  lettersEn('findLetterEn'),
  lettersTe('findLetterTe'),
  lettersHi('findLetterHi'),
  numbers('whichNumber'),
  colors('whichColor'),
  fruits('whichFruit'),
  vegetables('whichVeg');

  const QuizKind(this.titleKey);
  final String titleKey;
}

enum OptionStyle { text, emoji, swatch }

/// One answer option in a quiz round.
class QuizOption {
  const QuizOption({
    required this.id,
    required this.itemId,
    required this.style,
    required this.display,
    this.family,
    this.colorValue,
    required this.spokenName,
  });

  /// Unique within the pool; used to compare answers.
  final String id;

  /// Id used when the child earns progress for this item.
  final String itemId;
  final OptionStyle style;
  final String display;
  final String? family;
  final int? colorValue;
  final String spokenName;
}

class QuizRound {
  const QuizRound({
    required this.correct,
    required this.options,
    required this.prompt,
    required this.speechLang,
  });

  final QuizOption correct;
  final List<QuizOption> options;
  final String prompt;
  final AppLang speechLang;
}

const quizRoundsPerGame = 5;

/// Builds the answer pool for [kind]. [ui] is the app language, used for
/// numbers, colours, fruits and vegetables.
List<QuizOption> quizPool(QuizKind kind, AppLang ui, math.Random rnd) {
  switch (kind) {
    case QuizKind.lettersEn:
      return [
        for (final e in englishAlphabet) ...[
          QuizOption(
            id: 'cap-${e.upper}',
            itemId: 'en:${e.upper}',
            style: OptionStyle.text,
            display: e.upper,
            spokenName: 'capital ${e.upper}',
          ),
          QuizOption(
            id: 'small-${e.lower}',
            itemId: 'en:${e.lower}',
            style: OptionStyle.text,
            display: e.lower,
            spokenName: 'small ${e.lower}',
          ),
        ],
      ];
    case QuizKind.lettersTe:
    case QuizKind.lettersHi:
      final lang = kind == QuizKind.lettersTe ? AppLang.te : AppLang.hi;
      return [
        for (final x in scriptAlphabet(lang))
          QuizOption(
            id: x.glyph,
            itemId: '${lang.code}:${x.glyph}',
            style: OptionStyle.text,
            display: x.glyph,
            family: lang == AppLang.te ? 'NotoSansTelugu' : 'NotoSansDevanagari',
            spokenName: x.glyph,
          ),
      ];
    case QuizKind.numbers:
      return [
        for (var n = 1; n <= 100; n++)
          QuizOption(
            id: '$n',
            itemId: 'num:$n',
            style: OptionStyle.text,
            display: '$n',
            spokenName: numberWords(n, ui),
          ),
      ];
    case QuizKind.colors:
      return [
        for (final t in colorThings)
          QuizOption(
            id: t.id,
            itemId: 'color:${t.id}',
            style: OptionStyle.swatch,
            display: t.name(ui),
            colorValue: t.colorValue,
            spokenName: t.name(ui),
          ),
      ];
    case QuizKind.fruits:
    case QuizKind.vegetables:
      final kindOf = kind == QuizKind.fruits ? ThingKind.fruit : ThingKind.vegetable;
      return [
        for (final t in thingsOfKind(kindOf))
          QuizOption(
            id: t.id,
            itemId: '${kindOf.name}:${t.id}',
            style: OptionStyle.emoji,
            display: t.emoji!,
            spokenName: t.name(ui),
          ),
      ];
  }
}

AppLang quizSpeechLang(QuizKind kind, AppLang ui) {
  switch (kind) {
    case QuizKind.lettersEn:
      return AppLang.en;
    case QuizKind.lettersTe:
      return AppLang.te;
    case QuizKind.lettersHi:
      return AppLang.hi;
    default:
      return ui;
  }
}

String quizPrompt(QuizKind kind, QuizOption target, AppLang ui) {
  switch (kind) {
    case QuizKind.lettersEn:
      return 'Find the ${target.spokenName}';
    case QuizKind.lettersTe:
      return '${target.spokenName} కనుక్కో';
    case QuizKind.lettersHi:
      return '${target.spokenName} ढूँढो';
    case QuizKind.numbers:
      switch (ui) {
        case AppLang.en:
          return 'Which number is ${target.spokenName}?';
        case AppLang.te:
          return '${target.spokenName} ఏది?';
        case AppLang.hi:
          return '${target.spokenName} कौन सी संख्या है?';
      }
    case QuizKind.colors:
      switch (ui) {
        case AppLang.en:
          return 'Find the color ${target.spokenName}';
        case AppLang.te:
          return '${target.spokenName} రంగు ఏది?';
        case AppLang.hi:
          return '${target.spokenName} रंग कौन सा है?';
      }
    case QuizKind.fruits:
    case QuizKind.vegetables:
      switch (ui) {
        case AppLang.en:
          return 'Find the ${target.spokenName.toLowerCase()}';
        case AppLang.te:
          return '${target.spokenName} ఏది?';
        case AppLang.hi:
          return '${target.spokenName} कौन सा है?';
      }
  }
}

/// Builds [quizRoundsPerGame] rounds with four options each and no repeats of
/// the correct answer inside a game.
List<QuizRound> buildQuiz(QuizKind kind, AppLang ui, {math.Random? random}) {
  final rnd = random ?? math.Random();
  final pool = quizPool(kind, ui, rnd);
  final targetPool = kind == QuizKind.numbers
      ? pool.where((o) => int.parse(o.id) <= 30).toList()
      : List<QuizOption>.of(pool);
  targetPool.shuffle(rnd);
  final speechLang = quizSpeechLang(kind, ui);
  final rounds = <QuizRound>[];
  for (final target in targetPool.take(quizRoundsPerGame)) {
    final distractors = pool.where((o) => o.id != target.id).toList()
      ..shuffle(rnd);
    final options = [target, ...distractors.take(3)]..shuffle(rnd);
    rounds.add(QuizRound(
      correct: target,
      options: options,
      prompt: quizPrompt(kind, target, ui),
      speechLang: speechLang,
    ));
  }
  return rounds;
}
