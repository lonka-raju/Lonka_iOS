import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AirColors {
  static const bg = Color(0xFF100E0C);
  static const surface = Color(0xFF1C1916);
  static const surfaceHigh = Color(0xFF2A2520);
  static const ink = Color(0xFFF6F1E8);
  static const muted = Color(0xFFB7A99A);
  static const line = Color(0xFF3A332C);
  static const amber = Color(0xFFE7A04A);
  static const danger = Color(0xFFE07A5F);
}

TextStyle airDisplay({double size = 40}) {
  return GoogleFonts.fraunces(
    fontSize: size,
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.italic,
    height: 1.05,
    color: AirColors.ink,
  );
}

TextStyle airBody({
  double size = 15,
  FontWeight weight = FontWeight.w400,
  Color color = AirColors.ink,
}) {
  return GoogleFonts.outfit(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.3,
  );
}

ThemeData airTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AirColors.bg,
    colorScheme: const ColorScheme.dark(
      surface: AirColors.bg,
      primary: AirColors.amber,
      onPrimary: Color(0xFF1A1206),
      secondary: AirColors.amber,
      onSecondary: Color(0xFF1A1206),
      onSurface: AirColors.ink,
      error: AirColors.danger,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.outfitTextTheme(base.textTheme).apply(
      bodyColor: AirColors.ink,
      displayColor: AirColors.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AirColors.bg,
      foregroundColor: AirColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: airBody(size: 18, weight: FontWeight.w600),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AirColors.surfaceHigh,
      contentTextStyle: airBody(size: 14),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AirColors.surface,
      titleTextStyle: airBody(size: 18, weight: FontWeight.w600),
      contentTextStyle: airBody(size: 14, color: AirColors.muted),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AirColors.amber,
      inactiveTrackColor: AirColors.line,
      thumbColor: AirColors.amber,
      overlayColor: Color(0x33E7A04A),
      trackHeight: 3,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AirColors.amber,
      linearTrackColor: AirColors.line,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AirColors.surface,
      indicatorColor: AirColors.amber.withValues(alpha: 0.18),
      height: 64,
      labelTextStyle: WidgetStatePropertyAll(airBody(size: 12, color: AirColors.muted)),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? AirColors.amber : AirColors.muted);
      }),
    ),
    dividerColor: AirColors.line,
  );
}
