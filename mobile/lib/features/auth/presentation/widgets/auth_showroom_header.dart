import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/zellige.dart';
import '../../../../core/design_system/widgets/showroom_painter.dart';

/// Version réduite du plateau de l'accueil : cadran gradué qui tourne
/// lentement, voiture en trait fin. Partage la transition Hero avec
/// l'accueil pour que l'utilisateur garde le même « objet » sous les yeux.
class AuthShowroomHeader extends StatefulWidget {
  const AuthShowroomHeader({super.key, this.size = AppAuthLayout.plateauSize});

  final double size;

  @override
  State<AuthShowroomHeader> createState() => _AuthShowroomHeaderState();
}

class _AuthShowroomHeaderState extends State<AuthShowroomHeader>
    with TickerProviderStateMixin {
  late final AnimationController _dial =
      AnimationController(vsync: this, duration: AppDurations.platSpin);
  late final AnimationController _car =
      AnimationController(vsync: this, duration: AppDurations.carSpin);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _dial.stop();
      _car.stop();
    } else if (!_dial.isAnimating) {
      _dial.repeat();
      _car.repeat();
    }
  }

  @override
  void dispose() {
    _dial.dispose();
    _car.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Center(
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: Hero(
            tag: AppHeroTags.showroom,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ZelligeDisc(starColor: c.accent, ringColor: c.accentUi),
                Positioned.fill(
                  child: AnimatedBuilder(
              animation: Listenable.merge([_dial, _car]),
              builder: (_, __) => CustomPaint(
                painter: ShowroomPainter(
                  colors: c,
                  platAngle: _dial.value * 2 * math.pi,
                  carDraw: 1,
                  carSpin: _car.value * 2 * math.pi,
                ),
              ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
