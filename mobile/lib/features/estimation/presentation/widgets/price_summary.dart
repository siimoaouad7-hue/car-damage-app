import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/format/money_format.dart';

/// Deux cartes : total en pièces neuves / en bonne occasion.
class PriceSummary extends StatelessWidget {
  const PriceSummary({super.key, required this.totalNew, required this.totalUsed});

  final double totalNew;
  final double totalUsed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: _Total(label: l.estimationNewParts, amount: totalNew, accent: true)),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _Total(label: l.estimationUsedParts, amount: totalUsed, accent: false)),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.amount, required this.accent});

  final String label;
  final double amount;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppTextStyles.menuHeader(context)),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              formatMad(context, amount),
              style: AppTextStyles.amount(context)
                  .copyWith(color: accent ? c.accentUi : c.fg),
            ),
          ),
        ],
      ),
    );
  }
}
