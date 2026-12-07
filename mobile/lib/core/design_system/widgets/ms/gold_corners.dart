import 'package:flutter/material.dart';
import '../../ms_colors.dart';
import '../../ms_theme.dart';

/// Signature MaScan : 4 coins de cadrage or autour de [child] (logo, scan,
/// zones de l'estimation). [inset] rapproche les coins vers l'intérieur
/// (négatif : vers l'extérieur) ; l'animer donne des coins qui « se ferment ».
class GoldCorners extends StatelessWidget {
  const GoldCorners({
    super.key,
    this.child,
    this.color = MsColors.gold,
    this.length = MsSize.cornerLength,
    this.stroke = MsSize.cornerStroke,
    this.inset = 0,
  });

  final Widget? child;
  final Color color;
  final double length;
  final double stroke;
  final double inset;

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _CornersPainter(color, length, stroke, inset),
        child: child ?? const SizedBox.expand(),
      );
}

class _CornersPainter extends CustomPainter {
  _CornersPainter(this.color, this.length, this.stroke, this.inset);

  final Color color;
  final double length, stroke, inset;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final l = inset + stroke / 2, t = inset + stroke / 2;
    final r = size.width - l, b = size.height - t;
    final len = length.clamp(0, (r - l) / 2).toDouble();
    final path = Path()
      ..moveTo(l, t + len)..lineTo(l, t)..lineTo(l + len, t)
      ..moveTo(r - len, t)..lineTo(r, t)..lineTo(r, t + len)
      ..moveTo(r, b - len)..lineTo(r, b)..lineTo(r - len, b)
      ..moveTo(l + len, b)..lineTo(l, b)..lineTo(l, b - len);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornersPainter old) =>
      old.color != color || old.length != length || old.stroke != stroke || old.inset != inset;
}
