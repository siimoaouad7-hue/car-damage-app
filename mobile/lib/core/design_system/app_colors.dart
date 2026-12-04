import 'package:flutter/material.dart';

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.bg, required this.fg, required this.muted,
    required this.second, required this.line, required this.ring,
    required this.strong, required this.soft, required this.accent,
    required this.glow, required this.eyebrow, required this.btnBg,
    required this.btnFg, required this.panel, required this.sel,
    required this.accentUi, required this.scrim,
  });

  final Color bg, fg, muted, second, line, ring;
  final Color strong, soft, accent, glow;
  final Color eyebrow, btnBg, btnFg, panel, sel, accentUi, scrim;

  static const errorText = Color(0xFFE53935);
  static const errorBg   = Color(0xFFFFEBEE);

  // Affichage des dégâts (écran d'estimation uniquement)
  static const damageSevere   = Color(0xFFE53935);
  static const damageModerate = Color(0xFFE08A1E);
  static const damageLight    = Color(0xFF5E8C6A);

  // Ombre du panneau de menu (identique en clair et en sombre)
  static const menuShadow = Color(0x461C1819);

  static const light = AppColorScheme(
    bg:       Color(0xFFEEEAE6),
    fg:       Color(0xFF241418),
    muted:    Color(0xFF645659),
    second:   Color(0xFF3E2A2F),
    line:     Color(0xFFDDD5CF),
    ring:     Color(0xFFD3C9C2),
    strong:   Color(0xFF241418),
    soft:     Color(0xFF8A7D7F),
    accent:   Color(0xFF7A1F33),
    glow:     Color(0x127A1F33),
    eyebrow:  Color(0xFF7A1F33),
    btnBg:    Color(0xFF7A1F33),
    btnFg:    Color(0xFFFFFFFF),
    panel:    Color(0xFFFFFFFF),
    sel:      Color(0xFFE6E0DB),
    accentUi: Color(0xFF7A1F33),
    scrim:    Color(0x2E241418),
  );

  static const dark = AppColorScheme(
    bg:       Color(0xFF18161A),
    fg:       Color(0xFFF1ECE8),
    muted:    Color(0xFFA69EA0),
    second:   Color(0xFFD3CCCD),
    line:     Color(0xFF2A262B),
    ring:     Color(0xFF332E34),
    strong:   Color(0xFFEBE5E1),
    soft:     Color(0xFF8A8285),
    accent:   Color(0xFFD08E9C),
    glow:     Color(0x1FD08E9C),
    eyebrow:  Color(0xFFD08E9C),
    btnBg:    Color(0xFFF1ECE8),
    btnFg:    Color(0xFF18161A),
    panel:    Color(0xFF1F1C21),
    sel:      Color(0xFF2B272D),
    accentUi: Color(0xFFD08E9C),
    scrim:    Color(0x8C000000),
  );

  static AppColorScheme of(BuildContext context) =>
      Theme.of(context).extension<AppColorScheme>() ?? light;

  @override
  AppColorScheme copyWith({
    Color? bg, Color? fg, Color? muted, Color? second, Color? line,
    Color? ring, Color? strong, Color? soft, Color? accent, Color? glow,
    Color? eyebrow, Color? btnBg, Color? btnFg, Color? panel, Color? sel,
    Color? accentUi, Color? scrim,
  }) => AppColorScheme(
    bg: bg ?? this.bg, fg: fg ?? this.fg, muted: muted ?? this.muted,
    second: second ?? this.second, line: line ?? this.line, ring: ring ?? this.ring,
    strong: strong ?? this.strong, soft: soft ?? this.soft, accent: accent ?? this.accent,
    glow: glow ?? this.glow, eyebrow: eyebrow ?? this.eyebrow, btnBg: btnBg ?? this.btnBg,
    btnFg: btnFg ?? this.btnFg, panel: panel ?? this.panel, sel: sel ?? this.sel,
    accentUi: accentUi ?? this.accentUi, scrim: scrim ?? this.scrim,
  );

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other == null) return this;
    return AppColorScheme(
      bg: Color.lerp(bg, other.bg, t)!, fg: Color.lerp(fg, other.fg, t)!,
      muted: Color.lerp(muted, other.muted, t)!, second: Color.lerp(second, other.second, t)!,
      line: Color.lerp(line, other.line, t)!, ring: Color.lerp(ring, other.ring, t)!,
      strong: Color.lerp(strong, other.strong, t)!, soft: Color.lerp(soft, other.soft, t)!,
      accent: Color.lerp(accent, other.accent, t)!, glow: Color.lerp(glow, other.glow, t)!,
      eyebrow: Color.lerp(eyebrow, other.eyebrow, t)!, btnBg: Color.lerp(btnBg, other.btnBg, t)!,
      btnFg: Color.lerp(btnFg, other.btnFg, t)!, panel: Color.lerp(panel, other.panel, t)!,
      sel: Color.lerp(sel, other.sel, t)!, accentUi: Color.lerp(accentUi, other.accentUi, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}
