import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Barre du bas : onglet actif en noir avec un point or, les autres estompés.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({super.key, required this.index, required this.onSelected, required this.items});

  final int index;
  final ValueChanged<int> onSelected;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: MsColors.card,
          border: Border(top: BorderSide(color: MsColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: MsSize.navBarHeight,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _Item(icon: items[i].$1, label: items[i].$2, active: i == index, onTap: () => onSelected(i))),
            ]),
          ),
        ),
      );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? MsColors.black : MsColors.textMuted;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: color, size: MsSize.icon),
          const SizedBox(height: MsSize.xs),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: MsText.caption(context, color: color)),
          const SizedBox(height: MsSize.xs),
          AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: MsDurations.fast,
            child: Container(
              width: MsSize.xs,
              height: MsSize.xs,
              decoration: const BoxDecoration(color: MsColors.gold, shape: BoxShape.circle),
            ),
          ),
        ]),
      ),
    );
  }
}
