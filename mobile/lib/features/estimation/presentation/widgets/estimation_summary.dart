import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../domain/entities/estimation.dart';
import 'part_row.dart';

/// Total qui défile jusqu'au montant, badge de gravité, choix pièces neuves /
/// bonne occasion, pièces et mention « indicative ». Utilisé par le résultat
/// et par le détail de l'historique.
class EstimationSummary extends StatefulWidget {
  const EstimationSummary({super.key, required this.estimation});
  final Estimation estimation;

  @override
  State<EstimationSummary> createState() => _EstimationSummaryState();
}

class _EstimationSummaryState extends State<EstimationSummary> {
  bool _used = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final e = widget.estimation;
    return MsCascade(children: [
      Row(children: [
        Expanded(child: Text(l.resultTotalLabel, style: MsText.label(context))),
        if (e.lines.isNotEmpty) _SeverityBadge(e.lines.map((x) => x.damage.severity).reduce((a, b) => a.index >= b.index ? a : b)),
      ]),
      const SizedBox(height: MsSize.xs),
      TweenAnimationBuilder<double>(
        tween: Tween(end: _used ? e.totalUsed : e.totalNew),
        duration: msMotion(context) ? MsDurations.countUp : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(formatMad(context, v), style: MsText.amount(context)),
        ),
      ),
      const SizedBox(height: MsSize.lg),
      _ModeToggle(
        labels: (l.estimationNewParts, l.estimationUsedParts),
        used: _used,
        onChanged: (v) => setState(() => _used = v),
      ),
      const SizedBox(height: MsSize.xl),
      Text(l.estimationDamages, style: MsText.subtitle(context)),
      const SizedBox(height: MsSize.md),
      if (e.lines.isEmpty)
        Text(l.estimationNoDamage, style: MsText.body(context))
      else
        for (final (i, line) in e.lines.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: MsSize.sm),
            child: PartRow(index: i, line: line, usedParts: _used),
          ),
      const SizedBox(height: MsSize.sm),
      Text(l.resultDisclaimer, style: MsText.caption(context)),
    ]);
  }
}

/// Gravité la plus forte des dégâts détectés.
class _SeverityBadge extends StatelessWidget {
  const _SeverityBadge(this.severity);
  final DamageSeverity severity;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (label, fg, bg) = switch (severity) {
      DamageSeverity.severe => (l.overallSevere, MsColors.damage, MsColors.damageBg),
      DamageSeverity.moderate => (l.overallModerate, MsColors.goldDark, MsColors.card),
      DamageSeverity.light => (l.overallLight, MsColors.open, MsColors.card),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: MsSize.md, vertical: MsSize.xs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MsSize.pill),
        border: Border.all(color: MsColors.border),
      ),
      child: Text(label, style: MsText.label(context, color: fg)),
    );
  }
}

/// Deux segments en pilule : le choix actif est noir.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.labels, required this.used, required this.onChanged});

  final (String, String) labels;
  final bool used;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        height: MsSize.toggleHeight,
        padding: const EdgeInsets.all(MsSize.xs),
        decoration: BoxDecoration(
          color: MsColors.card,
          borderRadius: BorderRadius.circular(MsSize.pill),
          border: Border.all(color: MsColors.border),
        ),
        child: Row(children: [
          for (final (value, label) in [(false, labels.$1), (true, labels.$2)])
            Expanded(
              child: Semantics(
                selected: used == value,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(value),
                  child: AnimatedContainer(
                    duration: msMotion(context) ? MsDurations.fast : Duration.zero,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: used == value ? MsColors.black : MsColors.card,
                      borderRadius: BorderRadius.circular(MsSize.pill),
                    ),
                    child: Text(label,
                        style: MsText.label(context, color: used == value ? MsColors.white : MsColors.textSecondary)),
                  ),
                ),
              ),
            ),
        ]),
      );
}
