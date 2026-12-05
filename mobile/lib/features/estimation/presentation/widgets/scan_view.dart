import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';

/// Écran d'analyse plein bleu : la photo dans un anneau safran qui tourne,
/// une étoile zellige qui pivote lentement et des phrases qui défilent.
/// Pas de faux pourcentage : l'anneau indique seulement que ça travaille.
class ScanView extends StatefulWidget {
  const ScanView({super.key, required this.preview});
  final Uint8List? preview;

  @override
  State<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<ScanView> with TickerProviderStateMixin {
  late final _arc = AnimationController(vsync: this, duration: AppInteriorDurations.scanArc);
  late final _spin = AnimationController(vsync: this, duration: AppInteriorDurations.scanSpin);
  Timer? _timer;
  int _phrase = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionEnabled(context)) {
      if (!_arc.isAnimating) _arc.repeat();
      if (!_spin.isAnimating) _spin.repeat();
      _timer ??= Timer.periodic(AppInteriorDurations.phrase, (_) => setState(() => _phrase = (_phrase + 1) % 3));
    } else {
      _arc.value = 0.25;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _arc.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final phrases = [l.scanPhrase1, l.scanPhrase2, l.scanPhrase3];
    const size = AppInteriorLayout.ringSize;
    return ColoredBox(
      color: m.hero,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RotationTransition(
                      turns: _arc,
                      child: CustomPaint(
                        size: const Size.square(size),
                        painter: _RingPainter(track: m.onHero.withValues(alpha: 0.18), arc: m.saffron),
                      ),
                    ),
                    RotationTransition(
                      turns: _spin,
                      child: Icon(Icons.auto_awesome_outlined, size: size, color: m.onHero.withValues(alpha: 0.08)),
                    ),
                    ClipOval(
                      child: SizedBox.square(
                        dimension: AppInteriorLayout.ringPhoto,
                        child: widget.preview != null
                            ? Image.memory(widget.preview!, fit: BoxFit.cover)
                            : Icon(Icons.directions_car_outlined, size: AppIconSize.xl, color: m.saffron),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.h40),
              AnimatedSwitcher(
                duration: motionEnabled(context) ? AppInteriorDurations.fade : Duration.zero,
                child: Text(
                  phrases[_phrase],
                  key: ValueKey(_phrase),
                  textAlign: TextAlign.center,
                  style: AppInteriorText.headline(context).copyWith(color: m.onHero),
                ),
              ),
              const SizedBox(height: AppSpacing.tight),
              Text(l.scanSubtitle, style: AppInteriorText.body(context, color: m.onHero.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.track, required this.arc});
  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    const w = AppInteriorLayout.ringStroke;
    final rect = (Offset.zero & size).deflate(w / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 0.6, false,
        base..color = arc..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.track != track || old.arc != arc;
}
