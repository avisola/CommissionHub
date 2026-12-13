import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Trust Blue Palette
  static const Color primaryBlue = Color(0xFF5B4BDB);
  static const Color primaryBlueDark = Color(0xFF3F32A8);
  static const Color blueLight = Color(0xFFEEEAFE);
  static const Color blueBorder = Color(0xFFD8D0FF);

  // Surface & Neutrals
  static const Color backgroundLight = Color(0xFFF8F6FF);
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF222238);
  static const Color textMedium = Color(0xFF716F82);
  static const Color textMuted = Color(0xFF9A98A8);
  static const Color textLight = Color(0xFF9A98A8);
  static const Color borderSubtle = Color(0xFFE7E3ED);

  // Verification & Status Badges
  static const Color photoVerifiedBlue = Color(0xFF5B4BDB);
  static const Color verifiedBlue = Color(0xFF5B4BDB);
  static const Color blueSurface = Color(0xFFEEEAFE);
  static const Color campusVerifiedGreen = Color(0xFF138A6A);
  static const Color escrowGreen = Color(0xFF138A6A);
  static const Color campusBadgeBg = Color(0xFFE5F5EF);
  static const Color escrowGreenBg = Color(0xFFE5F5EF);
  static const Color escrowVaultGold = Color(0xFFFFAD42);
  static const Color escrowVaultBg = Color(0xFFFFF1D9);
  static const Color coral = Color(0xFFFF765D);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        surface: cardBg,
      ),
      scaffoldBackgroundColor: backgroundLight,
      fontFamily: 'Roboto',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundLight,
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
