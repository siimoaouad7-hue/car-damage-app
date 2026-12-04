import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import 'theme_mode_icon.dart';

class SplashMenu extends StatelessWidget {
  const SplashMenu({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;

    return Stack(
      children: [
        // fond semi-transparent
        GestureDetector(
          onTap: onClose,
          child: Container(color: c.scrim),
        ),
        // panneau
        PositionedDirectional(
          top: AppSplashLayout.menuTop,
          end: AppSpacing.lg,
          width: AppSplashLayout.menuWidth,
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (ctx, s) => _Panel(
              colors: c,
              l: l,
              settings: s,
              cubit: ctx.read<SettingsCubit>(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.colors, required this.l,
    required this.settings, required this.cubit,
  });

  final AppColorScheme colors;
  final AppLocalizations l;
  final SettingsState settings;
  final SettingsCubit cubit;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.menuIn,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.line),
        boxShadow: const [
          BoxShadow(
            color: AppColorScheme.menuShadow,
            blurRadius: AppSplashLayout.menuShadowBlur,
            offset: Offset(0, AppSplashLayout.menuShadowY),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Langue ──────────────────────────────────────────────────────────
          Text(l.menuLanguage, style: AppTextStyles.menuHeader(context)),
          const SizedBox(height: AppSpacing.sm),
          _LangBtn(label: l.langFrench, langCode: 'fr', active: settings.locale.languageCode == 'fr', colors: colors, cubit: cubit),
          _LangBtn(label: l.langArabic,  langCode: 'ar', active: settings.locale.languageCode == 'ar', colors: colors, cubit: cubit, fontFamily: 'IBMPlexSansArabic'),
          _LangBtn(label: l.langEnglish, langCode: 'en', active: settings.locale.languageCode == 'en', colors: colors, cubit: cubit),
          const SizedBox(height: AppSpacing.sm),
          Divider(color: colors.line, height: 1),
          const SizedBox(height: AppSpacing.sm),
          // ── Apparence ───────────────────────────────────────────────────────
          Text(l.menuAppearance, style: AppTextStyles.menuHeader(context)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: colors.sel,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                _ThemeBtn(label: l.menuDark,  isDark: true,  current: settings.themeMode, colors: colors, cubit: cubit),
                const SizedBox(width: AppSpacing.xs),
                _ThemeBtn(label: l.menuLight, isDark: false, current: settings.themeMode, colors: colors, cubit: cubit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LangBtn extends StatelessWidget {
  const _LangBtn({
    required this.label, required this.langCode, required this.active,
    required this.colors, required this.cubit, this.fontFamily,
  });

  final String label, langCode;
  final bool active;
  final AppColorScheme colors;
  final SettingsCubit cubit;
  final String? fontFamily;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => cubit.setLocale(Locale(langCode)),
      child: Container(
        height: AppSpacing.toggleHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: active ? colors.sel : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm + 1),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label,
                style: AppTextStyles.menuItem(context, fontFamily: fontFamily))),
            if (active) Text('✓', style: AppTextStyles.menuMark(context)),
          ],
        ),
      ),
    );
  }
}

class _ThemeBtn extends StatelessWidget {
  const _ThemeBtn({
    required this.label, required this.isDark, required this.current,
    required this.colors, required this.cubit,
  });

  final String label;
  final bool isDark;
  final ThemeMode current;
  final AppColorScheme colors;
  final SettingsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final on = isDark
        ? current == ThemeMode.dark
        : current == ThemeMode.light;
    final fg = on ? colors.fg : colors.muted;
    return Expanded(
      child: GestureDetector(
        onTap: () => cubit.setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light),
        child: AnimatedContainer(
          duration: AppDurations.focus,
          height: AppSpacing.h40,
          decoration: BoxDecoration(
            color: on ? colors.panel : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ThemeModeIcon(isDark: isDark, color: fg),
              const SizedBox(width: AppSpacing.sm),
              Text(label, style: AppTextStyles.menuItem(context).copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
