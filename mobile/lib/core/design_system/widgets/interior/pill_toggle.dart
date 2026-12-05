import 'package:flutter/material.dart';
import '../../app_durations.dart';
import '../../app_interior_colors.dart';
import '../../app_interior_text.dart';
import '../../app_spacing.dart';
import 'motion.dart';

/// Sélecteur à deux choix en pilule ; la pastille safran glisse de l'un à
/// l'autre. Prévu pour un fond sombre (carte du total).
class PillToggle extends StatelessWidget {
  const PillToggle({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final (String, String) labels;
  final int selected; // 0 ou 1
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    final duration = motionEnabled(context) ? AppInteriorDurations.toggle : Duration.zero;
    return Container(
      height: AppSpacing.toggleHeight + AppSpacing.sm,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: m.onDeep.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: selected == 0 ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: m.saffron,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(
              children: [
                for (final (i, label) in [labels.$1, labels.$2].indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == selected,
                      child: Pressable(
                        onTap: () => onChanged(i),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: duration,
                            style: AppInteriorText.button(context).copyWith(
                              fontSize: 14,
                              color: i == selected ? m.onSaffron : m.onDeep,
                            ),
                            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
