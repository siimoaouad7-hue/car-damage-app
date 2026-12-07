import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';

/// Ligne or qui balaie son parent de haut en bas, en boucle. À placer dans
/// un Stack (elle remplit le parent). Masquée si les animations sont réduites.
class ScanLine extends StatefulWidget {
  const ScanLine({super.key, this.duration = MsDurations.scanSweep});

  final Duration duration;

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: widget.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    msMotion(context) ? _ctrl.repeat() : _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!msMotion(context)) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (_, box) => AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              final t = Curves.easeInOut.transform(_ctrl.value);
              return Stack(children: [
                PositionedDirectional(
                  top: t * (box.maxHeight - MsSize.scanLineHeight),
                  start: 0,
                  end: 0,
                  child: Container(
                    height: MsSize.scanLineHeight,
                    decoration: BoxDecoration(
                      color: MsColors.gold,
                      boxShadow: [
                        BoxShadow(color: MsColors.gold.withValues(alpha: 0.6), blurRadius: MsSize.scanGlow),
                      ],
                    ),
                  ),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}
