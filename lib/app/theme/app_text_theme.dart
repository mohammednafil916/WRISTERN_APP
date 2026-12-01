import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextTheme {
  static TextTheme darkTextTheme = TextTheme(
    // Brand name
    displayLarge: GoogleFonts.cinzel(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      letterSpacing: 2,
    ),

    displayMedium: GoogleFonts.cinzel(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
    ),

    // Screen headings
    headlineLarge: GoogleFonts.montserrat(
      fontSize: 26,
      fontWeight: FontWeight.bold,
    ),

    headlineMedium: GoogleFonts.montserrat(
      fontSize: 22,
      fontWeight: FontWeight.w600,
    ),

    headlineSmall: GoogleFonts.montserrat(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),

    // Product names and titles
    titleLarge: GoogleFonts.montserrat(
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),

    titleMedium: GoogleFonts.montserrat(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),

    titleSmall: GoogleFonts.montserrat(
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),

    // General content
    bodyLarge: GoogleFonts.montserrat(fontSize: 16),

    bodyMedium: GoogleFonts.montserrat(fontSize: 14),

    bodySmall: GoogleFonts.montserrat(fontSize: 12),

    // Buttons and labels
    labelLarge: GoogleFonts.montserrat(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),

    labelMedium: GoogleFonts.montserrat(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),

    labelSmall: GoogleFonts.montserrat(
      fontSize: 11,
      fontWeight: FontWeight.w500,
    ),
  );
}
