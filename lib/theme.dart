import 'package:flutter/material.dart';

class XI {
  static const bg = Color(0xFF08110C);
  static const bg2 = Color(0xFF0E1A13);
  static const surface = Color(0xFF13201A);
  static const surface2 = Color(0xFF1A2A21);
  static const line = Color(0xFF2A3D32);
  static const accent = Color(0xFF2FD37B);
  static const accentDim = Color(0xFF1B8F52);
  static const gold = Color(0xFFE7C36A);
  static const ink = Color(0xFFF1F6F2);
  static const muted = Color(0xFF93A99C);
  static const danger = Color(0xFFE5484D);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: XI.bg,
    fontFamily: 'ElMessiri',
    colorScheme: const ColorScheme.dark(
      primary: XI.accent,
      onPrimary: Color(0xFF04140B),
      secondary: XI.gold,
      surface: XI.surface,
      onSurface: XI.ink,
      error: XI.danger,
    ),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'ElMessiri',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: XI.ink,
      ),
      iconTheme: IconThemeData(color: XI.ink),
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'ElMessiri',
      bodyColor: XI.ink,
      displayColor: XI.ink,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: XI.surface2,
      contentTextStyle: TextStyle(fontFamily: 'ElMessiri', color: XI.ink),
      behavior: SnackBarBehavior.floating,
    ),
    dividerColor: XI.line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: XI.surface2,
      hintStyle: const TextStyle(color: XI.muted, fontFamily: 'ElMessiri'),
      labelStyle: const TextStyle(color: XI.muted, fontFamily: 'ElMessiri'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: XI.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: XI.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: XI.accent, width: 1.4),
      ),
    ),
  );
}

const kDisplay = TextStyle(
  fontFamily: 'Anton',
  letterSpacing: 0.5,
  color: XI.ink,
);

/// Lightens (positive) or darkens (negative) a colour by [amount] in HSL space.
Color shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  final l = (hsl.lightness + amount).clamp(0.02, 0.98);
  final s = amount > 0
      ? (hsl.saturation - amount * 0.25).clamp(0.0, 1.0)
      : (hsl.saturation + amount.abs() * 0.15).clamp(0.0, 1.0);
  return hsl.withLightness(l).withSaturation(s).toColor();
}
