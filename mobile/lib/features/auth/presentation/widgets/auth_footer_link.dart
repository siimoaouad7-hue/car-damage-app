import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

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
          borderRadius: BorderRadius.circular(MsSize.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: MsSize.md),
              child: Center(
                widthFactor: 1,
                child: Text.rich(TextSpan(
                  style: MsText.label(context),
                  children: [
                    TextSpan(text: text),
                    TextSpan(text: linkText, style: MsText.label(context, color: MsColors.goldDark)),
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
