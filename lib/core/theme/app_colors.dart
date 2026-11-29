//Fichier utiliser pour centraliser les couleurs et ou la charte graphique de goalify
//initiative afin de faciliter le changement possible des couleurs de l'application si nécessaire

import 'package:flutter/material.dart';

class AppColors {
  // Constructeur privé - personne ne peut faire AppColors()
  // Cette classe n'existe que pour regrouper des constantes
  AppColors._();

  // Principal Colors //
  // Deep Navy - ancre visuelle principale, CTAs, titres forts
  static const Color primary = Color(0xFF0F2942);

  // Amber - récompenses, progression, badges de succès
  // Jamais utilisé pour du texte courant, toujours pour célébrer
  static const Color secondary = Color(0xFFD97706);

  // Cobalt - états interactifs, liens, métriques secondaires
  static const Color tertiary = Color(0xFF1E3A8A);

  // Surfaces //
  // Canvas de base - fond de l'app entière
  static const Color background = Color(0xFFF8F9FF);

  // Surface des cartes - blanc pur pour isoler du fond
  static const Color surface = Color(0xFFFFFFFF);

  // Variante de surface légèrement teintée
  static const Color surfaceVariant = Color(0xFFD5E3FC);

  // Container bas - pour les zones légèrement surélevées
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);

  // Couleurs de texte //
  // Texte principal sur fond clair
  static const Color onBackground = Color(0xFF0D1C2E);

  // Texte secondaire - labels, méta-données, descriptions
  static const Color onSurfaceVariant = Color(0xFF43474D);

  // Texte blanc - sur fond primary ou secondary
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Borders et séparateurs //
  // Bordures standard des cartes et inputs (très subtile)
  static const Color outline = Color(0xFFE2E8F0);

  // Bordures légèrement plus visible
  static const Color outlineVariant = Color(0xFFC3C6CE);

  // Couleurs sémantiques //
  static const Color error = Color(0xFFBA1A1A);
  static const Color success = Color(0xFF166534);

  // Couleurs spécifiques au Splash Screen //
  // Fond sombre du splash
  static const Color splashBackground = Color(0xFF0A1628);
  static const Color splashBackgroundEnd = Color(0xFF0F2942);

  // Cercle lumineux derrière la mascotte
  static const Color splashCircle = Color(0xFF1E3A8A);
  static const Color splashCirleGlow = Color(0xFF2D4FA0);

  // Badge "MENTOR S.M.A.R.T." - amber sur fond sombre
  static const Color splashBadgeBg = Color(0xFF1A2F4A);
  static const Color splashBadgeBorder = Color(0xFFD97706);

  // Texte de la progress bar
  static const Color splashProgress = Color(0xFFD97706);
  static const Color splashProgressTrack = Color(0xFF1E3A8A);

  // Texte clair sur fond sombre du splash
  static const Color splashTextPrimary = Color(0xFFFFFFFF);
  static const Color splashTextSecondary = Color(0xFF8BA8C8);
  static const Color splashTextMuted = Color(0xFF4A6A8A);


}