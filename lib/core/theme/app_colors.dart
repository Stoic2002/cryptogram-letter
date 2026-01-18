import 'package:flutter/material.dart';

/// App color palette for Cryptogram Letter game
/// Using a soft, modern color scheme
class AppColors {
  AppColors._();

  // Primary colors - Soft teal/mint theme
  static const Color primary = Color(0xFF26A69A);
  static const Color primaryLight = Color(0xFF80CBC4);
  static const Color primaryDark = Color(0xFF00897B);

  // Background colors
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFAFAFA);

  // Text colors
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textHint = Color(0xFFB2BEC3);

  // Game-specific colors
  static const Color correct = Color(0xFF00C853);
  static const Color incorrect = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFB300);

  // Heart/lives color
  static const Color heart = Color(0xFFE53935);
  static const Color heartEmpty = Color(0xFFFFCDD2);

  // Keyboard colors
  static const Color keyboardKey = Color(0xFFECEFF1);
  static const Color keyboardKeyPressed = Color(0xFF26A69A);
  static const Color keyboardKeyDisabled = Color(0xFFCFD8DC);

  // Cell colors (game board)
  static const Color cellEmpty = Color(0xFFE8EAF6);
  static const Color cellFilled = Color(0xFF26A69A);
  static const Color cellSelected = Color(0xFF7E57C2);
  static const Color cellNumber = Color(0xFF5C6BC0);
}

/// App spacing constants
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// App border radius constants
class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 100.0;
}
