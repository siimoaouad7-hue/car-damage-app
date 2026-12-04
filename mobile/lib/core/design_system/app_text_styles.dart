import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static bool _isAr(BuildContext ctx) =>
      Localizations.maybeLocaleOf(ctx)?.languageCode == 'ar';

  static String _body(BuildContext ctx) =>
      _isAr(ctx) ? 'IBMPlexSansArabic' : 'Inter';

  static String _head(BuildContext ctx) =>
      _isAr(ctx) ? 'IBMPlexSansArabic' : 'InterTight';

  // 11 px · w600 · letterSpacing 0.22 em (0 en arabe)
  static TextStyle eyebrow(BuildContext ctx) {
    final ar = _isAr(ctx);
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: _body(ctx), fontSize: 11, fontWeight: FontWeight.w600,
      letterSpacing: ar ? 0 : 2.42, color: c.eyebrow,
    );
  }

  // 30 px · w400 (w500 en arabe) · lh 1.1 (1.4 en arabe)
  static TextStyle title(BuildContext ctx) {
    final ar = _isAr(ctx);
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: _head(ctx), fontSize: 30,
      fontWeight: ar ? FontWeight.w500 : FontWeight.w400,
      letterSpacing: ar ? 0 : -0.6, height: ar ? 1.4 : 1.1,
      color: c.fg,
    );
  }

  // 15 px · lh 1.6 (1.4 en arabe) · couleur muted
  static TextStyle body(BuildContext ctx) {
    final ar = _isAr(ctx);
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: _body(ctx), fontSize: 15,
      height: ar ? 1.4 : 1.6, color: c.muted,
    );
  }

  // 15 px · w600 · letterSpacing 0.04 em (0 en arabe) — sans couleur
  static TextStyle button(BuildContext ctx) {
    final ar = _isAr(ctx);
    return TextStyle(
      fontFamily: _body(ctx), fontSize: 15,
      fontWeight: FontWeight.w600, letterSpacing: ar ? 0 : 0.6,
    );
  }

  // 14 px · w500 · couleur second
  static TextStyle textButton(BuildContext ctx) {
    final c = AppColorScheme.of(ctx);
    return TextStyle(fontFamily: _body(ctx), fontSize: 14, fontWeight: FontWeight.w500, color: c.second);
  }

  // 11 px · w600 · letterSpacing 0.12 em (0 en arabe) — pour en-têtes de menu
  static TextStyle menuHeader(BuildContext ctx) {
    final ar = _isAr(ctx);
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: _body(ctx), fontSize: 11, fontWeight: FontWeight.w600,
      letterSpacing: ar ? 0 : 1.32, color: c.muted,
    );
  }

  // 14 px · w500 — pour items de menu, famille de police passée en paramètre
  static TextStyle menuItem(BuildContext ctx, {String? fontFamily}) {
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: fontFamily ?? _body(ctx), fontSize: 14,
      fontWeight: FontWeight.w500, color: c.fg,
    );
  }

  // 14 px — coche « ✓ » de l'item de menu actif (toujours Inter, couleur accent)
  static TextStyle menuMark(BuildContext ctx) {
    final c = AppColorScheme.of(ctx);
    return TextStyle(fontFamily: 'Inter', fontSize: 14, color: c.accentUi);
  }

  // 13 px — étiquette de champ de formulaire (sans couleur, dépend de l'état focus)
  static TextStyle formLabel(BuildContext ctx) =>
      TextStyle(fontFamily: _body(ctx), fontSize: 13);

  // 15 px · w600 — texte de champ de formulaire
  static TextStyle formInput(BuildContext ctx) {
    final c = AppColorScheme.of(ctx);
    return TextStyle(fontFamily: _body(ctx), fontSize: 15, color: c.fg);
  }

  // 34 px · w800 — titre de page auth (maintenu pour compatibilité de transition)
  static TextStyle pageTitle(BuildContext ctx) {
    final ar = _isAr(ctx);
    final c = AppColorScheme.of(ctx);
    return TextStyle(
      fontFamily: _head(ctx), fontSize: 30,
      fontWeight: ar ? FontWeight.w500 : FontWeight.w400,
      letterSpacing: ar ? 0 : -0.6, height: ar ? 1.4 : 1.1,
      color: c.fg,
    );
  }

  // Logo AUTOSCAN — toujours InterTight, toujours LTR
  static const logo = TextStyle(
    fontFamily: 'InterTight', fontSize: 14,
    fontWeight: FontWeight.w500, letterSpacing: 4.48,
  );
}
