import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Écran 7 — Analyse (sombre) : la photo balayée par la ligne or et 4 étapes.
/// Les 3 premières avancent au rythme d'un minuteur (le serveur ne donne pas
/// sa progression) ; « Estimation prête » s'allume seulement quand [ready]
/// passe à vrai, puis [onReadyShown] est appelé après un court instant.
class AnalysisView extends StatefulWidget {
  const AnalysisView({super.key, required this.preview, this.ready = false, this.onReadyShown});

  final Uint8List? preview;
  final bool ready;
  final VoidCallback? onReadyShown;

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  static const _lastTimed = 2; // dernière étape atteinte par le minuteur
  int _current = 1; // l'étape 0 (photo reçue) est faite d'emblée
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(MsDurations.analysisStep, (t) {
      if (_current >= _lastTimed) return t.cancel();
      setState(() => _current++);
    });
    if (widget.ready) _finish();
  }

  @override
  void didUpdateWidget(AnalysisView old) {
    super.didUpdateWidget(old);
    if (widget.ready && !old.ready) _finish();
  }

  void _finish() {
    _timer?.cancel();
    _timer = Timer(MsDurations.readyHold, () => widget.onReadyShown?.call());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final steps = [l.analysisStep1, l.analysisStep2, l.analysisStep3, l.analysisReady];
    final current = widget.ready ? steps.length : _current;
    return ColoredBox(
      color: MsColors.black,
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.all(MsSize.screenPadding), children: [
          const Center(child: MsLogo()),
          const SizedBox(height: MsSize.xl),
          Container(
            height: MsSize.analysisPhoto,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: MsColors.scrim, borderRadius: BorderRadius.circular(MsSize.radiusLg)),
            child: Stack(fit: StackFit.expand, children: [
              if (widget.preview != null) Image.memory(widget.preview!, fit: BoxFit.cover),
              const Padding(padding: EdgeInsets.all(MsSize.lg), child: GoldCorners()),
              if (!widget.ready) const ScanLine(),
            ]),
          ),
          const SizedBox(height: MsSize.xl),
          Text(l.analysisTitle, style: MsText.title(context, color: MsColors.white)),
          const SizedBox(height: MsSize.lg),
          for (var i = 0; i < steps.length; i++) _Step(label: steps[i], done: i < current, active: i == current),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.done, required this.active});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Widget mark = done
        ? const Icon(Icons.check_circle_rounded, color: MsColors.gold, size: MsSize.icon)
        : active
            ? const MsPulse(child: Icon(Icons.circle, color: MsColors.gold, size: MsSize.icon))
            : const Icon(Icons.circle_outlined, color: MsColors.onDarkBorder, size: MsSize.icon);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MsSize.sm),
      child: Row(children: [
        mark,
        const SizedBox(width: MsSize.md),
        Expanded(
          child: Text(label,
              style: MsText.body(context, color: done || active ? MsColors.white : MsColors.onDarkMuted)),
        ),
      ]),
    );
  }
}
