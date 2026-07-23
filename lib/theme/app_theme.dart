import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// CoMentor Modern Design System
class AppTheme {
  // Ana Renkler - Modern Gradient Palette
  static const Color primaryDark = Color(0xFF0F0F23);      // Koyu lacivert
  static const Color primaryMid = Color(0xFF1A1A2E);       // Orta lacivert
  static const Color primaryLight = Color(0xFF16213E);     // Açık lacivert
  
  // Accent Renkler - Neon tones
  static const Color accentPurple = Color(0xFF7C3AED);     // Canlı mor
  static const Color accentBlue = Color(0xFF3B82F6);       // Elektrik mavi
  static const Color accentCyan = Color(0xFF06B6D4);       // Cyan
  static const Color accentGreen = Color(0xFF10B981);      // Emerald yeşil
  static const Color accentOrange = Color(0xFFF97316);     // Turuncu
  static const Color accentPink = Color(0xFFEC4899);       // Pembe
  static const Color accentYellow = Color(0xFFFBBF24);     // Altın sarı
  
  // Durum Renkleri
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Yüzey Renkleri
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color cardLight = Color(0xFFFFFFFF);
  
  // Metin Renkleri
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFD1D5DB);

  // Gradyanlar
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFA855F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFFBBF24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF0F0F23)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x20FFFFFF), Color(0x08FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gölgeler
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.02),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> glowShadow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // Border Radius
  static const double radiusXs = 8.0;
  static const double radiusSm = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 24.0;
  static const double radius2Xl = 32.0;

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2Xl = 48.0;

  // Typography
  static const String fontFamily = 'SF Pro Display';
  
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.3,
  );
  
  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );
  
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.4,
  );

  // Glass Effect Decoration
  static BoxDecoration glassDecoration({
    Color? color,
    double borderRadius = radiusMd,
  }) => BoxDecoration(
    color: (color ?? Colors.white).withOpacity(0.1),
    borderRadius: BorderRadius.circular(borderRadius),
    border: Border.all(
      color: Colors.white.withOpacity(0.2),
      width: 1,
    ),
  );

  // Card Decoration
  static BoxDecoration cardDecoration({
    Color? color,
    double borderRadius = radiusMd,
    List<BoxShadow>? shadow,
  }) => BoxDecoration(
    color: color ?? cardLight,
    borderRadius: BorderRadius.circular(borderRadius),
    boxShadow: shadow ?? softShadow,
  );

  // Gradient Card Decoration
  static BoxDecoration gradientCardDecoration({
    required LinearGradient gradient,
    double borderRadius = radiusMd,
  }) => BoxDecoration(
    gradient: gradient,
    borderRadius: BorderRadius.circular(borderRadius),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: surfaceLight,
      primaryColor: accentPurple,
      fontFamily: fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentPurple,
        primary: accentPurple,
        secondary: accentBlue,
        surface: surfaceLight,
        brightness: Brightness.light,
      ),
      elevatedButtonTheme: _elevatedButtonTheme,
      inputDecorationTheme: _lightInputDecorationTheme,
      snackBarTheme: _snackBarTheme,
    );
  }


  static final ElevatedButtonThemeData _elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: accentPurple,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
      ),
    ),
  );

  static final SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSm),
    ),
  );

  static final InputDecorationTheme _lightInputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: surfaceLight,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      borderSide: BorderSide(color: textMuted.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      borderSide: const BorderSide(color: accentPurple, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );

}

/// Ders Renkleri
class SubjectColors {
  static Color getColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'matematik':
        return AppTheme.accentPurple;
      case 'türkçe':
        return AppTheme.accentBlue;
      case 'fizik':
        return AppTheme.accentOrange;
      case 'kimya':
        return AppTheme.accentPink;
      case 'biyoloji':
        return AppTheme.accentGreen;
      case 'tarih':
        return const Color(0xFF8B5A2B);
      case 'coğrafya':
        return AppTheme.accentCyan;
      case 'deneme sınavı':
        return AppTheme.error;
      case 'fen bilimleri':
        return AppTheme.info;
      case 'dinlenme':
        return AppTheme.textMuted;
      default:
        return AppTheme.accentPurple;
    }
  }
}

