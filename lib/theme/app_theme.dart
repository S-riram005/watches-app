import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Central color palette and ThemeData for the Aurelius luxury watch app.
/// Combines obsidian black, crisp porcelain white, and champagne gold.
class AppColors {
  const AppColors._();

  // Core Obsidian Blacks
  static const Color obsidian = Color(0xFF0B0B0D);
  static const Color charcoal = Color(0xFF141418);
  static const Color graphite = Color(0xFF1E1E24);

  // Luxury Gold Accents
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF1D77A);
  static const Color goldDark = Color(0xFF9F7A13);
  static const Color goldTint = Color(0x1FD4AF37);

  // Editorial Whites & Warm Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color porcelain = Color(0xFFFAF9F6);
  static const Color ivory = Color(0xFFF2EFE9);
  static const Color hairline = Color(0xFFE5DFD3);
  static const Color darkHairline = Color(0xFF2B2A2E);

  // Text Colors
  static const Color inkPrimary = Color(0xFF121215);
  static const Color inkSecondary = Color(0xFF6A665E);
  static const Color inkMuted = Color(0xFF9A958B);
  static const Color onDarkPrimary = Color(0xFFF8F6F0);
  static const Color onDarkSecondary = Color(0xFFAFA99D);

  // Semantic Colors
  static const Color success = Color(0xFF1E7E5A);
  static const Color error = Color(0xFFB3261E);

  // Signature Metallic Gradient
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFC59B27), Color(0xFFF1D77A), Color(0xFFD4AF37)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkHeaderGradient = LinearGradient(
    colors: [Color(0xFF0B0B0D), Color(0xFF1B1916)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.obsidian,
        onPrimary: AppColors.white,
        secondary: AppColors.gold,
        onSecondary: AppColors.obsidian,
        surface: AppColors.white,
        onSurface: AppColors.inkPrimary,
        error: AppColors.error,
        onError: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.porcelain,
      dividerColor: AppColors.hairline,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.porcelain,
        foregroundColor: AppColors.obsidian,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
          color: AppColors.obsidian,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.hairline, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.inkMuted, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.inkSecondary, fontSize: 14),
        prefixIconColor: AppColors.inkSecondary,
        suffixIconColor: AppColors.inkSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.obsidian,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.obsidian,
        contentTextStyle: const TextStyle(
          color: AppColors.onDarkPrimary,
          fontSize: 13,
        ),
        actionTextColor: AppColors.goldLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.goldDark, width: 0.6),
        ),
      ),
      textTheme: base.textTheme.copyWith(
        displaySmall: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: AppColors.obsidian,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.obsidian,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: AppColors.obsidian,
        ),
        titleMedium: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.inkPrimary,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          height: 1.45,
          color: AppColors.inkSecondary,
        ),
        bodySmall: const TextStyle(
          fontSize: 12,
          color: AppColors.inkMuted,
        ),
      ),
    );
  }
}

/// Formats integer USD prices like $1,250 cleanly without needing the intl package.
String formatPrice(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  final prefix = rounded < 0 ? '-\$' : '\$';
  return '$prefix$buffer';
}
