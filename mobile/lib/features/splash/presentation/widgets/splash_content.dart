import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/app_button.dart';

/// Textes + boutons de l'accueil, avec fondu montant décalé.
class SplashContent extends StatefulWidget {
  const SplashContent({super.key});

  @override
  State<SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<SplashContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  // Fondu montant décalé (prototype) : début à 1,2 s, durée 0,7 s,
  // décalage de 150 ms entre eyebrow, titre, sous-titre et boutons.
  late final Animation<double> _a1, _a2, _a3, _ab;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: AppDurations.textFadeTotal);
    _a1 = _step(0);
    _a2 = _step(1);
    _a3 = _step(2);
    _ab = _step(3);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (MediaQuery.of(context).disableAnimations) {
          _ctrl.value = 1.0;
        } else {
          _ctrl.forward();
        }
      }
    });
  }

  // Intervalle du i-ème élément, normalisé sur textFadeTotal.
  Animation<double> _step(int i) {
    final total = AppDurations.textFadeTotal.inMilliseconds;
    final start = AppDurations.textFadeStart.inMilliseconds +
        i * AppDurations.textStagger.inMilliseconds;
    final end = start + AppDurations.textFade.inMilliseconds;
    return _interval(start / total, end / total);
  }

  Animation<double> _interval(double begin, double end) => CurvedAnimation(
        parent: _ctrl,
        curve: Interval(begin, end, curve: Curves.easeOut),
      );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FadeUp(anim: _a1,
            child: Text(l.splashEyebrow, style: AppTextStyles.eyebrow(context))),
        const SizedBox(height: AppSpacing.md),
        _FadeUp(anim: _a2,
            child: Text(l.splashTitle, style: AppTextStyles.title(context))),
        const SizedBox(height: AppSpacing.md),
        _FadeUp(anim: _a3,
            child: Text(l.splashSub, style: AppTextStyles.body(context))),
        const Spacer(),
        _FadeUp(
          anim: _ab,
          child: Column(
            children: [
              AppPrimaryButton(
                label: l.splashStart,
                onTap: () => context.go('/register'),
              ),
              const SizedBox(height: AppSpacing.buttonGap),
              AppTextButton(
                label: l.splashLogin,
                onTap: () => context.go('/login'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FadeUp extends AnimatedWidget {
  const _FadeUp({required Animation<double> anim, required this.child})
      : super(listenable: anim);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final v = (listenable as Animation<double>).value;
    return Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, AppSpacing.lg * (1 - v)), child: child),
    );
  }
}
