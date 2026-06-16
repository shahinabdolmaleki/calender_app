import 'package:flutter/material.dart';
import 'package:calender_io/models/event.dart';

class AppTheme {
  static const Color primaryPurple = Color(0xFF7C5CFC);
  static const Color lightPurple = Color(0xFFEDE8FF);
  static const Color accentTeal = Color(0xFF00C896);
  static const Color accentOrange = Color(0xFFFF7847);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.light(
      primary: primaryPurple,
      secondary: accentTeal,
      surface: Color(0xFFF8F7FF),
      onSurface: Color(0xFF1A1A2E),
      outline: Color(0xFFE0DDED),
    ),
    scaffoldBackgroundColor: const Color(0xFFF8F7FF),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)),
      bodyLarge: TextStyle(fontSize: 15, color: Color(0xFF1A1A2E)),
      bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF6B6B8D)),
      labelSmall: TextStyle(fontSize: 11, color: Color(0xFF9898B3)),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF8F7FF),
      elevation: 0,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E), fontFamily: 'Roboto'),
      iconTheme: IconThemeData(color: Color(0xFF1A1A2E)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0DDED))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0DDED))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryPurple, width: 1.5)),
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBBBBD4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: primaryPurple, foregroundColor: Colors.white),
    dividerColor: const Color(0xFFEEEEF5),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      primary: primaryPurple,
      secondary: accentTeal,
      surface: Color(0xFF1A1A2E),
      onSurface: Color(0xFFF0EEFF),
      outline: Color(0xFF2E2E4A),
    ),
    scaffoldBackgroundColor: const Color(0xFF12121F),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFFF0EEFF)),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFF0EEFF)),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF0EEFF)),
      bodyLarge: TextStyle(fontSize: 15, color: Color(0xFFF0EEFF)),
      bodyMedium: TextStyle(fontSize: 14, color: Color(0xFFAAAAAD)),
      labelSmall: TextStyle(fontSize: 11, color: Color(0xFF6B6B8D)),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1E1E32),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF12121F),
      elevation: 0,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFF0EEFF), fontFamily: 'Roboto'),
      iconTheme: IconThemeData(color: Color(0xFFF0EEFF)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E1E32),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2E2E4A))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2E2E4A))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryPurple, width: 1.5)),
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF4A4A6A)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: primaryPurple, foregroundColor: Colors.white),
    dividerColor: const Color(0xFF2E2E4A),
  );

  static Color categoryColor(EventCategory cat) {
    switch (cat) {
      case EventCategory.brainstorm: return const Color(0xFF7C5CFC);
      case EventCategory.design:     return const Color(0xFF00C896);
      case EventCategory.workout:    return const Color(0xFF0098EA);
      case EventCategory.personal:   return const Color(0xFFFF7847);
      case EventCategory.work:       return const Color(0xFFFFB547);
      case EventCategory.other:      return const Color(0xFF9898B3);
    }
  }
}
