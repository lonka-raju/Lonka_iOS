import '../models/app_language.dart';

const _ones = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight',
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen', //
];

const _tens = [
  '', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty',
  'ninety', //
];

const _scales = ['', 'thousand', 'million', 'billion'];

/// English words for [n], e.g. 25 -> "twenty five", 101 -> "one hundred one".
/// Supports 0 to 999,999,999,999 and negatives.
String numberToEnglishWords(int n) {
  if (n < 0) return 'minus ${numberToEnglishWords(-n)}';
  if (n < 20) return _ones[n];
  if (n < 100) {
    final unit = n % 10;
    return unit == 0 ? _tens[n ~/ 10] : '${_tens[n ~/ 10]} ${_ones[unit]}';
  }
  if (n < 1000) {
    final rest = n % 100;
    final head = '${_ones[n ~/ 100]} hundred';
    return rest == 0 ? head : '$head ${numberToEnglishWords(rest)}';
  }
  var scaleIndex = 0;
  var rest = n;
  final parts = <String>[];
  while (rest > 0) {
    final chunk = rest % 1000;
    if (chunk != 0) {
      final words = numberToEnglishWords(chunk);
      final scale = _scales[scaleIndex];
      parts.insert(0, scale.isEmpty ? words : '$words $scale');
    }
    rest ~/= 1000;
    scaleIndex++;
  }
  return parts.join(' ');
}

const _teUnits = [
  'సున్నా', 'ఒకటి', 'రెండు', 'మూడు', 'నాలుగు', 'ఐదు', 'ఆరు', 'ఏడు',
  'ఎనిమిది', 'తొమ్మిది', 'పది', 'పదకొండు', 'పన్నెండు', 'పదమూడు',
  'పద్నాలుగు', 'పదిహేను', 'పదహారు', 'పదిహేడు', 'పద్దెనిమిది', 'పంతొమ్మిది',
];

const _teTens = [
  '', '', 'ఇరవై', 'ముప్పై', 'నలభై', 'యాభై', 'అరవై', 'డెబ్బై', 'ఎనభై',
  'తొంభై', //
];

/// Telugu number words for 0..100.
String numberToTeluguWords(int n) {
  assert(n >= 0 && n <= 100, 'Telugu words are provided for 0..100');
  if (n < 20) return _teUnits[n];
  if (n == 100) return 'వంద';
  final unit = n % 10;
  return unit == 0 ? _teTens[n ~/ 10] : '${_teTens[n ~/ 10]} ${_teUnits[unit]}';
}

const _hiWords = [
  'शून्य', 'एक', 'दो', 'तीन', 'चार', 'पाँच', 'छह', 'सात', 'आठ', 'नौ', 'दस',
  'ग्यारह', 'बारह', 'तेरह', 'चौदह', 'पंद्रह', 'सोलह', 'सत्रह', 'अठारह',
  'उन्नीस', 'बीस', 'इक्कीस', 'बाईस', 'तेईस', 'चौबीस', 'पच्चीस', 'छब्बीस',
  'सत्ताईस', 'अट्ठाईस', 'उनतीस', 'तीस', 'इकतीस', 'बत्तीस', 'तैंतीस',
  'चौंतीस', 'पैंतीस', 'छत्तीस', 'सैंतीस', 'अड़तीस', 'उनतालीस', 'चालीस',
  'इकतालीस', 'बयालीस', 'तैंतालीस', 'चौवालीस', 'पैंतालीस', 'छियालीस',
  'सैंतालीस', 'अड़तालीस', 'उनचास', 'पचास', 'इक्यावन', 'बावन', 'तिरेपन',
  'चौवन', 'पचपन', 'छप्पन', 'सत्तावन', 'अट्ठावन', 'उनसठ', 'साठ', 'इकसठ',
  'बासठ', 'तिरेसठ', 'चौंसठ', 'पैंसठ', 'छियासठ', 'सड़सठ', 'अड़सठ', 'उनहत्तर',
  'सत्तर', 'इकहत्तर', 'बहत्तर', 'तिहत्तर', 'चौहत्तर', 'पचहत्तर', 'छिहत्तर',
  'सतहत्तर', 'अठहत्तर', 'उन्यासी', 'अस्सी', 'इक्यासी', 'बयासी', 'तिरासी',
  'चौरासी', 'पचासी', 'छियासी', 'सत्तासी', 'अट्ठासी', 'नवासी', 'नब्बे',
  'इक्यानवे', 'बानवे', 'तिरानवे', 'चौरानवे', 'पचानवे', 'छियानवे',
  'सत्तानवे', 'अट्ठानवे', 'निन्यानवे', 'सौ', //
];

/// Hindi number words for 0..100.
String numberToHindiWords(int n) {
  assert(n >= 0 && n <= 100, 'Hindi words are provided for 0..100');
  return _hiWords[n];
}

/// Number word in the requested language. Telugu and Hindi cover 0..100;
/// outside that range they fall back to English.
String numberWords(int n, AppLang lang) {
  if (n < 0 || n > 100) return numberToEnglishWords(n);
  switch (lang) {
    case AppLang.en:
      return numberToEnglishWords(n);
    case AppLang.te:
      return numberToTeluguWords(n);
    case AppLang.hi:
      return numberToHindiWords(n);
  }
}

/// Full sentence spoken when a number tile is tapped.
String numberSentence(int n, AppLang lang) {
  final words = numberWords(n, lang);
  switch (lang) {
    case AppLang.en:
      return 'It is $words';
    case AppLang.te:
      return 'ఇది $words';
    case AppLang.hi:
      return 'यह $words है';
  }
}
