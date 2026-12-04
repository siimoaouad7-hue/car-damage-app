import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Titre de page (Inter Tight 30) + trait bordeaux + sous-titre.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.pageTitle(context)),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.tight),
          Row(
            children: [
              Container(
                width: AppLayout.accentLineWidth,
                height: AppLayout.accentLineHeight,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(AppLayout.accentLineHeight / 2),
                ),
              ),
              const SizedBox(width: AppLayout.accentGap),
              Flexible(child: Text(subtitle!, style: AppTextStyles.caption(context))),
            ],
          ),
        ],
      ],
    );
  }
}
