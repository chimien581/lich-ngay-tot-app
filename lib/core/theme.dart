import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryRed = Color(0xFFC8161D);
  static const Color darkRed = Color(0xFF9E0B10);
  static const Color blushPink = Color(0xFFFDECEC);
  static const Color blushBorder = Color(0xFFF2CFCF);
  static const Color creamSurface = Color(0xFFF6EDE8);
  static const Color iceBlue = Color(0xFFEAF2FC);
  static const Color textDark = Color(0xFF1E1E1E);
  static const Color textMuted = Color(0xFF636363);
  static const Color borderGray = Color(0xFFE6E1DC);
  static const Color footerGray = Color(0xFFF5F2EE);
  static const Color goodGreen = Color(0xFF1B8A4B);
  static const Color goodBg = Color(0xFFEAF7EF);
  static const Color badOrange = Color(0xFFC94A1E);
  static const Color badBg = Color(0xFFFDF0EB);
  static const Color goldAccent = Color(0xFFD49B2A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        secondary: goldAccent,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFFFFDF9),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderGray, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: borderGray,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 4,
        indicatorColor: blushPink,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: primaryRed,
            );
          }
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryRed, size: 23);
          }
          return const IconThemeData(color: textMuted, size: 22);
        }),
      ),
    );
  }
}
