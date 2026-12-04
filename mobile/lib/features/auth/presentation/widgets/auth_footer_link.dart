import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';

/// Lien de bas de page « Déjà un compte ? Se connecter » (texte + lien accent).
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.text,
    required this.linkText,
    required this.onTap,
  });

  final String text, linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: c.muted),
            children: [
              TextSpan(text: text),
              TextSpan(text: linkText,
                  style: TextStyle(color: c.accentUi, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
