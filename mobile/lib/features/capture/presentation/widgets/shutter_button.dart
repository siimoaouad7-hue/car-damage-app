import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Déclencheur : disque blanc cerclé d'or. Estompé si [onTap] est null.
class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.onTap, required this.label});

  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedOpacity(
            opacity: onTap == null ? MsSize.idleOpacity : 1,
            duration: MsDurations.fast,
            child: Container(
              width: MsSize.shutter,
              height: MsSize.shutter,
              padding: const EdgeInsets.all(MsSize.xs + MsSize.shutterRing),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: MsColors.gold, width: MsSize.shutterRing),
              ),
              child: const DecoratedBox(decoration: BoxDecoration(color: MsColors.white, shape: BoxShape.circle)),
            ),
          ),
        ),
      );
}
