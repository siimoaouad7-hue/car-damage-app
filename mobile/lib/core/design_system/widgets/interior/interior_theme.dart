import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// Applique le style « Majorelle » à tout ce qu'il contient (l'intérieur de
/// l'app), en suivant le choix clair / sombre de l'utilisateur.
/// L'accueil public, la connexion et l'inscription gardent leur thème.
class InteriorTheme extends StatelessWidget {
  const InteriorTheme({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Theme(data: dark ? AppTheme.interiorDark : AppTheme.interiorLight, child: child);
  }
}
