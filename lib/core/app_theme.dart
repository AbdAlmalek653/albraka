import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color primary = Color(0xFF0B5D51);
  static const Color background = Color(0xFFF7F9F8);
  static const Color paleGreen = Color(0xFFE6F3EE);
  static const Color border = Color(0xFFDFE9E5);
  static const Color darkText = Color(0xFF142E29);
  static const Color mutedText = Color(0xFF526761);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: paleGreen,
      onSecondary: primary,
      surface: Colors.white,
      onSurface: darkText,
    ),
  );
}
