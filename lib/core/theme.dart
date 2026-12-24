import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryRed = Color(0xFFD81921);
  static const Color darkRed = Color(0xFFB51218);
  static const Color blushPink = Color(0xFFFDECEC);
  static const Color blushBorder = Color(0xFFF5D5D5);
  static const Color creamSurface = Color(0xFFF3E7E3);
  static const Color iceBlue = Color(0xFFE6EFF9);
  static const Color textDark = Color(0xFF222222);
  static const Color textMuted = Color(0xFF666666);
  static const Color borderGray = Color(0xFFE5E5E5);
  static const Color footerGray = Color(0xFFF5F5F5);
  static const Color goodGreen = Color(0xFF1B8A4B);
  static const Color goodBg = Color(0xFFEAF7EF);
  static const Color badOrange = Color(0xFFC94A1E);
  static const Color badBg = Color(0xFFFDF0EB);
  static const Color goldAccent = Color(0xFFC88A1E);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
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
        indicatorColor: blushPink,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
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
