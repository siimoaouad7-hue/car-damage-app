import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Bouton langue « FR · ع · EN » : la langue active est en clair, un tap
/// sur une autre la choisit (mémorisée). Toujours lu de gauche à droite.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.onDark = true});

  final bool onDark;

  static const _codes = [('fr', 'FR'), ('ar', 'ع'), ('en', 'EN')];

  @override
  Widget build(BuildContext context) {
    final active = onDark ? MsColors.white : MsColors.black;
    final idle = onDark ? MsColors.onDarkMuted : MsColors.textMuted;
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) => Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: MsSize.xs),
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: BorderSide(color: onDark ? MsColors.onDarkBorder : MsColors.border),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, (code, label)) in _codes.indexed) ...[
                if (i > 0) Text('·', style: MsText.label(context, color: idle)),
                Semantics(
                  button: true,
                  selected: s.locale.languageCode == code,
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => context.read<SettingsCubit>().setLocale(Locale(code)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: MsSize.sm, vertical: MsSize.sm),
                      child: Text(
                        label,
                        style: MsText.label(context, color: s.locale.languageCode == code ? active : idle),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
