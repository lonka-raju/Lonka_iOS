import '../core/models/app_language.dart';

enum ThingKind { color, fruit, vegetable }

/// A colour, fruit or vegetable with its name in every supported language.
class Thing {
  const Thing({
    required this.id,
    required this.kind,
    required this.en,
    required this.te,
    required this.hi,
    this.emoji,
    this.colorValue,
    this.enIndefinite,
    this.plural = false,
  });

  final String id;
  final ThingKind kind;
  final String en;
  final String te;
  final String hi;
  final String? emoji;

  /// ARGB colour for swatches.
  final int? colorValue;

  /// English phrase with article, for example "an apple". Defaults to the name.
  final String? enIndefinite;
  final bool plural;

  String name(AppLang lang) {
    switch (lang) {
      case AppLang.en:
        return en;
      case AppLang.te:
        return te;
      case AppLang.hi:
        return hi;
    }
  }

  /// "This is an apple. Apple" and the Telugu / Hindi equivalents.
  String sentence(AppLang lang) {
    final n = name(lang);
    switch (lang) {
      case AppLang.en:
        final phrase = (enIndefinite ?? en).toLowerCase();
        final lead = plural ? 'These are' : 'This is';
        return '$lead $phrase. $en';
      case AppLang.te:
        return '${plural ? 'ఇవి' : 'ఇది'} $n. $n';
      case AppLang.hi:
        return '${plural ? 'ये' : 'यह'} $n ${plural ? 'हैं' : 'है'}। $n';
    }
  }
}

const colorThings = <Thing>[
  Thing(id: 'red', kind: ThingKind.color, en: 'Red', te: 'ఎరుపు', hi: 'लाल', colorValue: 0xFFE53935, enIndefinite: 'red'),
  Thing(id: 'blue', kind: ThingKind.color, en: 'Blue', te: 'నీలం', hi: 'नीला', colorValue: 0xFF1E88E5, enIndefinite: 'blue'),
  Thing(id: 'green', kind: ThingKind.color, en: 'Green', te: 'ఆకుపచ్చ', hi: 'हरा', colorValue: 0xFF43A047, enIndefinite: 'green'),
  Thing(id: 'yellow', kind: ThingKind.color, en: 'Yellow', te: 'పసుపు', hi: 'पीला', colorValue: 0xFFFDD835, enIndefinite: 'yellow'),
  Thing(id: 'orange', kind: ThingKind.color, en: 'Orange', te: 'నారింజ', hi: 'नारंगी', colorValue: 0xFFFB8C00, enIndefinite: 'orange'),
  Thing(id: 'purple', kind: ThingKind.color, en: 'Purple', te: 'ఊదా', hi: 'बैंगनी', colorValue: 0xFF8E24AA, enIndefinite: 'purple'),
  Thing(id: 'pink', kind: ThingKind.color, en: 'Pink', te: 'గులాబీ', hi: 'गुलाबी', colorValue: 0xFFF06292, enIndefinite: 'pink'),
  Thing(id: 'brown', kind: ThingKind.color, en: 'Brown', te: 'గోధుమ', hi: 'भूरा', colorValue: 0xFF6D4C41, enIndefinite: 'brown'),
  Thing(id: 'black', kind: ThingKind.color, en: 'Black', te: 'నలుపు', hi: 'काला', colorValue: 0xFF212121, enIndefinite: 'black'),
  Thing(id: 'white', kind: ThingKind.color, en: 'White', te: 'తెలుపు', hi: 'सफ़ेद', colorValue: 0xFFFAFAFA, enIndefinite: 'white'),
  Thing(id: 'grey', kind: ThingKind.color, en: 'Grey', te: 'బూడిద', hi: 'स्लेटी', colorValue: 0xFF9E9E9E, enIndefinite: 'grey'),
  Thing(id: 'sky', kind: ThingKind.color, en: 'Sky blue', te: 'ఆకాశ నీలం', hi: 'आसमानी', colorValue: 0xFF4FC3F7, enIndefinite: 'sky blue'),
];

