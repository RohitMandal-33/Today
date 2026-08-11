import 'package:flutter/material.dart';

/// Design tokens from PRD Ch.17 — warm-neutral palette, time-aware accent.
abstract final class AppColors {
  // Light mode
  static const lightBackground = Color(0xFFF7F5F2);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightTextPrimary = Color(0xFF2C2A28);
  static const lightTextSecondary = Color(0xFF6B6560);

  // Dark mode
  static const darkBackground = Color(0xFF1C1B19);
  static const darkSurface = Color(0xFF2A2826);
  static const darkTextPrimary = Color(0xFFF0EDE8);
  static const darkTextSecondary = Color(0xFFA8A29E);

  // Accent shifts by time of day (PRD Ch.17)
  static Color accentForTime(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) return const Color(0xFFE8A838); // morning — brighter
    if (hour >= 12 && hour < 17) return const Color(0xFFD4956A); // afternoon
    if (hour >= 17 && hour < 21) return const Color(0xFFB87DA8); // evening — softer
    return const Color(0xFF7B8EC4); // night
  }
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const fab = 28.0;
}
