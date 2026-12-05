import 'package:flutter/material.dart';
import '../../app_durations.dart';
import 'motion.dart';

/// Montant qui « compte » jusqu'à sa valeur (et d'une valeur à l'autre
/// quand on passe de neuf à occasion). Le format reste celui de l'app
/// (intl, MAD), fourni par [format].
class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({super.key, required this.value, required this.format, required this.style});

  final double value;
  final String Function(double) format;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: motionEnabled(context) ? AppInteriorDurations.countUp : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(
          format(v.roundToDouble()),
          style: style,
          // Les lecteurs d'écran annoncent la valeur finale, pas le compteur.
          semanticsLabel: format(value),
        ),
      );
}
