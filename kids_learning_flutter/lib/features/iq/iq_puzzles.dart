import 'dart:math' as math;

/// "What comes next?" — a short emoji sequence and three choices.
class PatternRound {
  const PatternRound({
    required this.sequence,
    required this.answer,
    required this.choices,
  });

  final List<String> sequence;
  final String answer;
  final List<String> choices;
}

/// Four pictures. [odd] is the one that does not belong.
class OddRound {
  const OddRound({required this.items, required this.odd});

  final List<String> items;
  final String odd;
}

const iqRoundsPerGame = 5;
const memoryPairCount = 6;

const _choicePool = [
  '🐱', '🐶', '🐘', '🦁', '🍎', '🍌', '🍇', '🍊',
  '⭐', '🌈', '🌸', '🍦', '🥕', '🍅', '🚆', '🐦',
];

const _patterns = <(List<String>, String)>[
  (['🐱', '🐶', '🐱', '🐶'], '🐱'),
  (['🍎', '🍌', '🍎', '🍌'], '🍎'),
  (['⭐', '🌈', '⭐', '🌈'], '⭐'),
  (['🐘', '🦁', '🐘', '🦁'], '🐘'),
  (['🌸', '🍦', '🌸', '🍦'], '🌸'),
  (['🍎', '🍎', '🍌', '🍌'], '🍎'),
  (['🐱', '🐱', '🐶', '🐶'], '🐱'),
  (['⭐', '🌈', '🌸', '⭐'], '🌈'),
  (['🍎', '🍌', '🍇', '🍎'], '🍌'),
  (['🐶', '🐘', '🦁', '🐶'], '🐘'),
];

const _oddGroups = <(List<String>, String)>[
  (['🍎', '🍌', '🍇', '🍊'], '🐱'),
  (['🐱', '🐶', '🐘', '🦁'], '🍎'),
  (['🥕', '🍅', '🌽', '🥔'], '🚆'),
  (['🚆', '🚐', '🚚', '🚢'], '🐦'),
  (['⭐', '🌈', '🌸', '☀'], '🥔'),
  (['🍦', '🍎', '🍌', '🍇'], '🐘'),
];

const _memoryPool = [
  '🍎', '🍌', '🍇', '🍊', '🐱', '🐶', '🐘', '🦁',
  '⭐', '🌈', '🌸', '🍦', '🥕', '🍅',
];

List<String> _threeChoices(math.Random rnd, String answer) {
  final rest = [..._choicePool.where((e) => e != answer)]..shuffle(rnd);
  return [answer, rest[0], rest[1]]..shuffle(rnd);
}

List<PatternRound> buildPatternRounds(math.Random rnd, {int count = iqRoundsPerGame}) {
  final order = [..._patterns]..shuffle(rnd);
  return [
    for (final pattern in order.take(count))
      PatternRound(
        sequence: pattern.$1,
        answer: pattern.$2,
        choices: _threeChoices(rnd, pattern.$2),
      ),
  ];
}

List<OddRound> buildOddRounds(math.Random rnd, {int count = iqRoundsPerGame}) {
  final order = [..._oddGroups]..shuffle(rnd);
  return [
    for (final group in order.take(count))
      OddRound(
        odd: group.$2,
        items: ([...group.$1.take(3), group.$2]..shuffle(rnd)),
      ),
  ];
}

/// Two of each picture, shuffled. Length is `pairs * 2`.
List<String> buildMemoryDeck(math.Random rnd, {int pairs = memoryPairCount}) {
  final pool = [..._memoryPool]..shuffle(rnd);
  final chosen = pool.take(pairs).toList();
  return [...chosen, ...chosen]..shuffle(rnd);
}
