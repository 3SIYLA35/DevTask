import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryPurple = Color(0xFF6E5BE4);
  static const Color darkSurface = Color(0xFF161A23);
  static const Color charcoalAccent = Color(0xFF242937);
  static const Color lightBackground = Color(0xFFF7F8F8);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color dangerRed = Color(0xFFDC2626);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0; 
  static const double lg = 16.0; 
  static const double xl = 24.0; 
  static const EdgeInsets screenPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets listItemMargin = EdgeInsets.only(bottom: md);
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double pill = 28.0;
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryPurple,
        primary: AppColors.primaryPurple,
        surface: AppColors.cardWhite,
        onSurface: AppColors.darkSurface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
      ),
    );
  }
}