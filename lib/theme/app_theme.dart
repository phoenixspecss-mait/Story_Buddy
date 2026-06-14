import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const cream = Color(0xFFFAF6E9);
  static const cardCream = Color(0xFFF5F0DC);
  static const ink = Color(0xFF1A1008);
  static const inkLight = Color(0xFF4A3728);
  static const red = Color(0xFFE63329);
  static const green = Color(0xFF2D9E5F);
  static const border = Color(0xFF1A1008);
  static const badgeRed = Color(0xFFE63329);
  static const badgeNew = Color(0xFF2D9E5F);
  static const sketchGrey = Color(0xFFB0A898);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: AppColors.cream,
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          displayLarge: GoogleFonts.bangers(
            fontSize: 32,
            color: AppColors.ink,
            letterSpacing: 1.5,
          ),
          titleLarge: GoogleFonts.bangers(
            fontSize: 22,
            color: AppColors.ink,
            letterSpacing: 1.0,
          ),
          bodyLarge: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          bodyMedium: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.inkLight,
          ),
        ),
      );
}