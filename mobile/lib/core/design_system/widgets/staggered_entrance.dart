import 'package:flutter/material.dart';
import '../app_durations.dart';
import '../app_spacing.dart';

/// Fait entrer ses enfants un par un, en fondu montant décalé (même
/// langage que les textes de l'accueil). Respecte « réduire les animations ».
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: AppDurations.formItemFade +
        AppDurations.formStagger * widget.children.length,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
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

  Animation<double> _itemAnimation(int i) {
    final total = _ctrl.duration!.inMilliseconds;
    final start = AppDurations.formStagger.inMilliseconds * i / total;
    final end = start + AppDurations.formItemFade.inMilliseconds / total;
    return CurvedAnimation(
      parent: _ctrl,
      curve: Interval(start, end.clamp(0, 1), curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _FadeUp(animation: _itemAnimation(i), child: widget.children[i]),
      ],
    );
  }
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
      child: Transform.translate(
        offset: Offset(0, AppAuthLayout.entryOffset * (1 - v)),
        child: child,
      ),
    );
  }
}
