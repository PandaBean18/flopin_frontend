import 'package:flutter/material.dart';

class BrutalistTheme {
  static const Color darkBg = Color(0xFF09090B);
  static const Color cardBg = Color(0xFF131316);
  static const Color borderColor = Color(0xFF242427);
  
  static const Color accentRed = Color(0xFFEE4444);
  static const Color accentYellow = Color(0xFFFFD60A);
  static const Color accentGreen = Color(0xFF30D158);
  
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93);

  static ThemeData get data {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBg,
      cardColor: cardBg,
      dividerColor: borderColor,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary, fontFamily: 'SansSerif'),
        bodyMedium: TextStyle(color: textSecondary, fontFamily: 'SansSerif'),
      ),
    );
  }
}