import 'package:flutter/material.dart';

/// Color tokens and Material 3 themes for ACLEDA Mobile.
class AcledaColors {
  AcledaColors._();

  static const Color navyDeep = Color(0xFF050F24);
  static const Color navyMid = Color(0xFF0A1B3D);
  static const Color navyRoyal = Color(0xFF15346D);
  static const Color swooshBlue = Color(0xFF1F4EA3);
  static const Color gold = Color(0xFFE5B128);
  static const Color goldBright = Color(0xFFF5C443);
  static const Color usdBlue = Color(0xFF3B82F6);
  static const Color khqrRed = Color(0xFFE1262D);
  static const Color success = Color(0xFF22C55E);

  // Dark glass surfaces
  static const Color glassFill = Color(0xC00B1C3D);
  static const Color glassBorder = Color(0xFF28487D);
  static const Color navDarkBg = Color(0xFF081632);

  // Sky Super-App glass & accent tokens
  static const Color skyWarmGold = Color(0xFFF6E7C1);
  static const Color skyCloudSlate = Color(0xFF2E3C59);
  static const Color skySunsetPeach = Color(0xFFE7A97C);
  static const Color aiCyan = Color(0xFF5CE1E6);

  // Light theme surfaces
  static const Color lightBg = Color(0xFFF2F5FA);
  static const Color lightNavy = Color(0xFF1B3664);
  static const Color lightBorder = Color(0xFFD8E0EE);
}

class AcledaTheme {
  AcledaTheme._();

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AcledaColors.navyRoyal,
      brightness: Brightness.dark,
      primary: AcledaColors.gold,
      onPrimary: AcledaColors.navyDeep,
      secondary: AcledaColors.usdBlue,
      surface: AcledaColors.navyDeep,
      onSurface: Colors.white,
    );
    return _build(scheme, Brightness.dark);
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AcledaColors.lightNavy,
      brightness: Brightness.light,
      primary: AcledaColors.lightNavy,
      onPrimary: Colors.white,
      secondary: AcledaColors.gold,
      surface: AcledaColors.lightBg,
      onSurface: const Color(0xFF101D36),
    );
    return _build(scheme, Brightness.light);
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final radius = BorderRadius.circular(16);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AcledaColors.navyDeep : AcledaColors.lightBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: isDark ? AcledaColors.navyDeep : AcledaColors.lightNavy,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? AcledaColors.glassFill : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark ? AcledaColors.glassBorder : AcledaColors.lightBorder,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? const Color(0xFF0E2147)
            : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: isDark ? AcledaColors.glassBorder : AcledaColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: isDark ? AcledaColors.glassBorder : AcledaColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: isDark ? AcledaColors.gold : AcledaColors.lightNavy,
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          backgroundColor: isDark ? AcledaColors.gold : AcledaColors.lightNavy,
          foregroundColor: isDark ? AcledaColors.navyDeep : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
