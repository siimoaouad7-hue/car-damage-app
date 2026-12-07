import 'package:flutter/painting.dart';

/// Couleurs de la charte MaScan (noir et or). Une seule source : aucune page
/// n'écrit de couleur en dur. Pas de thème sombre au choix : chaque écran
/// est sombre (intro, scanner, analyse) ou clair (le reste).
abstract final class MsColors {
  static const black = Color(0xFF0B0B0C);
  static const white = Color(0xFFFFFFFF);

  /// Or : accent sur fond sombre (traits, coins, bouton principal).
  static const gold = Color(0xFFD4AF37);

  /// Or foncé : or lisible pour du texte sur fond clair.
  static const goldDark = Color(0xFF8A6D1A);

  static const background = Color(0xFFF6F6F4);
  static const card = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF55534E);
  static const textMuted = Color(0xFF77746D);

  /// Bordures : noir à 9 %.
  static const border = Color(0x170B0B0C);

  static const open = Color(0xFF1E7A4C);
  static const damage = Color(0xFF9A2C14);
  static const damageBg = Color(0xFFFBE7E1);

  // Dérivées (fonds sombres) : blanc atténué pour le texte secondaire.
  static const onDarkSecondary = Color(0xB3FFFFFF); // blanc 70 %
  static const onDarkMuted = Color(0x80FFFFFF); // blanc 50 %
  static const onDarkBorder = Color(0x26FFFFFF); // blanc 15 %
  static const scrim = Color(0xE60B0B0C); // noir 90 %, dégradés sur photo
  static const transparentBlack = Color(0x000B0B0C);
}
