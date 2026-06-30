import 'package:flutter/material.dart';

/// Brand and semantic colors for Learnix.
abstract final class AppColors {
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color secondary = Color(0xFF8B5CF6); // Violet
  static const Color accent = Color(0xFF10B981); // Emerald
  static const Color background = Color(0xFFF8FAFC);
  static const Color darkBackground = Color(0xFF020617); // Deeper dark
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color dividerDark = Color(0xFF1E293B);
  static const Color cardShadow = Color(0x0D000000);

  // Premium Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surfaceLight, Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [surfaceDark, Color(0xFF1E293B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Glassmorphism colors
  static Color glassBackground(bool isDark) => isDark
      ? const Color(0x1AFFFFFF)
      : const Color(0x4DFFFFFF);
  
  static Color glassBorder(bool isDark) => isDark
      ? const Color(0x33FFFFFF)
      : const Color(0x80FFFFFF);

  static const List<Color> noteLabelColors = [
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFFEC4899),
  ];
}
