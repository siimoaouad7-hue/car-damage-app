import 'package:flutter/material.dart';
import 'app_interior_colors.dart';

/// Polices de l'intérieur de l'app.
/// Readex Pro (latin + arabe) remplacera ces familles dès que ses fichiers
/// seront ajoutés dans assets/fonts : un seul endroit à changer.
abstract final class AppFonts {
  static const interiorLatin = 'Inter';
  static const interiorArabic = 'IBMPlexSansArabic';
}

/// Styles de texte de l'intérieur (style Majorelle). En arabe : jamais
/// d'espacement de lettres, interligne plus aéré.
class AppInteriorText {
  AppInteriorText._();

  static bool _ar(BuildContext c) => Localizations.maybeLocaleOf(c)?.languageCode == 'ar';

  static TextStyle _base(BuildContext c, double size, FontWeight w,
      {double? spacing, double? height, Color? color}) {
    final ar = _ar(c);
    return TextStyle(
      fontFamily: ar ? AppFonts.interiorArabic : AppFonts.interiorLatin,
      fontSize: size,
      fontWeight: w,
      letterSpacing: ar ? 0 : spacing,
      height: ar ? (height ?? 1.3) + 0.15 : height,
      color: color ?? AppInteriorColors.of(c).ink,
    );
  }

  /// 46 px fin : montant total.
  static TextStyle display(BuildContext c, {Color? color}) => _base(
        c, 46, FontWeight.w300, spacing: -0.9, height: 1.05, color: color,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// 28 px : titre de la carte principale.
  static TextStyle hero(BuildContext c, {Color? color}) =>
      _base(c, 28, FontWeight.w600, spacing: -0.4, height: 1.15, color: color);

  /// 26 px : salutation et titres de page.
  static TextStyle title(BuildContext c) =>
      _base(c, 26, FontWeight.w600, spacing: -0.3, height: 1.2);

  /// 20 px : titre de section.
  static TextStyle headline(BuildContext c) =>
      _base(c, 20, FontWeight.w600, spacing: -0.2, height: 1.25);

  /// 15 px semi-gras : intitulé d'une carte.
  static TextStyle item(BuildContext c, {Color? color}) =>
      _base(c, 15, FontWeight.w600, height: 1.3, color: color);

  /// 15 px : texte courant.
  static TextStyle body(BuildContext c, {Color? color}) =>
      _base(c, 15, FontWeight.w400, height: 1.5, color: color);

  /// 13 px : légendes.
  static TextStyle caption(BuildContext c, {Color? color}) => _base(
      c, 13, FontWeight.w400, height: 1.35, color: color ?? AppInteriorColors.of(c).inkSoft);

  /// 12 px semi-gras : badges et pastilles.
  static TextStyle badge(BuildContext c, {Color? color}) =>
      _base(c, 12, FontWeight.w600, height: 1.2, color: color);

  /// 15 px semi-gras, sans couleur : boutons.
  static TextStyle button(BuildContext c) {
    final s = _base(c, 15, FontWeight.w600, spacing: 0.1, height: 1.2);
    return TextStyle(
      fontFamily: s.fontFamily, fontSize: s.fontSize, fontWeight: s.fontWeight,
      letterSpacing: s.letterSpacing, height: s.height,
    );
  }

  /// 15 px semi-gras à chiffres alignés : prix d'une ligne.
  static TextStyle price(BuildContext c, {Color? color}) =>
      item(c, color: color).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
