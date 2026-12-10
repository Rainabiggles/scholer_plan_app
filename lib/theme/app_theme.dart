import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFFAF7F2);
  static const Color primaryCoral = Color(0xFFFF6B61);
  static const Color lightCoral = Color(0xFFFFEAE6);
  static const Color accentBlue = Color(0xFF53A2FF);
  static const Color accentPurple = Color(0xFF907AD6);
  static const Color accentTeal = Color(0xFF4ECDC4);
  static const Color accentYellow = Color(0xFFFFB703);
  static const Color darkText = Color(0xFF2D3142);
  static const Color subtitleText = Color(0xFF818896);

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: background,
      primaryColor: primaryCoral,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryCoral,
        primary: primaryCoral,
        secondary: accentBlue,
        background: background,
      ),
      useMaterial3: true,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
    );
  }
}
