import 'package:flutter/material.dart';
import '../../app_durations.dart';
import '../../app_spacing.dart';
import 'motion.dart';

/// Motif zellige (étoile à 8 branches + cercle) qui glisse lentement.
/// Décor pur : ignoré par les lecteurs d'écran.
class AnimatedZellige extends StatefulWidget {
  const AnimatedZellige({
    super.key,
    required this.starColor,
    required this.ringColor,
    this.opacity = AppInteriorLayout.zelligeOpacity,
  });
  final Color starColor;
  final Color ringColor;
  final double opacity;

  @override
  State<AnimatedZellige> createState() => _AnimatedZelligeState();
}

class _AnimatedZelligeState extends State<AnimatedZellige> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: AppInteriorDurations.drift);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionEnabled(context)) {
      if (!_ctrl.isAnimating) _ctrl.repeat();
    } else {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Opacity(
          opacity: widget.opacity,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: ZelligePainter(
                progress: _ctrl,
                starColor: widget.starColor,
                ringColor: widget.ringColor,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      );
}

class ZelligePainter extends CustomPainter {
  ZelligePainter({required this.progress, required this.starColor, required this.ringColor})
      : super(repaint: progress);

  final Animation<double> progress;
  final Color starColor;
  final Color ringColor;

  static const _cell = AppInteriorLayout.zelligeCell;

  /// Étoile du motif, dans une case de 56 × 56 (valeurs de la maquette).
  static Path _star() {
    const k = _cell / 56;
    return Path()
      ..moveTo(28 * k, 4 * k)
      ..lineTo(35 * k, 21 * k)
      ..lineTo(52 * k, 28 * k)
      ..lineTo(35 * k, 35 * k)
      ..lineTo(28 * k, 52 * k)
      ..lineTo(21 * k, 35 * k)
      ..lineTo(4 * k, 28 * k)
      ..lineTo(21 * k, 21 * k)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star();
    final starPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = starColor;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ringColor;
    final shift = -_cell * progress.value;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = shift; x < size.width; x += _cell) {
      for (var y = 0.0; y < size.height; y += _cell) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPath(star, starPaint);
        canvas.drawCircle(const Offset(_cell / 2, _cell / 2), _cell * 5 / 56, ringPaint);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ZelligePainter old) =>
      old.starColor != starColor || old.ringColor != ringColor;
}

/// Touche zellige discrète au centre du plateau showroom (accueil,
/// connexion) : un disque de motif, sous le tracé de la voiture.
class ZelligeDisc extends StatelessWidget {
  const ZelligeDisc({super.key, required this.starColor, required this.ringColor});
  final Color starColor;
  final Color ringColor;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        widthFactor: AppInteriorLayout.zelligeDiscRatio,
        heightFactor: AppInteriorLayout.zelligeDiscRatio,
        child: ClipOval(
          child: AnimatedZellige(
            starColor: starColor,
            ringColor: ringColor,
            opacity: AppInteriorLayout.zelligeDiscOpacity,
          ),
        ),
      );
}
