import 'package:flutter/material.dart';
import '../../app_durations.dart';
import '../../app_spacing.dart';

/// Faux si l'utilisateur a demandé moins d'animations (accessibilité) :
/// chaque animation de l'intérieur s'affiche alors directement à sa fin.
bool motionEnabled(BuildContext context) => !MediaQuery.of(context).disableAnimations;

/// Contrôleur commun : joue une fois après [delay], ou saute à la fin.
mixin _EntranceController<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  Duration get delay;
  Duration get duration;
  late final AnimationController ctrl =
      AnimationController(vsync: this, duration: delay + duration);

  Animation<double> curved(Curve curve) => CurvedAnimation(
        parent: ctrl,
        curve: Interval(delay.inMilliseconds / ctrl.duration!.inMilliseconds, 1, curve: curve),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!motionEnabled(context)) {
      ctrl.value = 1;
    } else if (ctrl.isDismissed) {
      ctrl.forward();
    }
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }
}

/// Fondu montant (cartes d'une liste, avec décalage via [delay]).
class RiseIn extends StatefulWidget {
  const RiseIn({super.key, required this.child, this.delay = Duration.zero});

  /// Décalage du n-ième élément d'une liste.
  // ignore: prefer_const_constructors_in_immutables — le délai est calculé.
  RiseIn.indexed(int index, {super.key, required this.child})
      : delay = AppInteriorDurations.stagger * index;

  final Widget child;
  final Duration delay;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn>
    with SingleTickerProviderStateMixin, _EntranceController {
  @override
  Duration get delay => widget.delay;
  @override
  Duration get duration => AppInteriorDurations.rise;
  late final _a = curved(Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Opacity(
          opacity: _a.value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, AppInteriorLayout.riseOffset * (1 - _a.value)),
            child: child,
          ),
        ),
      );
}

/// Apparition avec léger rebond (carte principale, total).
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn>
    with SingleTickerProviderStateMixin, _EntranceController {
  @override
  Duration get delay => widget.delay;
  @override
  Duration get duration => AppInteriorDurations.pop;
  late final _scale = curved(Curves.easeOutBack);
  late final _fade = curved(Curves.easeOut);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctrl,
        child: widget.child,
        builder: (_, child) => Opacity(
          opacity: _fade.value.clamp(0, 1),
          child: Transform.scale(
            scale: AppInteriorLayout.popFrom + (1 - AppInteriorLayout.popFrom) * _scale.value,
            child: child,
          ),
        ),
      );
}

/// Flottement lent de haut en bas (icône de voiture).
class Bob extends StatefulWidget {
  const Bob({super.key, required this.child});
  final Widget child;

  @override
  State<Bob> createState() => _BobState();
}

class _BobState extends State<Bob> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: AppInteriorDurations.bob);
  late final _a = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionEnabled(context)) {
      if (!_ctrl.isAnimating) _ctrl.repeat(reverse: true);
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
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -AppInteriorLayout.bobOffset * _a.value),
          child: child,
        ),
      );
}

/// Zone tactile qui s'enfonce légèrement à l'appui. Accessible : bouton
/// annoncé avec [semanticLabel], curseur main sur le web.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: () => _set(false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down && motionEnabled(context) ? AppInteriorLayout.pressScale : 1,
            duration: AppInteriorDurations.press,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
