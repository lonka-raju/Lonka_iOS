import 'package:flutter/foundation.dart' show kIsWeb;

import '../ui.dart';

/// Bright, playful palette. Card colours are tuned per brightness so they stay
/// vivid in dark mode without glaring.
class Palette {
  const Palette._();

  static const sunny = Color(0xFFFFC21A);
  static const coral = Color(0xFFFF6B6B);
  static const grape = Color(0xFF8E6CFF);
  static const sky = Color(0xFF2EA8FF);
  static const mint = Color(0xFF2FCB8E);
  static const tangerine = Color(0xFFFF9A3D);
  static const bubblegum = Color(0xFFFF5FA8);
  static const lime = Color(0xFF8BD33F);

  static const tileColors = <Color>[
    coral, sky, mint, tangerine, grape, bubblegum, lime, sunny,
  ];

  static Color tile(int index, Brightness b) {
    final base = tileColors[index % tileColors.length];
    if (b == Brightness.dark) {
      return Color.lerp(base, const Color(0xFF1B1740), 0.18)!;
    }
    return base;
  }

  static List<Color> backdrop(Brightness b) => b == Brightness.dark
      ? const [Color(0xFF1B1740), Color(0xFF2A1F5C), Color(0xFF14304F)]
      : const [Color(0xFFE6F6FF), Color(0xFFFFF1F8), Color(0xFFFFF7DB)];
}

const _scriptFallback = <String>['NotoSansTelugu', 'NotoSansDevanagari'];

/// Web builds ship a subset emoji font so pictures render the same everywhere
/// without fetching a font from the internet. Mobile uses system emoji.
const emojiFontFamily = kIsWeb ? 'KidsEmoji' : null;

TextStyle emojiStyle(double size) => TextStyle(
      fontSize: size,
      fontFamily: emojiFontFamily,
      height: 1.1,
    );

/// Fredoka is a variable font: set the weight axis explicitly so every
/// platform renders the same boldness.
TextStyle funStyle({
  double size = 20,
  int weight = 600,
  Color? color,
  double? height,
}) =>
    TextStyle(
      fontFamily: 'Fredoka',
      fontFamilyFallback: _scriptFallback,
      fontSize: size,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: color,
      height: height,
    );

/// Big letters in Telugu / Devanagari need their own families.
TextStyle scriptStyle(
  String family, {
  double size = 40,
  int weight = 600,
  Color? color,
}) =>
    TextStyle(
      fontFamily: family,
      fontFamilyFallback: const ['Fredoka'],
      fontSize: size,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: color,
      height: 1.25,
    );

class AppTheme {
  const AppTheme._();

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: Palette.grape,
      brightness: brightness,
      primary: dark ? const Color(0xFFB9A4FF) : Palette.grape,
      secondary: Palette.sunny,
      tertiary: Palette.mint,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Fredoka',
      fontFamilyFallback: _scriptFallback,
      scaffoldBackgroundColor: Colors.transparent,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Fredoka',
        fontFamilyFallback: _scriptFallback,
        bodyColor: dark ? const Color(0xFFF4F0FF) : const Color(0xFF2B2250),
        displayColor: dark ? const Color(0xFFF4F0FF) : const Color(0xFF2B2250),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: funStyle(
          size: 26,
          weight: 700,
          color: dark ? const Color(0xFFF4F0FF) : const Color(0xFF2B2250),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentTextStyle: funStyle(size: 17, weight: 500),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    );
  }
}
