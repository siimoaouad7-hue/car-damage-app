import 'package:flutter/material.dart';
import 'ms_colors.dart';

/// Fichier central de la charte MaScan : polices, tailles, rayons, durées,
/// styles de texte et ThemeData. Les couleurs sont dans [MsColors].
abstract final class MsFonts {
  static const latin = 'Manrope';
  static const arabic = 'IBMPlexSansArabic';
}

/// Espacements, rayons et tailles.
abstract final class MsSize {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
  static const screenPadding = 20.0;

  static const buttonHeight = 54.0;
  static const pill = 999.0;
  static const radiusSm = 18.0; // petites cartes
  static const radius = 20.0; // cartes
  static const radiusLg = 24.0; // grandes cartes, feuilles

  static const icon = 20.0;
  static const avatar = 40.0;
  static const dot = 8.0;
  static const navBarHeight = 64.0;

  /// Coins de cadrage or : longueur des branches et épaisseur.
  static const cornerLength = 18.0;
  static const cornerLengthSm = 8.0;
  static const cornerStroke = 2.0;
  static const logoBox = 26.0;
  static const iconTile = 88.0; // carré noir à icône (vérification e-mail)
  static const iconLarge = 36.0;
  static const scanCardHeight = 236.0; // carte noire « Scanner / Galerie » de l'accueil
  static const shutter = 76.0; // déclencheur du scanner
  static const shutterRing = 3.0;
  static const analysisPhoto = 280.0; // photo de l'écran d'analyse
  static const estimationPhoto = 300.0; // photo annotée de l'estimation
  static const appMaxWidth = 480.0; // grand écran : l'app reste une colonne de téléphone
  static const toggleHeight = 44.0; // choix pièces neuves / occasion
  static const headerPhoto = 220.0; // photo en tête des Garagistes
  static const otpLetterSpacing = 8.0; // chiffres du code SMS bien espacés

  static const scanLineHeight = 2.0;
  static const scanGlow = 14.0;
  static const cascadeOffset = 14.0; // glissement vers le haut à l'apparition
  static const underlineWidth = 72.0;
  static const idleOpacity = 0.5; // bouton « pas encore prêt »
  static const pressedScale = 0.97;
}

/// Durées. Toutes coupées si « réduire les animations » est activé.
abstract final class MsDurations {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 300);
  static const cascadeItem = Duration(milliseconds: 520);
  static const cascadeStagger = Duration(milliseconds: 80);
  static const slowZoom = Duration(seconds: 7);
  static const scanSweep = Duration(milliseconds: 2600);
  static const pulse = Duration(milliseconds: 1400);
  static const underline = Duration(milliseconds: 900);
  static const cornersClose = Duration(milliseconds: 700);
  static const countUp = Duration(milliseconds: 1100);
  static const introCornersDelay = Duration(milliseconds: 2400);
  static const resendDelay = Duration(seconds: 45); // renvoi du lien e-mail
  /// Intervalle entre deux vérifications « lien de confirmation ouvert ? ».
  static const verifyPoll = Duration(seconds: 4);
  static const analysisStep = Duration(milliseconds: 1400); // étape suivante de l'analyse
  static const readyHold = Duration(milliseconds: 900); // « Estimation prête » avant le résultat
}

/// Vrai si l'utilisateur n'a pas demandé moins d'animations.
bool msMotion(BuildContext context) => !MediaQuery.of(context).disableAnimations;

/// Styles de texte (Manrope ; l'arabe passe par la police de secours
/// IBM Plex Sans Arabic). Jamais d'espacement de lettres en arabe.
abstract final class MsText {
  static bool _ar(BuildContext c) => Localizations.maybeLocaleOf(c)?.languageCode == 'ar';

  static TextStyle _s(BuildContext c, double size, FontWeight w, Color color,
          {double height = 1.4, double spacing = 0}) =>
      TextStyle(
        fontFamily: MsFonts.latin,
        fontFamilyFallback: const [MsFonts.arabic],
        fontSize: size,
        fontWeight: w,
        color: color,
        height: _ar(c) ? 1.4 : height,
        letterSpacing: _ar(c) ? 0 : spacing,
      );

  /// Grand titre d'écran (30).
  static TextStyle display(BuildContext c, {Color color = MsColors.black}) =>
      _s(c, 30, FontWeight.w600, color, height: 1.15, spacing: -0.6);

  /// Titre de section ou de feuille (22).
  static TextStyle title(BuildContext c, {Color color = MsColors.black}) =>
      _s(c, 22, FontWeight.w600, color, height: 1.2, spacing: -0.3);

  /// Titre de carte (16).
  static TextStyle subtitle(BuildContext c, {Color color = MsColors.black}) =>
      _s(c, 16, FontWeight.w600, color);

  static TextStyle body(BuildContext c, {Color color = MsColors.textSecondary}) =>
      _s(c, 15, FontWeight.w400, color, height: 1.55);

  static TextStyle label(BuildContext c, {Color color = MsColors.textSecondary}) =>
      _s(c, 13, FontWeight.w500, color);

  static TextStyle caption(BuildContext c, {Color color = MsColors.textMuted}) =>
      _s(c, 12, FontWeight.w400, color);

  /// Surtitre en majuscules (11).
  static TextStyle eyebrow(BuildContext c, {Color color = MsColors.goldDark}) =>
      _s(c, 11, FontWeight.w600, color, spacing: 2);

  static TextStyle button(BuildContext c, {Color color = MsColors.black}) =>
      _s(c, 15, FontWeight.w600, color, spacing: 0.2);

  /// Montant mis en avant (36).
  static TextStyle amount(BuildContext c, {Color color = MsColors.black}) =>
      _s(c, 36, FontWeight.w600, color, height: 1.1, spacing: -0.8);

  /// Logo « MaScan » (toujours en latin).
  static TextStyle logo({Color color = MsColors.white}) => TextStyle(
      fontFamily: MsFonts.latin, fontSize: 17, fontWeight: FontWeight.w600, color: color, letterSpacing: -0.2);
}

abstract final class MsTheme {
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: MsFonts.latin,
    fontFamilyFallback: const [MsFonts.arabic],
    scaffoldBackgroundColor: MsColors.background,
    colorScheme: const ColorScheme.light(
      primary: MsColors.black,
      onPrimary: MsColors.white,
      secondary: MsColors.gold,
      onSecondary: MsColors.black,
      surface: MsColors.card,
      onSurface: MsColors.black,
      error: MsColors.damage,
      onError: MsColors.white,
    ),
    dividerTheme: const DividerThemeData(color: MsColors.border, thickness: 1, space: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: MsColors.gold),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: MsColors.goldDark,
      selectionColor: MsColors.gold.withValues(alpha: 0.3),
      selectionHandleColor: MsColors.goldDark,
    ),
  );
}

/// Photos de l'app (logos de marques masqués).
abstract final class MsImages {
  static const introWorkshop = 'assets/images/intro-atelier.jpg';
  static const welcomeMechanic = 'assets/images/bienvenue-mecanicien.jpg';
  static const garageEntrance = 'assets/images/garage-entree.jpg';
  static const damagedBumper = 'assets/images/degat-parechoc.jpg';
}
