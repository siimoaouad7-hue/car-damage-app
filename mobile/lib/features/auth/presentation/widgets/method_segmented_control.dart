import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../cubit/register_form_state.dart';

/// Sélecteur segmenté Email / Téléphone avec indicateur qui glisse.
/// AlignmentDirectional : l'indicateur part du bon côté en arabe.
class MethodSegmentedControl extends StatelessWidget {
  const MethodSegmentedControl({
    super.key,
    required this.value,
    required this.labelEmail,
    required this.labelPhone,
    required this.onChanged,
  });

  final RegisterMethod value;
  final String labelEmail, labelPhone;
  final ValueChanged<RegisterMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final duration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : AppDurations.switchAnim;
    return Container(
      height: AppAuthLayout.minTapTarget,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.sel,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: value == RegisterMethod.email
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.panel,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(
            children: [
              _Segment(label: labelEmail, icon: Icons.alternate_email_rounded,
                  selected: value == RegisterMethod.email,
                  onTap: () => _select(RegisterMethod.email)),
              _Segment(label: labelPhone, icon: Icons.phone_iphone_rounded,
                  selected: value == RegisterMethod.phone,
                  onTap: () => _select(RegisterMethod.phone)),
            ],
            ),
          ),
        ],
      ),
    );
  }

  void _select(RegisterMethod method) {
    if (method == value) return;
    HapticFeedback.selectionClick();
    onChanged(method);
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.icon,
      required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppIconSize.xs, color: selected ? c.fg : c.muted),
              const SizedBox(width: AppSpacing.tight),
              Text(label, style: AppTextStyles.tab(context, active: selected)),
            ],
          ),
        ),
      ),
    );
  }
}
