class AppSpacing {
  AppSpacing._();

  static const double xxs  = 2;
  static const double xs   = 4;
  static const double tight = 6;   // titre ↔ sous-titre, icône ↔ libellé
  static const double sm   = 8;
  static const double md   = 12;
  static const double field = 14;  // entre deux champs de formulaire
  static const double lg   = 16;
  static const double xl   = 20;
  static const double xxl  = 24;
  static const double section = 28; // entre deux blocs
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

/// Tailles d'icônes.
class AppIconSize {
  AppIconSize._();

  static const double xs = 15;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 48;
}

/// Mise en page générale des écrans.
class AppLayout {
  AppLayout._();

  static const double maxContentWidth = 420;  // formulaires, cartes
  static const double maxPageWidth    = 560;  // écrans connectés (tablette / web)
  static const double fieldPaddingV   = 18;   // hauteur intérieure des champs
  static const double accentLineWidth = 28;   // trait d’accent sous les titres
  static const double accentLineHeight = 2;
  static const double accentGap       = 10;  // trait ↔ sous-titre
  static const double cardShadowBlur  = 40;
  static const double cardShadowY     = 20;
  static const double previewHeight   = 220;  // aperçu photo
  static const double chatBubbleMaxRatio = 0.78;
}

/// Écrans de connexion et d'inscription.
class AppAuthLayout {
  AppAuthLayout._();

  static const double plateauSize        = 148;  // en-tête showroom (connexion)
  static const double plateauSizeCompact = 112;  // en-tête showroom (inscription)
  static const double fieldPaddingV      = 14;   // hauteur intérieure d'un champ ligne
  static const double fieldGap           = 10;   // entre deux champs
  static const double underline          = 1;    // trait sous le champ
  static const double underlineFocused   = 1.5;
  static const double strengthBarHeight  = 3;    // jauge de robustesse
  static const double strengthBarGap     = 4;
  static const double minTapTarget       = 48;   // zone tactile minimale (accessibilité)
  static const double entryOffset        = 14;   // translation de l'entrée en fondu
  static const double buttonIdleOpacity  = 0.5;  // bouton tant que le formulaire est incomplet
  static const double otpLetterSpacing   = 8;    // chiffres du code bien espacés
}

/// Identifiants des transitions Hero partagées entre écrans.
abstract final class AppHeroTags {
  static const showroom = 'showroom-plateau';
}

/// Mise en page de l'intérieur (maquette Majorelle 390 × 844).
class AppInteriorLayout {
  AppInteriorLayout._();

  static const double pagePadding   = 20;
  static const double pageTop       = 18;
  static const double gap           = 16;   // entre deux blocs
  static const double gapSm         = 10;   // entre deux cartes d'une liste
  static const double heroHeight    = 272;
  static const double heroRadius    = 32;
  static const double cardRadius    = 24;
  static const double chipRadius    = 14;
  static const double tileHeight    = 108;
  static const double badgeSize     = 40;
  static const double iconButton    = 48;
  static const double actionHeight  = 52;   // boutons de la carte principale
  static const double ctaHeight     = 58;   // bouton safran pleine largeur
  static const double heroCarIcon   = 96;
  static const double heroTextWidth = 230;
  static const double zelligeCell   = 56;
  static const double zelligeOpacity = 0.22;
  static const double zelligeDiscRatio = 0.74;   // disque intérieur du plateau (224 / 300)
  static const double zelligeDiscOpacity = 0.12;
  static const double navHeight     = 64;
  static const double navPadding    = 6;
  static const double ringSize      = 236;
  static const double ringStroke    = 12;
  static const double ringPhoto     = 168;
  static const double shadowBlur    = 18;
  static const double shadowY       = 6;
  static const double riseOffset    = 18;
  static const double bobOffset     = 6;
  static const double popFrom       = 0.85;
  static const double pressScale    = 0.97;
  static const double bubbleMaxRatio = 0.8;
  static const double dotSize       = 7;
}
