// Definition globale de la typographie de Goalify


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display - grands titres héros
  // Utilisé pour les chiffres KPI, titres de dashboard
  static TextStyle get display => GoogleFonts.plusJakartaSans(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    height: 56/ 48,
    letterSpacing: -0.03 * 48,
  );

  // Version mobile du display (plus petite)
  static TextStyle get displayMobile => GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 40/ 32,
    letterSpacing: -0.025 * 32,
  );

  // Headlines //
  static TextStyle get headlineLg => GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40/ 32,
    letterSpacing: -0.02 * 20,
  );

  // Version mobile headline large
  static TextStyle get headlineLgMobile => GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32/ 24,
    letterSpacing: -0.015 * 24,
  );

  static TextStyle get headlineMd => GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 32/ 24,
    letterSpacing: -0.015 * 20,
  );

  static TextStyle get headlineSm => GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28/ 20,
    letterSpacing: -0.01 * 20,
  );

  // Title //
  // Pour les noms d'objectifs, titres de cartes
  static TextStyle get title => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24/ 16,
    letterSpacing: -0.005 * 16,
  );

  // Body //
  // Texte courant, descriptions SMART
  static TextStyle get bodyLg => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24/ 16,
    letterSpacing: 0,
  );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20/ 14,
    letterSpacing: 0,
  );

  static TextStyle get bodySm => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16/ 12,
    letterSpacing: 0.01 * 12,
  );

  // Labels //
  // Petits labels en majuscules (DÉFI QUOTIDIEN, OBJECTIF PRINCIPAL....)
  static TextStyle get labelMd => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20/ 14,
    letterSpacing: 0.01 * 14,
  );

  // Très petits labels uppercase avec espacement large
  // Utilisé pour les badges S,M,A,R,T
  static TextStyle get labelSm => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 14/ 11,
    letterSpacing: 0.06 * 11,
  );

  // Metric Display - chiffres XP, niveaux //
  // Pour les gros chiffres type "450 XP", "Level 12"
  static TextStyle get metricDisplay => GoogleFonts.plusJakartaSans(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 44/ 36,
    letterSpacing: -0.03 * 48,
    // LEs chiffres sont alignés verticalement
    fontFeatures: [const FontFeature.tabularFigures()],
  );

}