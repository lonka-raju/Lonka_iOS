import '../core/models/app_language.dart';

enum LetterGroup { vowel, consonant }

/// A Telugu or Hindi letter with an optional example word and picture.
class ScriptLetter {
  const ScriptLetter(this.glyph, this.group, [this.word, this.emoji]);

  final String glyph;
  final LetterGroup group;
  final String? word;
  final String? emoji;

  String sentence(AppLang lang) {
    final w = word;
    if (w == null) return glyph;
    switch (lang) {
      case AppLang.te:
        return '$glyph. $glyph అంటే $w';
      case AppLang.hi:
        return '$glyph. $glyph से $w';
      case AppLang.en:
        return '$glyph for $w';
    }
  }
}

const _v = LetterGroup.vowel;
const _c = LetterGroup.consonant;

const teluguAlphabet = <ScriptLetter>[
  ScriptLetter('అ', _v, 'అమ్మ', '👩'),
  ScriptLetter('ఆ', _v, 'ఆవు', '🐄'),
  ScriptLetter('ఇ', _v, 'ఇల్లు', '🏠'),
  ScriptLetter('ఈ', _v, 'ఈగ', '🪰'),
  ScriptLetter('ఉ', _v, 'ఉడుత', '🐿️'),
  ScriptLetter('ఊ', _v, 'ఊయల', '🎠'),
  ScriptLetter('ఋ', _v, 'ఋషి', '🧘'),
  ScriptLetter('ౠ', _v),
  ScriptLetter('ఎ', _v, 'ఎలుక', '🐭'),
  ScriptLetter('ఏ', _v, 'ఏనుగు', '🐘'),
  ScriptLetter('ఐ', _v, 'ఐదు', '5️⃣'),
  ScriptLetter('ఒ', _v, 'ఒంటె', '🐪'),
  ScriptLetter('ఓ', _v, 'ఓడ', '🚢'),
  ScriptLetter('ఔ', _v, 'ఔషధం', '💊'),
  ScriptLetter('అం', _v, 'అంగడి', '🏪'),
  ScriptLetter('అః', _v),
  ScriptLetter('క', _c, 'కలం', '🖊️'),
  ScriptLetter('ఖ', _c, 'ఖడ్గం', '🗡️'),
  ScriptLetter('గ', _c, 'గడియారం', '⏰'),
  ScriptLetter('ఘ', _c, 'ఘటం', '🏺'),
  ScriptLetter('ఙ', _c),
  ScriptLetter('చ', _c, 'చేప', '🐟'),
  ScriptLetter('ఛ', _c, 'ఛత్రం', '☂️'),
  ScriptLetter('జ', _c, 'జెండా', '🚩'),
  ScriptLetter('ఝ', _c),
  ScriptLetter('ఞ', _c),
  ScriptLetter('ట', _c, 'టమాటా', '🍅'),
  ScriptLetter('ఠ', _c),
  ScriptLetter('డ', _c, 'డప్పు', '🥁'),
  ScriptLetter('ఢ', _c),
  ScriptLetter('ణ', _c),
  ScriptLetter('త', _c, 'తాబేలు', '🐢'),
  ScriptLetter('థ', _c),
  ScriptLetter('ద', _c, 'దీపం', '🪔'),
  ScriptLetter('ధ', _c, 'ధనుస్సు', '🏹'),
  ScriptLetter('న', _c, 'నక్క', '🦊'),
  ScriptLetter('ప', _c, 'పక్షి', '🐦'),
  ScriptLetter('ఫ', _c, 'ఫలం', '🍎'),
  ScriptLetter('బ', _c, 'బంతి', '⚽'),
  ScriptLetter('భ', _c, 'భవనం', '🏢'),
  ScriptLetter('మ', _c, 'మామిడి', '🥭'),
  ScriptLetter('య', _c, 'యంత్రం', '⚙️'),
  ScriptLetter('ర', _c, 'రైలు', '🚆'),
  ScriptLetter('ల', _c, 'లారీ', '🚚'),
  ScriptLetter('వ', _c, 'వల', '🥅'),
  ScriptLetter('శ', _c, 'శంఖం', '🐚'),
  ScriptLetter('ష', _c),
  ScriptLetter('స', _c, 'సింహం', '🦁'),
  ScriptLetter('హ', _c, 'హంస', '🦢'),
  ScriptLetter('ళ', _c),
  ScriptLetter('క్ష', _c),
  ScriptLetter('ఱ', _c),
];

