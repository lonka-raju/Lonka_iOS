import '../../core/models/app_language.dart';
import 'progress_state.dart';

class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.emoji,
    required this.names,
    required this.earned,
  });

  final String id;
  final String emoji;

  /// [English, Telugu, Hindi]
  final List<String> names;
  final bool Function(ProgressState p) earned;

  String name(AppLang lang) => names[lang.index];
}

int _seenWithPrefix(ProgressState p, String prefix) =>
    p.seen.where((s) => s.startsWith(prefix)).length;

final badgeDefs = <BadgeDef>[
  BadgeDef(
    id: 'first_star',
    emoji: '🌟',
    names: const ['First star', 'మొదటి నక్షత్రం', 'पहला सितारा'],
    earned: (p) => p.stars >= 1,
  ),
  BadgeDef(
    id: 'stars_25',
    emoji: '🌠',
    names: const ['Star collector', 'నక్షత్రాల సేకరణ', 'सितारा संग्रह'],
    earned: (p) => p.stars >= 25,
  ),
  BadgeDef(
    id: 'stars_100',
    emoji: '🏅',
    names: const ['Super star', 'సూపర్ స్టార్', 'सुपर स्टार'],
    earned: (p) => p.stars >= 100,
  ),
  BadgeDef(
    id: 'stars_300',
    emoji: '👑',
    names: const ['Star champion', 'స్టార్ ఛాంపియన్', 'स्टार चैंपियन'],
    earned: (p) => p.stars >= 300,
  ),
  BadgeDef(
    id: 'goal_1',
    emoji: '🎯',
    names: const ['Daily goal', 'రోజువారీ లక్ష్యం', 'रोज़ का लक्ष्य'],
    earned: (p) => p.goalsCompleted >= 1,
  ),
  BadgeDef(
    id: 'streak_3',
    emoji: '🔥',
    names: const ['3 day streak', '3 రోజుల వరుస', '3 दिन लगातार'],
    earned: (p) => p.bestStreak >= 3,
  ),
  BadgeDef(
    id: 'streak_7',
    emoji: '🚀',
    names: const ['Week streak', 'వారం వరుస', 'पूरा हफ़्ता'],
    earned: (p) => p.bestStreak >= 7,
  ),
  BadgeDef(
    id: 'quiz_1',
    emoji: '🧩',
    names: const ['Quiz kid', 'క్విజ్ పిల్లవాడు', 'क्विज़ किड'],
    earned: (p) => p.quizzesDone >= 1,
  ),
  BadgeDef(
    id: 'quiz_5',
    emoji: '🎓',
    names: const ['Quiz master', 'క్విజ్ మాస్టర్', 'क्विज़ मास्टर'],
    earned: (p) => p.quizzesDone >= 5,
  ),
  BadgeDef(
    id: 'abc',
    emoji: '🔤',
    names: const ['ABC explorer', 'ABC అన్వేషకుడు', 'ABC खोजी'],
    earned: (p) => _seenWithPrefix(p, 'en:') >= 20,
  ),
  BadgeDef(
    id: 'telugu',
    emoji: '🪔',
    names: const ['Telugu star', 'తెలుగు తార', 'तेलुगु सितारा'],
    earned: (p) => _seenWithPrefix(p, 'te:') >= 15,
  ),
  BadgeDef(
    id: 'hindi',
    emoji: '🪁',
    names: const ['Hindi star', 'హిందీ తార', 'हिन्दी सितारा'],
    earned: (p) => _seenWithPrefix(p, 'hi:') >= 15,
  ),
  BadgeDef(
    id: 'numbers',
    emoji: '🔢',
    names: const ['Number ninja', 'సంఖ్యల వీరుడు', 'गिनती वीर'],
    earned: (p) => _seenWithPrefix(p, 'num:') >= 20,
  ),
  BadgeDef(
    id: 'rainbow',
    emoji: '🌈',
    names: const ['Rainbow', 'ఇంద్రధనుస్సు', 'इंद्रधनुष'],
    earned: (p) => _seenWithPrefix(p, 'color:') >= 8,
  ),
  BadgeDef(
    id: 'fruit_friend',
    emoji: '🍓',
    names: const ['Fruit friend', 'పండ్ల స్నేహితుడు', 'फल दोस्त'],
    earned: (p) => _seenWithPrefix(p, 'fruit:') >= 8,
  ),
  BadgeDef(
    id: 'veggie_hero',
    emoji: '🥕',
    names: const ['Veggie hero', 'కూరగాయల హీరో', 'सब्ज़ी हीरो'],
    earned: (p) => _seenWithPrefix(p, 'vegetable:') >= 8,
  ),
];

BadgeDef? badgeById(String id) {
  for (final b in badgeDefs) {
    if (b.id == id) return b;
  }
  return null;
}
