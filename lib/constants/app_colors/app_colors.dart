// lib/theme/app_colors.dart
import 'package:flutter/material.dart';

/// Same API, upgraded palette:
/// Primary = deep blue; Secondary = neon lime (high contrast); clean neutrals.
/// Status colors tuned for clarity on light surfaces.
class AppColors {
  AppColors._();

  // ===== Brand Core =====
  static const Color primary       = Color(0xFF1E40AF); // Deep Indigo
  static const Color primaryDark   = Color(0xFF0B2A7A);
  static const Color primaryLight  = Color(0xFF93C5FD);

  static const Color secondary     = Color(0xFFDAFE2B); // Neon Lime
  static const Color secondaryDark = Color(0xFFA3D818);
  static const Color secondaryLight= Color(0xFFF4FFC7);

  // ===== Functional =====
  static const Color success   = Color(0xFF22C55E);
  static const Color warning   = Color(0xFFF59E0B);
  static const Color danger    = Color(0xFFEF4444);
  static const Color info      = Color(0xFF0EA5E9);

  // ===== Neutral scale (on light) =====
  static const Color gray900 = Color(0xFF0F172A);
  static const Color gray800 = Color(0xFF111827);
  static const Color gray700 = Color(0xFF1F2937);
  static const Color gray600 = Color(0xFF374151);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray50  = Color(0xFFF9FAFB);

  // ===== Surfaces =====
  static const Color surface      = Colors.white;
  static const Color surfaceAlt   = gray50;
  static const Color surfaceDark  = Color(0xFF0F172A);
  static const Color overlay      = Color(0xB3000000); // 70% black

  // ✅ Added for splash/background usage
  static const Color background   = Color(0xFFF8FAFC); // subtle page bg

  // ===== Gradients =====
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E40AF), Color(0xFF00C2FF)], // deep blue -> cyan pop
  );

  // ===== Focus / Outline =====
  static const Color focus = Color(0xFF60A5FA); // blue-400
  static const Color outline = gray300;

  // ===== Elevation opacities (used for shadows) =====
  static const List<BoxShadow> elevationSm = [
    BoxShadow(color: Color(0x14000000), blurRadius: 8, spreadRadius: 0, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> elevationMd = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 16, spreadRadius: 0, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> elevationLg = [
    BoxShadow(color: Color(0x33000000), blurRadius: 28, spreadRadius: 0, offset: Offset(0, 12)),
  ];

  // ===== ColorScheme + ThemeData (Material 3 ready) =====
  static ColorScheme lightScheme = const ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryLight,
    onPrimaryContainer: primaryDark,
    secondary: secondary,
    onSecondary: Colors.black, // better contrast on neon lime
    secondaryContainer: secondaryLight,
    onSecondaryContainer: secondaryDark,
    error: danger,
    onError: Colors.white,
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF7F1D1D),
    surface: surface,
    onSurface: gray800,
    surfaceContainerHighest: surfaceAlt,
    outline: outline,
    shadow: Colors.black,
    scrim: overlay,
    tertiary: info,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFE0F2FE),
    onTertiaryContainer: Color(0xFF0C4A6E),
  );

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: lightScheme,
      scaffoldBackgroundColor: surfaceAlt, // you can switch this to AppColors.background if you prefer
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontWeight: FontWeight.w700, color: gray800),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: gray800),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: gray700),
        bodyMedium: TextStyle(fontWeight: FontWeight.w500, color: gray600),
        labelLarge: TextStyle(fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: focus, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger),
        ),
      ),
    );
  }
}
