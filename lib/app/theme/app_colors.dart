import 'package:flutter/material.dart';

/// SceneEcho color palette tokens for Light (Warm Cream) and Dark (Cinematic) themes.
class AppColors {
  AppColors._();

  // Light Theme Palette
  static const Color warmCream = Color(0xFFFAF6F0);
  static const Color softBeige = Color(0xFFF1EAE0);
  static const Color offWhite = Color(0xFFFFFCF8);
  static const Color deepCharcoal = Color(0xFF1E2024);
  static const Color charcoalMuted = Color(0xFF5A5E66);
  static const Color deepTeal = Color(0xFF0F5C5C);
  static const Color tealLight = Color(0xFF1A7A7A);
  static const Color mutedGold = Color(0xFFC69749);
  static const Color lightBorder = Color(0xFFE5DDD0);

  // Dark Theme Palette
  static const Color darkBg = Color(0xFF121316);
  static const Color darkSurface = Color(0xFF1B1D22);
  static const Color darkSurfaceElevated = Color(0xFF24272E);
  static const Color softWhite = Color(0xFFF4F1EA);
  static const Color darkMutedText = Color(0xFFA7ABB5);
  static const Color darkTeal = Color(0xFF2A9393);
  static const Color darkGold = Color(0xFFDDB062);
  static const Color darkBorder = Color(0xFF2E323B);

  // Semantic Colors
  static const Color success = Color(0xFF2E7D5B);
  static const Color warning = Color(0xFFD48B29);
  static const Color error = Color(0xFFC44545);
  static const Color favoriteRose = Color(0xFFD14D61);

  // Collection Accent Gradients
  static const Map<String, List<Color>> collectionGradients = {
    'animated_movies': [Color(0xFF0F5C5C), Color(0xFF1F7E72)],
    'tamil_cinema': [Color(0xFF8C4A1F), Color(0xFFC69749)],
    'hollywood': [Color(0xFF1E2B3C), Color(0xFF3E5673)],
    'cartoons': [Color(0xFF285E6B), Color(0xFF42919C)],
    'anime': [Color(0xFF3A2449), Color(0xFF7D4C7E)],
  };
}
