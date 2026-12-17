import 'package:flutter/material.dart';

/// DawaaLink's visual palette. No application data is defined in this file.
class AppColors {
  AppColors._();

  static const Color pharmacyGreen = Color(0xFF087A59);
  static const Color pharmacyOrange = Color(0xFF9A650C);
  static const Color pharmacyRed = Color(0xFFBE414A);
  static const Color pharmacyBlue = Color(0xFF3769A0);
  static const Color pharmacyPurple = Color(0xFF785BB4);

  static const Color surfaceMint = Color(0xFFE4F5EF);
  static const Color surfaceCream = Color(0xFFFFF5E3);
  static const Color surfaceRose = Color(0xFFFCECEF);
  static const Color surfaceLavender = Color(0xFFF0EBF8);

  static const List<Color> gradientTeal = [Color(0xFF173F4B), Color(0xFF14685F)];
  static const List<Color> gradientGreen = [Color(0xFF10564A), Color(0xFF227563)];
  static const List<Color> gradientPurple = [Color(0xFF46375E), Color(0xFF6C5685)];
  static const List<Color> gradientWarm = [Color(0xFF6D4B24), Color(0xFF99713A)];

  static ColorScheme get light => ColorScheme.fromSeed(
    seedColor: const Color(0xFF0D776D),
    brightness: Brightness.light,
    surfaceTint: Colors.transparent,
  ).copyWith(
    primary: const Color(0xFF0D776D),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE0F3ED),
    onPrimaryContainer: const Color(0xFF164B43),
    secondary: const Color(0xFF3C596B),
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFEAF0F5),
    onSecondaryContainer: const Color(0xFF2B495B),
    surface: const Color(0xFFF5F8FA),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: const Color(0xFFF0F5F7),
    surfaceContainerHigh: const Color(0xFFEAF0F4),
    surfaceContainerHighest: const Color(0xFFE3EBEF),
    onSurface: const Color(0xFF1A3342),
    onSurfaceVariant: const Color(0xFF526875),
    outline: const Color(0xFF91A4AE),
    outlineVariant: const Color(0xFFDEE7ED),
    error: const Color(0xFFB63542),
    errorContainer: const Color(0xFFFFEDEF),
    onErrorContainer: const Color(0xFF882631),
  );

  static ColorScheme get dark => ColorScheme.fromSeed(
    seedColor: const Color(0xFF0D776D),
    brightness: Brightness.dark,
    surfaceTint: Colors.transparent,
  ).copyWith(
    primary: const Color(0xFF80D9C8),
    onPrimary: const Color(0xFF073E36),
    primaryContainer: const Color(0xFF1E443D),
    onPrimaryContainer: const Color(0xFFBCF2E6),
    secondary: const Color(0xFFA4C4D7),
    onSecondary: const Color(0xFF173647),
    secondaryContainer: const Color(0xFF253C4B),
    onSecondaryContainer: const Color(0xFFD5E8F4),
    surface: const Color(0xFF101C25),
    surfaceContainerLowest: const Color(0xFF0C1720),
    surfaceContainerLow: const Color(0xFF182934),
    surfaceContainer: const Color(0xFF1C303C),
    surfaceContainerHigh: const Color(0xFF253A46),
    surfaceContainerHighest: const Color(0xFF2F4551),
    onSurface: const Color(0xFFE8F0F5),
    onSurfaceVariant: const Color(0xFFB0C3CE),
    outline: const Color(0xFF708A99),
    outlineVariant: const Color(0xFF304753),
  );
}
