import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Réglages rapides de l'intérieur : langue, apparence, déconnexion.
Future<void> showSettingsSheet(BuildContext context) {
  final settings = context.read<SettingsCubit>();
  final auth = context.read<AuthBloc>();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppInteriorColors.of(context).canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppInteriorLayout.heroRadius)),
    ),
    builder: (_) => InteriorTheme(
      child: BlocProvider.value(
        value: settings,
        child: _SettingsBody(onLogout: () => auth.add(LogoutRequested())),
      ),
    ),
  );
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({required this.onLogout});
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final cubit = context.read<SettingsCubit>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppInteriorLayout.pagePadding),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, s) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.settingsTitle, style: AppInteriorText.headline(context)),
              const SizedBox(height: AppInteriorLayout.gap),
              Text(l.menuLanguage, style: AppInteriorText.caption(context)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                for (final (code, label) in [('fr', l.langFrench), ('ar', l.langArabic), ('en', l.langEnglish)])
                  _Choice(
                    label: label,
                    selected: s.locale.languageCode == code,
                    onTap: () => cubit.setLocale(Locale(code)),
                  ),
              ]),
              const SizedBox(height: AppInteriorLayout.gap),
              Text(l.menuAppearance, style: AppInteriorText.caption(context)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(spacing: AppSpacing.sm, children: [
                _Choice(label: l.menuLight, selected: s.themeMode != ThemeMode.dark,
                    onTap: () => cubit.setThemeMode(ThemeMode.light)),
                _Choice(label: l.menuDark, selected: s.themeMode == ThemeMode.dark,
                    onTap: () => cubit.setThemeMode(ThemeMode.dark)),
              ]),
              const SizedBox(height: AppInteriorLayout.gap * 1.5),
              Pressable(
                onTap: () {
                  Navigator.of(context).pop();
                  onLogout();
                },
                child: InteriorCard(
                  child: Row(children: [
                    Icon(Icons.logout_rounded, color: m.terracotta, size: AppIconSize.md),
                    const SizedBox(width: AppSpacing.md),
                    Text(l.actionLogout, style: AppInteriorText.item(context, color: m.terracotta)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = AppInteriorColors.of(context);
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: motionEnabled(context) ? AppInteriorDurations.toggle : Duration.zero,
          height: AppSpacing.toggleHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? m.hero : m.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(label, style: AppInteriorText.button(context).copyWith(color: selected ? m.onHero : m.ink)),
        ),
      ),
    );
  }
}
