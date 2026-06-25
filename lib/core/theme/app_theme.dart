import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
class AppTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B0F1A),

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF00D26A),
      secondary: Color(0xFFFFC107),
      surface: Color(0xFF161B28), // Deep navy/grey for cards in dark mode
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF0B0F1A),
      selectedItemColor: Color(0xFF00D26A), // Your primary green
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
    ),

    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData.dark().textTheme,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),


  );
}