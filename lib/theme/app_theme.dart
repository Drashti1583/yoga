import 'package:flutter/material.dart';

class AppTheme {
  static const primaryColor = Color(0xFF5E60CE);
  static const secondaryColor = Color(0xFF4EA8DE);
  static const accentColor = Color(0xFF56CFE1);
  static const backgroundColor = Color(0xFFF6F7FB);

  static ThemeData theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
    useMaterial3: true,
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: primaryColor,
      elevation: 0,
    ),
  );
}
