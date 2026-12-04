class AppSpacing {
  AppSpacing._();

  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 20;
  static const double xxl  = 24;
  static const double xxxl = 32;
  static const double h40  = 40;
  static const double h48  = 48;

  static const double buttonHeight     = 54;   // bouton principal pilule
  static const double textButtonHeight = 48;   // bouton texte secondaire
  static const double buttonGap        = 6;    // entre bouton principal et bouton texte
  static const double toggleHeight     = 44;
  static const double backBtnSize      = 40;
}

class AppRadius {
  AppRadius._();

  static const double xxs  = 2;
  static const double xs   = 3;
  static const double sm   = 7;
  static const double md   = 10;
  static const double lg   = 12;
  static const double xl   = 14;
  static const double xxl  = 16;
  static const double pill = 999;  // bouton pilule
}

/// Mise en page de la page d'accueil (valeurs du prototype 390 × 844).
class AppSplashLayout {
  AppSplashLayout._();

  // Plateau showroom
  static const double plateauWidthRatio = 0.77;   // 300 / 390
  static const double plateauMaxSize    = 300;
  static const double plateauTopRatio   = 0.154;  // 130 / 844
  static const double contentTopRatio   = 0.543;  // 458 / 844

  // En-tête
  static const double headerTop      = 52;
  static const double menuButtonSize = 44;
  static const double menuDotSize    = 3.4;
  static const double menuDotGap     = 3;

  // Panneau Préférences
  static const double menuTop         = 104;
  static const double menuWidth       = 260;
  static const double menuShadowBlur  = 40;
  static const double menuShadowY     = 18;
  static const double themeIconSize   = 16;
}
