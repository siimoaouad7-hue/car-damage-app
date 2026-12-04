import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_durations.dart';

/// Décor commun à tous les écrans : arcs fins qui tournent lentement en haut,
/// cercles concentriques en bas, ligne horizontale très légère.
/// Même univers « plateau de showroom » que l'accueil ; respecte
/// MediaQuery.disableAnimations.
class AppBackdrop extends StatefulWidget {
  const AppBackdrop({super.key});

  @override
  State<AppBackdrop> createState() => _AppBackdropState();
}

class _AppBackdropState extends State<AppBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: AppDurations.bgLoop);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => CustomPaint(
            painter: _BackdropPainter(_ctrl.value, c),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.t, this.colors);
  final double t;
  final AppColorScheme colors;

  // Géométrie du décor (proportions de l'écran)
  static const _arcCount = 5, _arcRadius = 50.0, _arcStep = 48.0;
  static const _ringCount = 3, _ringRadius = 40.0, _ringStep = 38.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final top = Offset(size.width * 0.9, size.height * 0.08);
    for (var i = 0; i < _arcCount; i++) {
      paint.color = colors.accent.withValues(alpha: 0.04 - i * 0.006);
      canvas.drawArc(
        Rect.fromCircle(center: top, radius: _arcRadius + i * _arcStep),
        (t + i * 0.2) * 2 * math.pi,
        math.pi * 1.4,
        false,
        paint,
      );
    }
    final bottom = Offset(size.width * 0.08, size.height * 0.92);
    paint.color = colors.line.withValues(alpha: 0.5);
    for (var i = 0; i < _ringCount; i++) {
      canvas.drawCircle(bottom, _ringRadius + i * _ringStep, paint);
    }
    final y = size.height * 0.5;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..strokeWidth = 1
        ..shader = LinearGradient(colors: [
          Colors.transparent,
          colors.line.withValues(alpha: 0.6),
          Colors.transparent,
        ]).createShader(Rect.fromLTWH(0, y, size.width, 1)),
    );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.t != t || old.colors != colors;
}
