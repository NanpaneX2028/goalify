import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors (Vibrant Royal Indigo & Gamified Accents)
  static const Color primary = Color(0xFF1E1B4B);       // Deep Royal Indigo
  static const Color secondary = Color(0xFFF59E0B);     // Vibrant Amber Gold
  static const Color tertiary = Color(0xFF10B981);      // Electric Emerald Green
  static const Color accentPurple = Color(0xFF8B5CF6);  // Orbital Purple
  static const Color accentCyan = Color(0xFF0EA5E9);    // Electric XP Cyan

  // Soft Gamified Canvas & Card Surfaces
  static const Color background = Color(0xFFF4F7FE);    // Clean soft backdrop
  static const Color surface = Color(0xFFFFFFFF);       // Pure White Card Canvas
  static const Color surfaceVariant = Color(0xFFEEF2FF);// Soft Indigo Tinted Surface
  static const Color surfaceContainerLow = Color(0xFFF1F5F9); // Soft slate container

  // Text Colors
  static const Color onBackground = Color(0xFF0F172A);  // Deep Slate Text
  static const Color onSurfaceVariant = Color(0xFF64748B); // Muted Slate Text
  static const Color onPrimary = Color(0xFFFFFFFF);     // Pure White Text

  // Borders & Outlines
  static const Color outline = Color(0xFFE2E8F0);       // Soft Card Border
  static const Color outlineVariant = Color(0xFFCBD5E1);

  // Status Colors
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);

  // Splash Screen Colors
  static const Color splashBackground = Color(0xFF0F172A);
  static const Color splashBackgroundEnd = Color(0xFF1E1B4B);
  static const Color splashCircle = Color(0xFF312E81);
  static const Color splashCirleGlow = Color(0xFF4338CA);
  static const Color splashBadgeBg = Color(0xFF1E1B4B);
  static const Color splashBadgeBorder = Color(0xFFF59E0B);
  static const Color splashProgress = Color(0xFFF59E0B);
  static const Color splashProgressTrack = Color(0xFF312E81);
  static const Color splashTextPrimary = Color(0xFFFFFFFF);
  static const Color splashTextSecondary = Color(0xFF94A3B8);
  static const Color splashTextMuted = Color(0xFF64748B);
}

extension AppThemeExt on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get cardColor => isDarkMode ? const Color(0xFF1E293B) : AppColors.surface;
  Color get bgColor => isDarkMode ? const Color(0xFF0F172A) : AppColors.background;
  Color get textColor => isDarkMode ? const Color(0xFFF8FAFC) : AppColors.onBackground;
  Color get subtitleColor => isDarkMode ? const Color(0xFF94A3B8) : AppColors.onSurfaceVariant;
  Color get borderColor => isDarkMode ? const Color(0xFF334155) : AppColors.outline;
  Color get containerLowColor => isDarkMode ? const Color(0xFF334155) : AppColors.surfaceContainerLow;
}
