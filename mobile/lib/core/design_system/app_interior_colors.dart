import 'package:flutter/material.dart';

/// Palette « Majorelle » de l'intérieur de l'app (après connexion) :
/// bleu Majorelle, safran, terracotta, encre et crème.
/// Les écrans la lisent via [AppInteriorColors.of] : aucune couleur en dur.
@immutable
class AppInteriorColors extends ThemeExtension<AppInteriorColors> {
  const AppInteriorColors({
    required this.canvas, required this.surface, required this.line,
    required this.ink, required this.inkSoft,
    required this.hero, required this.onHero,
    required this.saffron, required this.onSaffron,
    required this.terracotta, required this.onTerracotta,
    required this.deep, required this.onDeep, required this.shadow,
    required this.severeTint, required this.severeInk,
    required this.moderateTint, required this.moderateInk,
    required this.lightTint, required this.lightInk,
    required this.infoTint, required this.infoInk,
  });

  /// Fond de page (crème) et cartes (blanc).
  final Color canvas, surface, line;
  /// Texte principal et secondaire.
  final Color ink, inkSoft;
  /// Bleu Majorelle : carte principale, bulles de l'utilisateur.
  final Color hero, onHero;
  /// Safran : badges, bouton d'action, anneau d'analyse.
  final Color saffron, onSaffron;
  /// Terracotta : troisième accent (tuiles, surtitres).
  final Color terracotta, onTerracotta;
  /// Carte du total (encre profonde).
  final Color deep, onDeep;
  final Color shadow;
  /// Pastilles des pièces selon la gravité (fond / texte).
  final Color severeTint, severeInk, moderateTint, moderateInk, lightTint, lightInk;
  final Color infoTint, infoInk;

  static const light = AppInteriorColors(
    canvas: Color(0xFFF6F1E7), surface: Color(0xFFFFFFFF), line: Color(0xFFE8E1D3),
    ink: Color(0xFF16194A), inkSoft: Color(0xFF4B4F7A),
    hero: Color(0xFF2B3FD1), onHero: Color(0xFFFFFFFF),
    saffron: Color(0xFFF2B634), onSaffron: Color(0xFF16194A),
    terracotta: Color(0xFFC8553D), onTerracotta: Color(0xFFFFFFFF),
    deep: Color(0xFF16194A), onDeep: Color(0xFFFFFFFF), shadow: Color(0x1416194A),
    severeTint: Color(0xFFFBE3DD), severeInk: Color(0xFFA8432F),
    moderateTint: Color(0xFFFDF1D6), moderateInk: Color(0xFF8A6312),
    lightTint: Color(0xFFE2F0E6), lightInk: Color(0xFF2F6B45),
    infoTint: Color(0xFFE3E7FB), infoInk: Color(0xFF2B3FD1),
  );

  static const dark = AppInteriorColors(
    canvas: Color(0xFF0F1130), surface: Color(0xFF1A1D47), line: Color(0xFF2A2E5C),
    ink: Color(0xFFF6F1E7), inkSoft: Color(0xFFB3B5D6),
    hero: Color(0xFF3A4FE0), onHero: Color(0xFFFFFFFF),
    saffron: Color(0xFFF2B634), onSaffron: Color(0xFF16194A),
    terracotta: Color(0xFFD9694F), onTerracotta: Color(0xFFFFFFFF),
    deep: Color(0xFF23286E), onDeep: Color(0xFFFFFFFF), shadow: Color(0x40000000),
    severeTint: Color(0xFF4A2A2E), severeInk: Color(0xFFF2A595),
    moderateTint: Color(0xFF4A3B1E), moderateInk: Color(0xFFF2C46A),
    lightTint: Color(0xFF1F3D2E), lightInk: Color(0xFF8FD1A5),
    infoTint: Color(0xFF26306E), infoInk: Color(0xFFAEB8FF),
  );

  static AppInteriorColors of(BuildContext context) =>
      Theme.of(context).extension<AppInteriorColors>() ?? light;

  @override
  AppInteriorColors copyWith() => this;

  @override
  AppInteriorColors lerp(AppInteriorColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppInteriorColors(
      canvas: l(canvas, other.canvas), surface: l(surface, other.surface), line: l(line, other.line),
      ink: l(ink, other.ink), inkSoft: l(inkSoft, other.inkSoft),
      hero: l(hero, other.hero), onHero: l(onHero, other.onHero),
      saffron: l(saffron, other.saffron), onSaffron: l(onSaffron, other.onSaffron),
      terracotta: l(terracotta, other.terracotta), onTerracotta: l(onTerracotta, other.onTerracotta),
      deep: l(deep, other.deep), onDeep: l(onDeep, other.onDeep), shadow: l(shadow, other.shadow),
      severeTint: l(severeTint, other.severeTint), severeInk: l(severeInk, other.severeInk),
      moderateTint: l(moderateTint, other.moderateTint), moderateInk: l(moderateInk, other.moderateInk),
      lightTint: l(lightTint, other.lightTint), lightInk: l(lightInk, other.lightInk),
      infoTint: l(infoTint, other.infoTint), infoInk: l(infoInk, other.infoInk),
    );
  }
}
