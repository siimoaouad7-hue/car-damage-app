import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';

enum MsButtonTone { gold, black, white }

/// Bouton en pilule de 54 de haut. [ready] à faux : estompé mais cliquable
/// (le tap affiche les erreurs du formulaire).
class MsButton extends StatelessWidget {
  const MsButton({
    super.key,
    required this.label,
    required this.onTap,
    this.tone = MsButtonTone.black,
    this.icon,
    this.loading = false,
    this.ready = true,
  });

  final String label;
  final VoidCallback? onTap;
  final MsButtonTone tone;
  final IconData? icon;
  final bool loading;
  final bool ready;

  (Color, Color, BorderSide) get _colors => switch (tone) {
        MsButtonTone.gold => (MsColors.gold, MsColors.black, BorderSide.none),
        MsButtonTone.black => (MsColors.black, MsColors.white, BorderSide.none),
        MsButtonTone.white => (MsColors.white, MsColors.black, const BorderSide(color: MsColors.border)),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = _colors;
    return AnimatedOpacity(
      opacity: ready ? 1 : MsSize.idleOpacity,
      duration: MsDurations.fast,
      child: SizedBox(
        height: MsSize.buttonHeight,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onTap,
            child: Center(
              child: loading
                  ? SizedBox.square(
                      dimension: MsSize.icon,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: MsSize.icon, color: fg),
                          const SizedBox(width: MsSize.sm),
                        ],
                        Flexible(
                          child: Text(label,
                              overflow: TextOverflow.ellipsis, style: MsText.button(context, color: fg)),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lien texte (action secondaire).
class MsLink extends StatelessWidget {
  const MsLink({super.key, required this.label, required this.onTap, this.color = MsColors.goldDark});

  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: MsSize.lg, vertical: MsSize.md),
        ),
        child: Text(label, style: MsText.button(context, color: color)),
      );
}
