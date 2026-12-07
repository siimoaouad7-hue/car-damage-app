import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Trois repères sous le cadre : Lumière (mesurée si [light] existe),
/// Distance et Netteté (conseils fixes).
class ScanHints extends StatelessWidget {
  const ScanHints({super.key, required this.light});

  final Stream<double>? light;

  /// En dessous : image trop sombre (moyenne de luminance 0..1).
  static const _darkBelow = 0.25;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(children: [
      Expanded(
        child: light == null
            ? _Hint(icon: Icons.wb_sunny_outlined, title: l.scanLight, value: l.scanLightTip)
            : StreamBuilder<double>(
                stream: light,
                builder: (_, s) => _Hint(
                  icon: Icons.wb_sunny_outlined,
                  title: l.scanLight,
                  value: !s.hasData ? '…' : (s.data! < _darkBelow ? l.scanLightLow : l.scanLightGood),
                  warn: s.hasData && s.data! < _darkBelow,
                ),
              ),
      ),
      const SizedBox(width: MsSize.sm),
      Expanded(child: _Hint(icon: Icons.straighten_rounded, title: l.scanDistance, value: l.scanDistanceTip)),
      const SizedBox(width: MsSize.sm),
      Expanded(child: _Hint(icon: Icons.center_focus_strong_outlined, title: l.scanSharpness, value: l.scanSharpnessTip)),
    ]);
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.title, required this.value, this.warn = false});

  final IconData icon;
  final String title;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(MsSize.sm),
        decoration: BoxDecoration(
          color: MsColors.scrim,
          borderRadius: BorderRadius.circular(MsSize.md),
          border: Border.all(color: warn ? MsColors.damage : MsColors.onDarkBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: MsSize.lg, color: MsColors.gold),
            const SizedBox(width: MsSize.xs),
            Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: MsText.caption(context, color: MsColors.onDarkMuted))),
          ]),
          const SizedBox(height: MsSize.xs),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: MsText.label(context, color: MsColors.white)),
        ]),
      );
}
