import 'package:flutter/material.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Lien de bas de page « Déjà un compte ? Se connecter » (zone tactile 48).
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
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppAuthLayout.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Center(
                widthFactor: 1,
                child: Text.rich(TextSpan(
                  style: AppTextStyles.caption(context),
                  children: [
                    TextSpan(text: text),
                    TextSpan(text: linkText, style: AppTextStyles.captionLink(context)),
                  ],
                )),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
