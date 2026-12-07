import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Badge posé sur la photo : point or qui pulse + texte.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: MsSize.md, vertical: MsSize.sm),
        decoration: const ShapeDecoration(
          color: MsColors.scrim,
          shape: StadiumBorder(side: BorderSide(color: MsColors.onDarkBorder)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          MsPulse(
            child: Container(
              width: MsSize.dot,
              height: MsSize.dot,
              decoration: const BoxDecoration(color: MsColors.gold, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: MsSize.sm),
          Flexible(child: Text(label, style: MsText.label(context, color: MsColors.white))),
        ]),
      );
}
