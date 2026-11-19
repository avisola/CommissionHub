import 'package:flutter/material.dart';

class AppTheme {
  // Trust Blue Palette
  static const Color primaryBlue = Color(0xFF1877F2); // Facebook / Modern Trust Blue
  static const Color primaryBlueDark = Color(0xFF0D53FC);
  static const Color blueLight = Color(0xFFE7F3FF);
  static const Color blueBorder = Color(0xFFBFDBFE);

  // Surface & Neutrals
  static const Color backgroundLight = Color(0xFFF0F2F5); // Clean FB-style light grey
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF050505);
  static const Color textMedium = Color(0xFF65676B);
  static const Color textMuted = Color(0xFF8A8D91);
  static const Color textLight = Color(0xFF8A8D91);
  static const Color borderSubtle = Color(0xFFCED0D4);

  // Verification & Status Badges
  static const Color photoVerifiedBlue = Color(0xFF1877F2);
  static const Color verifiedBlue = Color(0xFF1877F2);
  static const Color blueSurface = Color(0xFFE7F3FF);
  static const Color campusVerifiedGreen = Color(0xFF10B981);
  static const Color escrowGreen = Color(0xFF10B981);
  static const Color campusBadgeBg = Color(0xFFECFDF5);
  static const Color escrowGreenBg = Color(0xFFECFDF5);
  static const Color escrowVaultGold = Color(0xFFF59E0B);
  static const Color escrowVaultBg = Color(0xFFFEF3C7);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: cardBg,
      ),
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textDark),
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
