import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_colors.dart';

// ── Painter ───────────────────────────────────────────────────────────────────

/// Plateau de showroom + voiture vue de dessus (prototype 300 × 300).
/// Partagé par l'accueil et l'en-tête des écrans de connexion / inscription :
/// la taille réelle est obtenue par mise à l'échelle.
class ShowroomPainter extends CustomPainter {
  const ShowroomPainter({
    required this.colors,
    required this.platAngle,
    required this.carDraw,
    required this.carSpin,
  });

  final AppColorScheme colors;
  final double platAngle, carDraw, carSpin;

  // Chemins voiture (140 × 280 viewBox) — initialisés une seule fois
  static final _body = Path()
    ..addRRect(RRect.fromLTRBR(30, 10, 110, 270, const Radius.circular(28)));

  static final _soft = _buildSoft();
  static final _tire = _buildTire();

  static Path _buildSoft() {
    final p = Path();
    // vitres
    p.moveTo(38, 84); p.lineTo(102, 84); p.lineTo(95, 112); p.lineTo(45, 112); p.close();
    p.moveTo(45, 188); p.lineTo(95, 188); p.lineTo(101, 212); p.lineTo(39, 212); p.close();
    // panneau central
    p.addRRect(RRect.fromLTRBR(45, 112, 95, 188, const Radius.circular(4)));
    // lignes de détail
    p.moveTo(34, 80);  p.lineTo(106, 80);
    p.moveTo(34, 216); p.lineTo(106, 216);
    p.moveTo(30, 150); p.lineTo(45, 150);
    p.moveTo(95, 150); p.lineTo(110, 150);
    p.moveTo(30, 96);  p.lineTo(22, 92);  p.lineTo(22, 102);  p.lineTo(30, 104);
    p.moveTo(110, 96); p.lineTo(118, 92); p.lineTo(118, 102); p.lineTo(110, 104);
    p.moveTo(37, 22);  p.lineTo(52, 16);
    p.moveTo(103, 22); p.lineTo(88, 16);
    p.moveTo(37, 258); p.lineTo(52, 264);
    p.moveTo(103, 258); p.lineTo(88, 264);
    return p;
  }

  static Path _buildTire() {
    final p = Path();
    p.moveTo(24, 46);  p.lineTo(24, 74);
    p.moveTo(116, 46); p.lineTo(116, 74);
    p.moveTo(24, 198); p.lineTo(24, 226);
    p.moveTo(116, 198); p.lineTo(116, 226);
    return p;
  }

  Path _extract(Path src) {
    if (carDraw >= 1.0) return src;
    final out = Path();
    for (final m in src.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * carDraw), Offset.zero);
    }
    return out;
  }

  void _dashArc(Canvas c, Offset ctr, double r, Paint p, int n, double df) {
    final seg = 2 * math.pi / n;
    final dash = seg * df;
    for (var i = 0; i < n; i++) {
      c.drawArc(Rect.fromCircle(center: ctr, radius: r),
          i * seg - math.pi / 2, dash, false, p);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 300;
    canvas.scale(scale, scale);
    const ctr = Offset(150, 150);

    // 1. glow
    canvas.drawCircle(ctr, 150, Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.65,
        colors: [colors.glow, Colors.transparent],
      ).createShader(const Rect.fromLTWH(0, 0, 300, 300)));

    // 2. anneaux fixes
    final stroke1 = Paint()..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawCircle(ctr, 146, stroke1..color = colors.ring);
    canvas.drawCircle(ctr, 112, stroke1..color = colors.line);

    // 3. cadran rotatif
    canvas.save();
    canvas.translate(150, 150); canvas.rotate(platAngle); canvas.translate(-150, -150);
    // Bouts plats (butt) comme le SVG du prototype : des traits radiaux fins,
    // et non des points ronds (un bout rond ajoute strokeWidth/2 de chaque côté).
    _dashArc(canvas, ctr, 134,
        Paint()..color = colors.soft..strokeWidth = 6..style = PaintingStyle.stroke..strokeCap = StrokeCap.butt,
        60, 0.5 / 6.0);
    _dashArc(canvas, ctr, 134,
        Paint()..color = colors.accent..strokeWidth = 10..style = PaintingStyle.stroke..strokeCap = StrokeCap.butt,
        4, 1.2 / 90.0);
    canvas.restore();

    // 4. voiture tournante
    canvas.save();
    canvas.translate(150, 150); canvas.rotate(carSpin); canvas.translate(-150, -150);
    canvas.save();
    canvas.translate(90, 30);
    canvas.scale(120 / 140, 240 / 280);

    final base = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_extract(_body), base..color = colors.strong..strokeWidth = 1.2);
    canvas.drawPath(_extract(_soft), base..color = colors.soft..strokeWidth = 1.0);
    canvas.drawPath(_extract(_tire),
        base..color = colors.soft..strokeWidth = 5.0..strokeJoin = StrokeJoin.round);

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(ShowroomPainter o) =>
      o.platAngle != platAngle || o.carDraw != carDraw ||
      o.carSpin != carSpin || o.colors != colors;
}
