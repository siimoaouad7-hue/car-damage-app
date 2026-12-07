import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/zellige.dart';
import '../../../../core/design_system/widgets/showroom_painter.dart';

/// Plateau showroom + voiture vue de dessus animée.
class SplashShowroom extends StatefulWidget {
  const SplashShowroom({super.key});

  @override
  State<SplashShowroom> createState() => _SplashShowroomState();
}

class _SplashShowroomState extends State<SplashShowroom>
    with TickerProviderStateMixin {
  late final AnimationController _platCtrl;
  late final AnimationController _drawCtrl;
  late final AnimationController _spinCtrl;
  late final Animation<double> _drawAnim;

  @override
  void initState() {
    super.initState();
    _platCtrl = AnimationController(vsync: this, duration: AppDurations.platSpin);
    _drawCtrl = AnimationController(vsync: this, duration: AppDurations.carDraw);
    _spinCtrl = AnimationController(vsync: this, duration: AppDurations.carSpin);
    _drawAnim = CurvedAnimation(
      parent: _drawCtrl,
      curve: const Cubic(0.6, 0.0, 0.2, 1.0),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    final noAnim = MediaQuery.of(context).disableAnimations;
    if (noAnim) {
      _drawCtrl.value = 1.0;
      return;
    }
    _platCtrl.repeat();
    Future.delayed(AppDurations.carDrawDelay, () {
      if (!mounted) return;
      _drawCtrl.forward().then((_) {
        Future.delayed(AppDurations.carSpinDelay, () {
          if (mounted) _spinCtrl.repeat();
        });
      });
    });
  }

  @override
  void dispose() {
    _platCtrl.dispose();
    _drawCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Hero(
      tag: AppHeroTags.showroom,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ZelligeDisc(starColor: c.accent, ringColor: c.accentUi),
          Positioned.fill(
            child: AnimatedBuilder(
      animation: Listenable.merge([_platCtrl, _drawAnim, _spinCtrl]),
      builder: (_, __) => CustomPaint(
        painter: ShowroomPainter(
          colors: c,
          platAngle: _platCtrl.value * 2 * math.pi,
          carDraw: _drawAnim.value,
          carSpin: _spinCtrl.value * 2 * math.pi,
        ),
      ),
            ),
          ),
        ],
      ),
    );
  }
}
