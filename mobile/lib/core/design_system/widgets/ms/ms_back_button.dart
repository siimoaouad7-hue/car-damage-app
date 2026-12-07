import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';

/// Bouton retour rond (flèche retournée automatiquement en arabe).
class MsBackButton extends StatelessWidget {
  const MsBackButton({super.key, required this.onTap, required this.tooltip, this.onDark = false});

  final VoidCallback onTap;
  final String tooltip;
  final bool onDark;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: onDark ? MsColors.scrim : MsColors.card,
          side: BorderSide(color: onDark ? MsColors.onDarkBorder : MsColors.border),
          fixedSize: const Size.square(MsSize.avatar),
        ),
        icon: Icon(Icons.arrow_back_rounded,
            size: MsSize.icon, color: onDark ? MsColors.white : MsColors.black),
      );
}
