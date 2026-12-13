import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/core/models/app_language.dart';
import 'package:kids_learning/core/utils/number_words.dart';

void main() {
  group('English number words', () {
    test('small numbers', () {
      expect(numberToEnglishWords(0), 'zero');
      expect(numberToEnglishWords(1), 'one');
      expect(numberToEnglishWords(10), 'ten');
      expect(numberToEnglishWords(13), 'thirteen');
      expect(numberToEnglishWords(19), 'nineteen');
    });

    test('tens and units', () {
      expect(numberToEnglishWords(20), 'twenty');
      expect(numberToEnglishWords(21), 'twenty one');
      expect(numberToEnglishWords(25), 'twenty five');
      expect(numberToEnglishWords(40), 'forty');
      expect(numberToEnglishWords(99), 'ninety nine');
    });

    test('hundreds and beyond', () {
      expect(numberToEnglishWords(100), 'one hundred');
      expect(numberToEnglishWords(101), 'one hundred one');
      expect(numberToEnglishWords(342), 'three hundred forty two');
      expect(numberToEnglishWords(1000), 'one thousand');
      expect(numberToEnglishWords(1234), 'one thousand two hundred thirty four');
      expect(numberToEnglishWords(1000000), 'one million');
      expect(numberToEnglishWords(-7), 'minus seven');
    });

    test('1..100 are clean single-spaced words', () {
      for (var n = 1; n <= 100; n++) {
        final w = numberToEnglishWords(n);
        expect(w, isNotEmpty);
        expect(w, w.trim());
        expect(w.contains('  '), isFalse, reason: '$n -> "$w"');
      }
    });
  });

  group('Telugu number words', () {
    test('known values', () {
      expect(numberToTeluguWords(1), 'ఒకటి');
      expect(numberToTeluguWords(10), 'పది');
      expect(numberToTeluguWords(20), 'ఇరవై');
      expect(numberToTeluguWords(25), 'ఇరవై ఐదు');
      expect(numberToTeluguWords(30), 'ముప్పై');
      expect(numberToTeluguWords(99), 'తొంభై తొమ్మిది');
      expect(numberToTeluguWords(100), 'వంద');
    });
  });

  group('Hindi number words', () {
    test('known values', () {
      expect(numberToHindiWords(1), 'एक');
      expect(numberToHindiWords(25), 'पच्चीस');
      expect(numberToHindiWords(50), 'पचास');
      expect(numberToHindiWords(99), 'निन्यानवे');
      expect(numberToHindiWords(100), 'सौ');
    });

    test('has an entry for every number 0..100', () {
      for (var n = 0; n <= 100; n++) {
        expect(numberToHindiWords(n), isNotEmpty);
      }
      expect(
        {for (var n = 0; n <= 100; n++) numberToHindiWords(n)}.length,
        101,
        reason: 'each Hindi word should be unique',
      );
    });
  });

  group('sentences', () {
    test('English', () {
      expect(numberSentence(1, AppLang.en), 'It is one');
      expect(numberSentence(25, AppLang.en), 'It is twenty five');
    });

    test('Telugu and Hindi', () {
      expect(numberSentence(25, AppLang.te), 'ఇది ఇరవై ఐదు');
      expect(numberSentence(25, AppLang.hi), 'यह पच्चीस है');
    });

    test('falls back to English outside 0..100 for te/hi', () {
      expect(numberWords(250, AppLang.te), 'two hundred fifty');
    });
  });
}
