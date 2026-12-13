import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/features/iq/iq_puzzles.dart';

void main() {
  test('pattern rounds end with the answer among three different choices', () {
    final rounds = buildPatternRounds(Random(1));
    expect(rounds.length, iqRoundsPerGame);
    for (final round in rounds) {
      expect(round.sequence, isNotEmpty);
      expect(round.choices.length, 3);
      expect(round.choices.toSet().length, 3);
      expect(round.choices, contains(round.answer));
    }
  });

  test('odd-one-out rounds show four pictures and one outsider', () {
    final rounds = buildOddRounds(Random(2));
    expect(rounds.length, iqRoundsPerGame);
    for (final round in rounds) {
      expect(round.items.length, 4);
      expect(round.items.toSet().length, 4);
      expect(round.items, contains(round.odd));
      expect(round.items.where((e) => e == round.odd).length, 1);
    }
  });

  test('memory deck is pairs, shuffled into an even grid', () {
    final deck = buildMemoryDeck(Random(3));
    expect(deck.length, memoryPairCount * 2);
    final counts = <String, int>{};
    for (final emoji in deck) {
      counts[emoji] = (counts[emoji] ?? 0) + 1;
    }
    expect(counts.length, memoryPairCount);
    expect(counts.values.every((n) => n == 2), isTrue);
  });
}
