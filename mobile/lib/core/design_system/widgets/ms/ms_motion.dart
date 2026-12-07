import 'package:flutter/material.dart';
import '../../ms_theme.dart';

/// Pulsation douce (opacité) en boucle : point or, cadre du scanner, étape
/// en cours. Immobile si les animations sont réduites.
class MsPulse extends StatefulWidget {
  const MsPulse({super.key, required this.child, this.minOpacity = 0.35});

  final Widget child;
  final double minOpacity;

  @override
  State<MsPulse> createState() => _MsPulseState();
}

class _MsPulseState extends State<MsPulse> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: MsDurations.pulse);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    msMotion(context) ? _ctrl.repeat(reverse: true) : _ctrl.value = 0;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 1.0, end: widget.minOpacity)
            .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut)),
        child: widget.child,
      );
}

/// Photo en plein cadre avec un zoom lent (1,12 → 1 par défaut), une seule fois.
class SlowZoomImage extends StatelessWidget {
  const SlowZoomImage({
    super.key,
    required this.asset,
    this.from = 1.12,
    this.duration = MsDurations.slowZoom,
    this.alignment = Alignment.center,
  });

  final String asset;
  final double from;
  final Duration duration;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(asset, fit: BoxFit.cover, alignment: alignment);
    if (!msMotion(context)) return image;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: image,
    );
  }
}

/// Fait entrer ses enfants un par un, en fondu + léger glissement vers le
/// haut (écrans clairs). Tout est affiché d'emblée si les animations sont réduites.
class MsCascade extends StatefulWidget {
  const MsCascade({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<MsCascade> createState() => _MsCascadeState();
}

class _MsCascadeState extends State<MsCascade> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: MsDurations.cascadeItem + MsDurations.cascadeStagger * widget.children.length,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!msMotion(context)) {
      _ctrl.value = 1;
    } else if (_ctrl.isDismissed) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Animation<double> _item(int i) {
    final total = _ctrl.duration!.inMilliseconds;
    final start = MsDurations.cascadeStagger.inMilliseconds * i / total;
    final end = start + MsDurations.cascadeItem.inMilliseconds / total;
    return CurvedAnimation(
      parent: _ctrl,
      curve: Interval(start.clamp(0, 1), end.clamp(0, 1), curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: widget.crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.children.length; i++)
            _FadeUp(animation: _item(i), child: widget.children[i]),
        ],
      );
}

class _FadeUp extends AnimatedWidget {
  const _FadeUp({required Animation<double> animation, required this.child})
      : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final v = (listenable as Animation<double>).value;
    return Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, MsSize.cascadeOffset * (1 - v)), child: child),
    );
  }
}
