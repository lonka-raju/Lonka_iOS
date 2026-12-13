class EnglishLetter {
  const EnglishLetter(this.upper, this.word, this.emoji);

  final String upper;
  final String word;
  final String emoji;

  String get lower => upper.toLowerCase();

  String get capitalSentence => 'It is a capital $upper';
  String get smallSentence => 'It is a small $lower';
  String get example => '$upper for $word';
}

const englishAlphabet = <EnglishLetter>[
  EnglishLetter('A', 'Apple', '🍎'),
  EnglishLetter('B', 'Ball', '⚽'),
  EnglishLetter('C', 'Cat', '🐱'),
  EnglishLetter('D', 'Dog', '🐶'),
  EnglishLetter('E', 'Elephant', '🐘'),
  EnglishLetter('F', 'Fish', '🐟'),
  EnglishLetter('G', 'Grapes', '🍇'),
  EnglishLetter('H', 'Hat', '🎩'),
  EnglishLetter('I', 'Ice cream', '🍦'),
  EnglishLetter('J', 'Juice', '🧃'),
  EnglishLetter('K', 'Kite', '🪁'),
  EnglishLetter('L', 'Lion', '🦁'),
  EnglishLetter('M', 'Monkey', '🐵'),
  EnglishLetter('N', 'Nut', '🥜'),
  EnglishLetter('O', 'Orange', '🍊'),
  EnglishLetter('P', 'Parrot', '🦜'),
  EnglishLetter('Q', 'Queen', '👸'),
  EnglishLetter('R', 'Rabbit', '🐰'),
  EnglishLetter('S', 'Sun', '☀️'),
  EnglishLetter('T', 'Tiger', '🐯'),
  EnglishLetter('U', 'Umbrella', '☂️'),
  EnglishLetter('V', 'Van', '🚐'),
  EnglishLetter('W', 'Watch', '⌚'),
  EnglishLetter('X', 'X-ray', '🦴'),
  EnglishLetter('Y', 'Yo-yo', '🪀'),
  EnglishLetter('Z', 'Zebra', '🦓'),
];
