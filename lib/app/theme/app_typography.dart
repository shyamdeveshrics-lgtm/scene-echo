import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system supporting English and Tamil Unicode with clean fallbacks.
class AppTypography {
  AppTypography._();

  static const List<String> tamilFallbacks = [
    'Noto Sans Tamil',
    'Latha',
    'Vijaya',
    'Roboto',
    'sans-serif',
  ];

  static TextTheme buildTextTheme(Color primaryText, Color secondaryText) {
    final sansFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final serifFamily = GoogleFonts.cormorantGaramond().fontFamily;

    TextStyle sans(
      double size,
      FontWeight weight,
      Color color, {
      double height = 1.4,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: tamilFallbacks,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        letterSpacing: letterSpacing,
      );
    }

    TextStyle serif(
      double size,
      FontWeight weight,
      Color color, {
      double height = 1.25,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: tamilFallbacks,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      displayLarge: serif(34, FontWeight.w700, primaryText, height: 1.2, letterSpacing: -0.3),
      displayMedium: serif(28, FontWeight.w600, primaryText, height: 1.25),
      headlineMedium: sans(22, FontWeight.w700, primaryText, height: 1.28, letterSpacing: -0.2),
      titleLarge: sans(18, FontWeight.w700, primaryText, height: 1.3),
      titleMedium: sans(16, FontWeight.w600, primaryText, height: 1.35),
      bodyLarge: sans(16, FontWeight.w400, primaryText, height: 1.5),
      bodyMedium: sans(14, FontWeight.w400, secondaryText, height: 1.48),
      labelLarge: sans(14, FontWeight.w600, primaryText, letterSpacing: 0.2),
      labelSmall: sans(11, FontWeight.w600, secondaryText, letterSpacing: 0.4),
    );
  }

  /// Dedicated editorial quote typography with proper Tamil Unicode fallback.
  static TextStyle quoteStyle(
    BuildContext context, {
    double fontSize = 23,
    Color? color,
    bool isTamil = false,
  }) {
    final textColor = color ?? Theme.of(context).colorScheme.onSurface;
    if (isTamil) {
      return TextStyle(
        fontFamily: GoogleFonts.notoSansTamil().fontFamily,
        fontFamilyFallback: tamilFallbacks,
        fontSize: fontSize - 2,
        fontWeight: FontWeight.w600,
        height: 1.55,
        color: textColor,
      );
    }
    return TextStyle(
      fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
      fontFamilyFallback: tamilFallbacks,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.32,
      color: textColor,
      letterSpacing: 0.1,
    );
  }
}
