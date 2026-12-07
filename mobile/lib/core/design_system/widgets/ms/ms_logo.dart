import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';
import 'gold_corners.dart';

/// Logo MaScan : un petit cadre de 4 coins or + le nom. Le nom est une
/// marque : il s'écrit toujours de gauche à droite.
class MsLogo extends StatelessWidget {
  const MsLogo({super.key, this.onDark = true});

  static const name = 'MaScan';

  final bool onDark;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: MsSize.logoBox,
              child: GoldCorners(
                length: MsSize.cornerLengthSm,
                color: onDark ? MsColors.gold : MsColors.goldDark,
                child: Center(
                  child: Container(
                    width: MsSize.dot,
                    height: MsSize.dot,
                    decoration: BoxDecoration(
                      color: onDark ? MsColors.gold : MsColors.goldDark,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: MsSize.sm),
            Text(name, style: MsText.logo(color: onDark ? MsColors.white : MsColors.black)),
          ],
        ),
      );
}