const hindiAlphabet = <ScriptLetter>[
  ScriptLetter('अ', _v, 'अजगर', '🐍'),
  ScriptLetter('आ', _v, 'आम', '🥭'),
  ScriptLetter('इ', _v, 'इमारत', '🏢'),
  ScriptLetter('ई', _v, 'ईंट', '🧱'),
  ScriptLetter('उ', _v, 'उल्लू', '🦉'),
  ScriptLetter('ऊ', _v, 'ऊँट', '🐪'),
  ScriptLetter('ऋ', _v, 'ऋषि', '🧘'),
  ScriptLetter('ए', _v, 'एक', '1️⃣'),
  ScriptLetter('ऐ', _v, 'ऐनक', '👓'),
  ScriptLetter('ओ', _v, 'ओस', '💧'),
  ScriptLetter('औ', _v, 'औरत', '👩'),
  ScriptLetter('अं', _v, 'अंगूर', '🍇'),
  ScriptLetter('अः', _v),
  ScriptLetter('क', _c, 'कबूतर', '🕊️'),
  ScriptLetter('ख', _c, 'खरगोश', '🐰'),
  ScriptLetter('ग', _c, 'गाय', '🐄'),
  ScriptLetter('घ', _c, 'घड़ी', '⏰'),
  ScriptLetter('ङ', _c),
  ScriptLetter('च', _c, 'चम्मच', '🥄'),
  ScriptLetter('छ', _c, 'छतरी', '☂️'),
  ScriptLetter('ज', _c, 'जहाज़', '🚢'),
  ScriptLetter('झ', _c, 'झंडा', '🚩'),
  ScriptLetter('ञ', _c),
  ScriptLetter('ट', _c, 'टमाटर', '🍅'),
  ScriptLetter('ठ', _c),
  ScriptLetter('ड', _c, 'डाक', '📮'),
  ScriptLetter('ढ', _c, 'ढोल', '🥁'),
  ScriptLetter('ण', _c),
  ScriptLetter('त', _c, 'तरबूज़', '🍉'),
  ScriptLetter('थ', _c, 'थाली', '🍽️'),
  ScriptLetter('द', _c, 'दरवाज़ा', '🚪'),
  ScriptLetter('ध', _c, 'धनुष', '🏹'),
  ScriptLetter('न', _c, 'नल', '🚰'),
  ScriptLetter('प', _c, 'पतंग', '🪁'),
  ScriptLetter('फ', _c, 'फूल', '🌸'),
  ScriptLetter('ब', _c, 'बतख', '🦆'),
  ScriptLetter('भ', _c, 'भालू', '🐻'),
  ScriptLetter('म', _c, 'मछली', '🐟'),
  ScriptLetter('य', _c),
  ScriptLetter('र', _c, 'रेल', '🚆'),
  ScriptLetter('ल', _c, 'लहसुन', '🧄'),
  ScriptLetter('व', _c, 'वायुयान', '✈️'),
  ScriptLetter('श', _c, 'शेर', '🦁'),
  ScriptLetter('ष', _c),
  ScriptLetter('स', _c, 'सेब', '🍎'),
  ScriptLetter('ह', _c, 'हाथी', '🐘'),
  ScriptLetter('क्ष', _c),
  ScriptLetter('त्र', _c, 'त्रिशूल', '🔱'),
  ScriptLetter('ज्ञ', _c),
];

List<ScriptLetter> scriptAlphabet(AppLang lang) =>
    lang == AppLang.te ? teluguAlphabet : hindiAlphabet;
