
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.softWhite,

      colorScheme: const ColorScheme.light(
        primary: AppColors.heritageBrown,
        onPrimary: AppColors.softWhite,
        secondary: AppColors.turmericGold,
        onSecondary: AppColors.charcoal,
        surface: AppColors.softWhite,
        onSurface: AppColors.charcoal,
        error: AppColors.error,
        onError: AppColors.softWhite,
      ),

      // Menggunakan TextTheme bawaan Flutter
      // dengan font Manrope.
      textTheme: baseTextTheme.apply(
        fontFamily: GoogleFonts.manrope().fontFamily,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.softWhite,
        foregroundColor: AppColors.heritageBrown,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.fieldFill,
        hintStyle: GoogleFonts.manrope(
          color: AppColors.mutedBrown,
          fontSize: 14,
        ),
        prefixIconColor: AppColors.mutedBrown,
        suffixIconColor: AppColors.mutedBrown,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.borderSand,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.borderSand,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.heritageBrown,
            width: 1.5,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.heritageBrown,
          foregroundColor: AppColors.softWhite,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          textStyle: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
