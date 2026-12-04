import 'package:flutter/material.dart';
import '../../../../core/design_system/app_text_styles.dart';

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
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Text.rich(
          TextSpan(
            style: AppTextStyles.caption(context),
            children: [
              TextSpan(text: text),
              TextSpan(text: linkText, style: AppTextStyles.captionLink(context)),
            ],
          ),
        ),
      ),
    );
  }
}
