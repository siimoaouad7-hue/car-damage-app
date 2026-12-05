import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../home/presentation/cubit/home_tab_cubit.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';

/// Trois tuiles colorées : historique, conseiller (chat), réglages.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final tabs = context.read<HomeTabCubit>();
    final tiles = [
      (l.navHistory, Icons.history_rounded, m.surface, m.ink, () => tabs.select(HomeTab.history)),
      (l.homeQuickAdvisor, Icons.forum_outlined, m.saffron, m.onSaffron, () => tabs.select(HomeTab.chat)),
      (l.homeQuickSettings, Icons.tune_rounded, m.terracotta, m.onTerracotta, () => showSettingsSheet(context)),
    ];
    return Row(
      children: [
        for (final (i, (label, icon, bg, fg, onTap)) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: AppInteriorLayout.gapSm),
          Expanded(
            child: PopIn(
              delay: AppInteriorDurations.stagger * (i + 2),
              child: Pressable(
                onTap: onTap,
                semanticLabel: label,
                child: InteriorCard(
                  color: bg,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    height: AppInteriorLayout.tileHeight - AppSpacing.lg * 2,
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(icon, color: fg, size: AppIconSize.lg),
                          Text(label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppInteriorText.item(context, color: fg).copyWith(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
