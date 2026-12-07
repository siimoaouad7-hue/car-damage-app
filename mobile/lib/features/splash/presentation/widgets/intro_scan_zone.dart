import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Photo de l'atelier en plein écran (couvre l'écran) avec, sur la voiture
/// du pont élévateur, une ligne or qui balaie ; après 2,4 s, 4 coins or se
/// referment sur la voiture avec l'étiquette [doneLabel].
class IntroScanZone extends StatefulWidget {
  const IntroScanZone({super.key, required this.doneLabel});

  final String doneLabel;

  // Taille de la photo et position de la voiture (fractions de la photo).
  static const _imageSize = Size(894, 1600);
  static const _car = Rect.fromLTRB(0.09, 0.545, 0.65, 0.75);
  static const _openInset = -MsSize.xl;

  @override
  State<IntroScanZone> createState() => _IntroScanZoneState();
}

class _IntroScanZoneState extends State<IntroScanZone> {
  Timer? _timer;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!msMotion(context)) {
      _done = true;
    } else {
      _timer ??= Timer(MsDurations.introCornersDelay, () => setState(() => _done = true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Position de la voiture à l'écran, la photo étant affichée en « cover ».
  Rect _carRect(Size box) {
    const img = IntroScanZone._imageSize;
    final s = math.max(box.width / img.width, box.height / img.height);
    final dx = (box.width - img.width * s) / 2, dy = (box.height - img.height * s) / 2;
    const c = IntroScanZone._car;
    final car = Rect.fromLTRB(dx + c.left * img.width * s, dy + c.top * img.height * s,
        dx + c.right * img.width * s, dy + c.bottom * img.height * s);
    // Sur un écran étroit la voiture touche le bord : les coins restent visibles.
    return car.intersect((Offset.zero & box).deflate(MsSize.md));
  }

  @override
  Widget build(BuildContext context) {
    final appDirection = Directionality.of(context);
    return LayoutBuilder(builder: (_, box) {
      final car = _carRect(box.biggest);
      return SlowZoom(
        // La photo est un décor : la marque reste à gauche, même en arabe.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(MsImages.introWorkshop, fit: BoxFit.cover),
            Positioned.fromRect(
              rect: car,
              child: Stack(clipBehavior: Clip.none, children: [
                const ScanLine(),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: _done ? 0 : IntroScanZone._openInset),
                  duration: MsDurations.cornersClose,
                  curve: Curves.easeOutCubic,
                  builder: (_, inset, __) => AnimatedOpacity(
                    opacity: _done ? 1 : 0,
                    duration: MsDurations.cornersClose,
                    child: GoldCorners(inset: inset),
                  ),
                ),
                PositionedDirectional(
                  top: -MsSize.xl - MsSize.sm,
                  start: 0,
                  child: AnimatedOpacity(
                    opacity: _done ? 1 : 0,
                    duration: MsDurations.cornersClose,
                    child: Directionality(
                      textDirection: appDirection,
                      child: _DoneTag(widget.doneLabel),
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      );
    });
  }
}

class _DoneTag extends StatelessWidget {
  const _DoneTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
          padding: const EdgeInsets.symmetric(horizontal: MsSize.sm, vertical: MsSize.xs),
          decoration: const ShapeDecoration(color: MsColors.gold, shape: StadiumBorder()),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_rounded, size: MsSize.lg, color: MsColors.black),
            const SizedBox(width: MsSize.xs),
            Text(label, style: MsText.label(context, color: MsColors.black)),
          ]),
      );
}
