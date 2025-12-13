import 'package:flutter/material.dart';
import 'package:weather_application/core/constants/colors.dart';

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,

  // Main background
  primaryColor: AppColors.backgroundColor,
  scaffoldBackgroundColor: AppColors.backgroundColor,

  colorScheme:
      ColorScheme.fromSeed(
        seedColor: AppColors.accentColor,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.backgroundColor,
        secondary: AppColors.accentColor,
        surface: AppColors.cardBackground,
        surfaceContainer: AppColors.backgroundColor,
        onPrimary: AppColors.textPrimary,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),

  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.backgroundColor,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.textPrimary),
    titleTextStyle: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),

  cardTheme: CardThemeData(
    color: AppColors.cardBackground,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: EdgeInsets.zero,
  ),

  dividerTheme: DividerThemeData(
    color: AppColors.dividerColor.withValues(alpha: 0.3),
    thickness: 1,
    space: 1,
  ),

  textTheme: const TextTheme(
    displayLarge: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 32,
      fontWeight: FontWeight.w800,
    ),

    displayMedium: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 24,
      fontWeight: FontWeight.w700,
    ),

    titleLarge: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),

    titleMedium: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),

    bodyLarge: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    ),

    bodyMedium: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),

    labelLarge: TextStyle(
      color: AppColors.accentColor,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),

    labelMedium: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accentColor,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.cardBackground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: AppColors.dividerColor.withValues(alpha: 0.3),
      ),
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: AppColors.dividerColor.withValues(alpha: 0.3),
      ),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.accentColor, width: 1.5),
    ),

    labelStyle: TextStyle(
      color: AppColors.textSecondary.withValues(alpha: 0.7),
    ),

    hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
  ),

  iconTheme: const IconThemeData(color: AppColors.textPrimary),

  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppColors.accentColor,
  ),
);
