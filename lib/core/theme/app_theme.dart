import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.ivoryCream,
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
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.ivoryCream,
          foregroundColor: AppColors.heritageBrown,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.heritageBrown,
            foregroundColor: AppColors.softWhite,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
}