import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, automatic }

class AppThemeTokens {
  final bool isDark;
  final Color primaryText;
  final Color secondaryText;
  final Color icon;
  final Color glassFill;
  final Color glassBorder;
  final Color accent;
  final Color panelShadow;
  final String wallpaperAsset;
  final double glassOpacity;
  final double blurSigma;
  final double fontScale;
  final double nightDimOpacity; // 0..0.7
  final bool lowSpecMode;

  const AppThemeTokens({
    required this.isDark,
    required this.primaryText,
    required this.secondaryText,
    required this.icon,
    required this.glassFill,
    required this.glassBorder,
    required this.accent,
    required this.panelShadow,
    required this.wallpaperAsset,
    required this.glassOpacity,
    required this.blurSigma,
    required this.fontScale,
    required this.nightDimOpacity,
    required this.lowSpecMode,
  });

  static AppThemeTokens light({
    required double glassOpacity,
    required double blurIntensity,
    required Color accent,
    required double fontScale,
    required double nightDimOpacity,
    required bool lowSpecMode,
  }) {
    final blur = lowSpecMode ? 0.0 : blurIntensity;
    final opacity = lowSpecMode ? (glassOpacity * 0.85).clamp(0.08, 0.35) : glassOpacity;
    return AppThemeTokens(
      isDark: false,
      primaryText: Colors.black,
      secondaryText: const Color(0xFF3D3D3D),
      icon: Colors.black,
      glassFill: Colors.white.withOpacity(opacity),
      glassBorder: const Color(0xFFBFC7D1).withOpacity(lowSpecMode ? 0.55 : 0.75),
      accent: accent,
      panelShadow: Colors.black.withOpacity(0.08),
      wallpaperAsset: 'assets/wallpapers/1796089158714.jpg',
      glassOpacity: opacity,
      blurSigma: blur,
      fontScale: fontScale,
      nightDimOpacity: nightDimOpacity.clamp(0.0, 0.7),
      lowSpecMode: lowSpecMode,
    );
  }

  static AppThemeTokens dark({
    required double glassOpacity,
    required double blurIntensity,
    required Color accent,
    required double fontScale,
    required double nightDimOpacity,
    required bool lowSpecMode,
  }) {
    final blur = lowSpecMode ? 0.0 : blurIntensity;
    final opacity = lowSpecMode ? (glassOpacity * 0.85).clamp(0.10, 0.40) : glassOpacity;
    return AppThemeTokens(
      isDark: true,
      primaryText: Colors.white,
      secondaryText: const Color(0xFFD7DCE2),
      icon: Colors.white,
      glassFill: const Color(0xFF2A2F36).withOpacity(opacity),
      glassBorder: const Color(0xFFC0C8D2).withOpacity(lowSpecMode ? 0.35 : 0.55),
      accent: accent,
      panelShadow: Colors.black.withOpacity(0.25),
      wallpaperAsset: 'assets/wallpapers/1796089125079.jpg',
      glassOpacity: opacity,
      blurSigma: blur,
      fontScale: fontScale,
      nightDimOpacity: nightDimOpacity.clamp(0.0, 0.7),
      lowSpecMode: lowSpecMode,
    );
  }

  TextStyle text({
    double size = 16,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontSize: size * fontScale,
      fontWeight: weight,
      color: color ?? primaryText,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const Color defaultAccent = Color(0xFF7EC8E3); // subtle ice blue

  static ThemeData materialTheme(AppThemeTokens t) {
    final base = t.isDark ? ThemeData.dark(useMaterial3: false) : ThemeData.light(useMaterial3: false);
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      primaryColor: t.accent,
      colorScheme: base.colorScheme.copyWith(
        primary: t.accent,
        secondary: t.accent,
        surface: t.glassFill,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: t.primaryText,
        displayColor: t.primaryText,
        fontSizeFactor: t.fontScale,
      ),
      iconTheme: IconThemeData(color: t.icon),
      dividerColor: t.glassBorder,
    );
  }
}
