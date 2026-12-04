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
