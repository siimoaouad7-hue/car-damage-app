class AppDurations {
  AppDurations._();

  static const hover      = Duration(milliseconds: 180);
  static const focus      = Duration(milliseconds: 200);
  static const switchAnim = Duration(milliseconds: 300);
  static const entry      = Duration(milliseconds: 700);

  // Splash — plateau showroom
  static const platSpin   = Duration(seconds: 90);

  // Splash — dessin de la voiture
  static const carDrawDelay  = Duration(milliseconds: 300);
  static const carDraw       = Duration(milliseconds: 1800);
  static const carSpinDelay  = Duration(seconds: 2);
  static const carSpin       = Duration(seconds: 40);

  // Splash — fondu des textes
  static const textFade       = Duration(milliseconds: 700);
  static const textFadeStart  = Duration(milliseconds: 1200);
  static const textStagger    = Duration(milliseconds: 150);
  static const textFadeTotal  = Duration(milliseconds: 2400);

  // Formulaires (connexion / inscription) : entrée en cascade des éléments
  static const formItemFade = Duration(milliseconds: 520);
  static const formStagger  = Duration(milliseconds: 70);

  // Menu
  static const menuIn  = Duration(milliseconds: 250);
  static const bgLoop  = Duration(seconds: 14);
}

/// Animations de l'intérieur (style Majorelle) : douces, jamais en boucle
/// rapide. Toutes coupées si l'utilisateur demande moins d'animations.
class AppInteriorDurations {
  AppInteriorDurations._();

  static const pop     = Duration(milliseconds: 650);  // apparition avec léger rebond
  static const rise    = Duration(milliseconds: 520);  // fondu montant
  static const stagger = Duration(milliseconds: 80);   // décalage entre éléments
  static const fade    = Duration(milliseconds: 300);  // changement d'écran
  static const press   = Duration(milliseconds: 140);  // appui sur une carte
  static const toggle  = Duration(milliseconds: 280);  // neuf / occasion, onglets
  static const countUp = Duration(milliseconds: 900);  // compteur du total
  static const bob     = Duration(seconds: 3);         // voiture qui flotte
  static const drift   = Duration(seconds: 9);         // motif zellige qui glisse
  static const scanSpin = Duration(seconds: 14);       // étoile de l'analyse
  static const scanArc  = Duration(milliseconds: 1600); // arc de l'anneau d'analyse
  static const phrase  = Duration(milliseconds: 1900); // phrases de l'analyse
  static const dots    = Duration(milliseconds: 1100); // « en train d'écrire »
}
