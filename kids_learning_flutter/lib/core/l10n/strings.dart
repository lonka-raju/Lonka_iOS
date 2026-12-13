import '../models/app_language.dart';

/// Localized UI labels. Each entry is [English, Telugu, Hindi].
const Map<String, List<String>> _labels = {
  'appTitle': ['Learn & Play', 'నేర్చుకో ఆడుకో', 'सीखो और खेलो'],
  'hello': ['Hello, friend!', 'హలో మిత్రమా!', 'नमस्ते दोस्त!'],
  'tapToLearn': ['Tap a card to start!', 'మొదలుపెట్టడానికి నొక్కండి!', 'शुरू करने के लिए छुओ!'],
  'abcEnglish': ['English ABC', 'ఇంగ్లీష్ ABC', 'अंग्रेज़ी ABC'],
  'telugu': ['Telugu', 'తెలుగు', 'तेलुगु'],
  'hindi': ['Hindi', 'హిందీ', 'हिन्दी'],
  'numbers': ['Numbers', 'సంఖ్యలు', 'गिनती'],
  'colors': ['Colors', 'రంగులు', 'रंग'],
  'fruits': ['Fruits', 'పండ్లు', 'फल'],
  'vegetables': ['Vegetables', 'కూరగాయలు', 'सब्ज़ियाँ'],
  'games': ['Games', 'ఆటలు', 'खेल'],
  'draw': ['Draw', 'గీయడం', 'चित्र'],
  'drawTitle': ['Paint and draw', 'పెయింట్ చేయండి', 'पेंट और चित्र'],
  'brush': ['Brush', 'బ్రష్', 'ब्रश'],
  'stamps': ['Stamps', 'స్టాంపులు', 'स्टैम्प'],
  'eraser': ['Eraser', 'రబ్బరు', 'रबड़'],
  'undo': ['Undo', 'వెనక్కి', 'वापस'],
  'clear': ['Clear', 'చెరిపేయి', 'मिटाओ'],
  'clearAsk': ['Erase the whole picture?', 'బొమ్మంతా చెరిపేయాలా?', 'पूरी तस्वीर मिटा दें?'],
  'erase': ['Erase', 'చెరిపేయి', 'मिटा दो'],
  'iq': ['IQ games', 'తెలివి ఆటలు', 'बुद्धि के खेल'],
  'iqTitle': ['Think and play', 'ఆలోచించి ఆడు', 'सोचो और खेलो'],
  'memory': ['Memory', 'జ్ఞాపకం', 'याददाश्त'],
  'pattern': ['What next?', 'తర్వాత ఏది?', 'आगे क्या?'],
  'oddOne': ['Odd one out', 'వేరే ఏది?', 'अलग कौन?'],
  'memoryHint': ['Find the matching pairs!', 'జతలను కనుక్కోండి!', 'एक जैसी जोड़ी ढूँढो!'],
  'patternHint': ['What comes next?', 'తర్వాత వచ్చేది ఏది?', 'आगे क्या आएगा?'],
  'oddHint': ['Tap the one that is different!', 'వేరుగా ఉన్నదాన్ని నొక్కండి!', 'जो अलग है उसे छुओ!'],
  'stickers': ['Stickers', 'స్టిక్కర్లు', 'स्टिकर'],
  'settings': ['Settings', 'సెట్టింగ్‌లు', 'सेटिंग्स'],
  'stars': ['Stars', 'నక్షత్రాలు', 'सितारे'],
  'streak': ['Day streak', 'రోజుల వరుస', 'लगातार दिन'],
  'days': ['days', 'రోజులు', 'दिन'],
  'dailyGoal': ['Learn 10 things today', 'ఈ రోజు 10 నేర్చుకోండి', 'आज 10 चीज़ें सीखो'],
  'goalDone': ['Goal done! Great job!', 'లక్ష్యం పూర్తి! బాగా చేశారు!', 'लक्ष्य पूरा! शाबाश!'],
  'vowels': ['Vowels', 'అచ్చులు', 'स्वर'],
  'consonants': ['Consonants', 'హల్లులు', 'व्यंजन'],
  'capital': ['Capital', 'పెద్ద అక్షరం', 'बड़ा अक्षर'],
  'small': ['Small', 'చిన్న అక్షరం', 'छोटा अक्षर'],
  'language': ['Language', 'భాష', 'भाषा'],
  'theme': ['Theme', 'థీమ్', 'थीम'],
  'themeSystem': ['Auto', 'ఆటో', 'ऑटो'],
  'themeLight': ['Light', 'లైట్', 'हल्का'],
  'themeDark': ['Dark', 'డార్క్', 'गहरा'],
  'voice': ['Voice', 'వాయిస్', 'आवाज़'],
  'voiceOn': ['Speak out loud', 'గట్టిగా చదవండి', 'बोलकर बताओ'],
  'speechSpeed': ['Speech speed', 'మాట్లాడే వేగం', 'बोलने की गति'],
  'speechPitch': ['Voice pitch', 'గొంతు స్థాయి', 'आवाज़ की पिच'],
  'slow': ['Slow', 'నెమ్మది', 'धीमा'],
  'fast': ['Fast', 'వేగం', 'तेज़'],
  'testVoice': ['Test voice', 'వాయిస్ పరీక్ష', 'आवाज़ जाँचो'],
  'testPhrase': ['Hello! Let us learn together.', 'హలో! కలిసి నేర్చుకుందాం.', 'नमस्ते! चलो साथ सीखें।'],
  'soundEffects': ['Sound effects', 'శబ్ద ప్రభావాలు', 'ध्वनि प्रभाव'],
  'reduceMotion': ['Reduce motion', 'కదలికలు తగ్గించు', 'कम हलचल'],
  'parentGate': ['Ask a grown-up before Settings', 'సెట్టింగ్‌ల ముందు పెద్దలను అడుగు', 'सेटिंग्स से पहले बड़ों से पूछो'],
  'parentGateTitle': ['Grown-ups only', 'పెద్దలకు మాత్రమే', 'सिर्फ़ बड़ों के लिए'],
  'parentGateAsk': ['What is %a + %b ?', '%a + %b ఎంత?', '%a + %b कितना होता है?'],
  'tryAgain': ['Try again!', 'మళ్ళీ ప్రయత్నించు!', 'फिर से कोशिश करो!'],
  'cancel': ['Cancel', 'రద్దు', 'रद्द करो'],
  'close': ['Close', 'మూసివేయి', 'बंद करो'],
  'about': ['No ads. No tracking. Everything stays on this device.', 'ప్రకటనలు లేవు. ట్రాకింగ్ లేదు. అన్నీ ఈ పరికరంలోనే ఉంటాయి.', 'कोई विज्ञापन नहीं। कोई ट्रैकिंग नहीं। सब कुछ इसी डिवाइस पर रहता है।'],
  'voiceMissing': [
    'This device needs the %lang voice. Ask a grown-up to install it in the device Text-to-speech settings.',
    'ఈ పరికరంలో %lang వాయిస్ లేదు. పెద్దలను టెక్స్ట్-టు-స్పీచ్ సెట్టింగ్స్‌లో ఇన్‌స్టాల్ చేయమని అడగండి.',
    'इस डिवाइस में %lang आवाज़ नहीं है। किसी बड़े से टेक्स्ट-टू-स्पीच सेटिंग्स में इंस्टॉल करवाओ।',
  ],
  'gamesTitle': ['Fun games', 'సరదా ఆటలు', 'मज़ेदार खेल'],
  'findLetterEn': ['Find the letter', 'అక్షరం కనుక్కో', 'अक्षर ढूँढो'],
  'findLetterTe': ['Telugu letters', 'తెలుగు అక్షరాలు', 'तेलुगु अक्षर'],
  'findLetterHi': ['Hindi letters', 'హిందీ అక్షరాలు', 'हिन्दी अक्षर'],
  'whichNumber': ['Which number?', 'ఏ సంఖ్య?', 'कौन सी संख्या?'],
  'whichColor': ['Which color?', 'ఏ రంగు?', 'कौन सा रंग?'],
  'whichFruit': ['Which fruit?', 'ఏ పండు?', 'कौन सा फल?'],
  'whichVeg': ['Which vegetable?', 'ఏ కూరగాయ?', 'कौन सी सब्ज़ी?'],
  'yesGreat': ['Yes! Great job!', 'అవును! బాగా చేశారు!', 'हाँ! शाबाश!'],
  'hearAgain': ['Hear again', 'మళ్ళీ వినండి', 'फिर से सुनो'],
  'round': ['Round', 'రౌండ్', 'चरण'],
  'quizDone': ['You did it! Amazing!', 'మీరు చేశారు! అద్భుతం!', 'तुमने कर दिखाया! शानदार!'],
  'playAgain': ['Play again', 'మళ్ళీ ఆడు', 'फिर खेलो'],
  'home': ['Home', 'హోమ్', 'होम'],
  'newSticker': ['New sticker!', 'కొత్త స్టిక్కర్!', 'नया स्टिकर!'],
  'milestone': ['Wow! %n stars!', 'వావ్! %n నక్షత్రాలు!', 'वाह! %n सितारे!'],
  'stickersLocked': ['Keep playing to win more!', 'ఇంకా గెలవడానికి ఆడుతూ ఉండండి!', 'और जीतने के लिए खेलते रहो!'],
  'sticker': ['Sticker', 'స్టిక్కర్', 'स्टिकर'],
};

class L10n {
  const L10n(this.lang);

  final AppLang lang;

  String t(String key) {
    final entry = _labels[key];
    if (entry == null) return key;
    return entry[lang.index];
  }

  String format(String key, Map<String, String> args) {
    var text = t(key);
    args.forEach((k, v) => text = text.replaceAll('%$k', v));
    return text;
  }

  static bool hasKey(String key) => _labels.containsKey(key);
  static Iterable<String> get keys => _labels.keys;
  static List<String>? entry(String key) => _labels[key];
}
