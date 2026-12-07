import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';

/// Sur grand écran (tablette, ordinateur), l'app s'affiche dans une colonne
/// centrée de la largeur d'un téléphone, sur fond noir.
class PhoneColumn extends StatelessWidget {
  const PhoneColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width <= MsSize.appMaxWidth) return child;
    return ColoredBox(
      color: MsColors.black,
      child: Center(
        child: SizedBox(
          width: MsSize.appMaxWidth,
          // Les écrans (feuilles du bas, bulles du chat…) voient la largeur de la colonne.
          child: MediaQuery(data: mq.copyWith(size: Size(MsSize.appMaxWidth, mq.size.height)), child: child),
        ),
      ),
    );
  }
}
