import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';

/// Sélecteur Email / Téléphone de l'inscription.
class RegisterMethodToggle extends StatelessWidget {
  const RegisterMethodToggle({
    super.key,
    required this.usePhone,
    required this.labelEmail,
    required this.labelPhone,
    required this.onChanged,
  });

  final bool usePhone;
  final String labelEmail, labelPhone;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Container(
      height: AppSpacing.toggleHeight,
      decoration: BoxDecoration(
        color: c.sel,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          _Tab(label: labelEmail, icon: Icons.alternate_email_rounded,
              active: !usePhone, onTap: () => onChanged(false)),
          _Tab(label: labelPhone, icon: Icons.phone_outlined,
              active: usePhone, onTap: () => onChanged(true)),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.icon, required this.active, required this.onTap});

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.focus,
          margin: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? c.panel : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppIconSize.xs, color: active ? c.fg : c.muted),
              const SizedBox(width: AppSpacing.tight),
              Text(label, style: AppTextStyles.tab(context, active: active)),
            ],
          ),
        ),
      ),
    );
  }
}