const fruitThings = <Thing>[
  Thing(id: 'apple', kind: ThingKind.fruit, en: 'Apple', te: 'ఆపిల్', hi: 'सेब', emoji: '🍎', enIndefinite: 'an apple'),
  Thing(id: 'banana', kind: ThingKind.fruit, en: 'Banana', te: 'అరటిపండు', hi: 'केला', emoji: '🍌', enIndefinite: 'a banana'),
  Thing(id: 'mango', kind: ThingKind.fruit, en: 'Mango', te: 'మామిడిపండు', hi: 'आम', emoji: '🥭', enIndefinite: 'a mango'),
  Thing(id: 'orange_fruit', kind: ThingKind.fruit, en: 'Orange', te: 'నారింజ', hi: 'संतरा', emoji: '🍊', enIndefinite: 'an orange'),
  Thing(id: 'grapes', kind: ThingKind.fruit, en: 'Grapes', te: 'ద్రాక్ష', hi: 'अंगूर', emoji: '🍇', plural: true),
  Thing(id: 'watermelon', kind: ThingKind.fruit, en: 'Watermelon', te: 'పుచ్చకాయ', hi: 'तरबूज़', emoji: '🍉', enIndefinite: 'a watermelon'),
  Thing(id: 'pineapple', kind: ThingKind.fruit, en: 'Pineapple', te: 'అనాస పండు', hi: 'अनानास', emoji: '🍍', enIndefinite: 'a pineapple'),
  Thing(id: 'strawberry', kind: ThingKind.fruit, en: 'Strawberry', te: 'స్ట్రాబెర్రీ', hi: 'स्ट्रॉबेरी', emoji: '🍓', enIndefinite: 'a strawberry'),
  Thing(id: 'cherries', kind: ThingKind.fruit, en: 'Cherries', te: 'చెర్రీలు', hi: 'चेरी', emoji: '🍒', plural: true),
  Thing(id: 'pear', kind: ThingKind.fruit, en: 'Pear', te: 'బేరిపండు', hi: 'नाशपाती', emoji: '🍐', enIndefinite: 'a pear'),
  Thing(id: 'peach', kind: ThingKind.fruit, en: 'Peach', te: 'పీచ్ పండు', hi: 'आड़ू', emoji: '🍑', enIndefinite: 'a peach'),
  Thing(id: 'lemon', kind: ThingKind.fruit, en: 'Lemon', te: 'నిమ్మకాయ', hi: 'नींबू', emoji: '🍋', enIndefinite: 'a lemon'),
  Thing(id: 'coconut', kind: ThingKind.fruit, en: 'Coconut', te: 'కొబ్బరికాయ', hi: 'नारियल', emoji: '🥥', enIndefinite: 'a coconut'),
  Thing(id: 'kiwi', kind: ThingKind.fruit, en: 'Kiwi', te: 'కివి', hi: 'कीवी', emoji: '🥝', enIndefinite: 'a kiwi'),
];

const vegetableThings = <Thing>[
  Thing(id: 'carrot', kind: ThingKind.vegetable, en: 'Carrot', te: 'క్యారెట్', hi: 'गाजर', emoji: '🥕', enIndefinite: 'a carrot'),
  Thing(id: 'potato', kind: ThingKind.vegetable, en: 'Potato', te: 'బంగాళాదుంప', hi: 'आलू', emoji: '🥔', enIndefinite: 'a potato'),
  Thing(id: 'tomato', kind: ThingKind.vegetable, en: 'Tomato', te: 'టమాటా', hi: 'टमाटर', emoji: '🍅', enIndefinite: 'a tomato'),
  Thing(id: 'onion', kind: ThingKind.vegetable, en: 'Onion', te: 'ఉల్లిపాయ', hi: 'प्याज़', emoji: '🧅', enIndefinite: 'an onion'),
  Thing(id: 'garlic', kind: ThingKind.vegetable, en: 'Garlic', te: 'వెల్లుల్లి', hi: 'लहसुन', emoji: '🧄', enIndefinite: 'garlic'),
  Thing(id: 'corn', kind: ThingKind.vegetable, en: 'Corn', te: 'మొక్కజొన్న', hi: 'मक्का', emoji: '🌽', enIndefinite: 'corn'),
  Thing(id: 'broccoli', kind: ThingKind.vegetable, en: 'Broccoli', te: 'బ్రొకోలీ', hi: 'ब्रोकली', emoji: '🥦', enIndefinite: 'broccoli'),
  Thing(id: 'cucumber', kind: ThingKind.vegetable, en: 'Cucumber', te: 'దోసకాయ', hi: 'खीरा', emoji: '🥒', enIndefinite: 'a cucumber'),
  Thing(id: 'brinjal', kind: ThingKind.vegetable, en: 'Eggplant', te: 'వంకాయ', hi: 'बैंगन', emoji: '🍆', enIndefinite: 'an eggplant'),
  Thing(id: 'chili', kind: ThingKind.vegetable, en: 'Chili', te: 'మిరపకాయ', hi: 'मिर्च', emoji: '🌶️', enIndefinite: 'a chili'),
  Thing(id: 'capsicum', kind: ThingKind.vegetable, en: 'Bell pepper', te: 'క్యాప్సికమ్', hi: 'शिमला मिर्च', emoji: '🫑', enIndefinite: 'a bell pepper'),
  Thing(id: 'mushroom', kind: ThingKind.vegetable, en: 'Mushroom', te: 'పుట్టగొడుగు', hi: 'मशरूम', emoji: '🍄', enIndefinite: 'a mushroom'),
  Thing(id: 'sweet_potato', kind: ThingKind.vegetable, en: 'Sweet potato', te: 'చిలగడదుంప', hi: 'शकरकंद', emoji: '🍠', enIndefinite: 'a sweet potato'),
  Thing(id: 'peanut', kind: ThingKind.vegetable, en: 'Peanut', te: 'వేరుశనగ', hi: 'मूँगफली', emoji: '🥜', enIndefinite: 'a peanut'),
];

List<Thing> thingsOfKind(ThingKind kind) {
  switch (kind) {
    case ThingKind.color:
      return colorThings;
    case ThingKind.fruit:
      return fruitThings;
    case ThingKind.vegetable:
      return vegetableThings;
  }
}
