import 'package:flutter/material.dart';

class AppTheme {
  static const Color navyPrimary = Color(0xFF0F2537);
  static const Color goldAccent = Color(0xFFD4AF37);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navyPrimary,
      primary: navyPrimary,
      secondary: goldAccent,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: navyPrimary,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: goldAccent,
      primary: goldAccent,
      secondary: navyPrimary,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF091622),
      foregroundColor: goldAccent,
      centerTitle: true,
    ),
  );
}
