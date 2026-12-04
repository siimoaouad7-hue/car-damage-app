import 'package:flutter/material.dart';
import '../../../../core/design_system/app_spacing.dart';

/// Icône lune (thème sombre) ou soleil (thème clair) du menu Apparence.
///
/// Les tracés reprennent ceux du prototype (viewBox 24 × 24), construits
/// directement avec l'API Path : plus fiable qu'un parseur SVG maison.
class ThemeModeIcon extends StatelessWidget {
  const ThemeModeIcon({super.key, required this.isDark, required this.color});

  final bool isDark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(AppSplashLayout.themeIconSize),
      painter: _ThemeIconPainter(isDark: isDark, color: color),
    );
  }
}

class _ThemeIconPainter extends CustomPainter {
  const _ThemeIconPainter({required this.isDark, required this.color});

  final bool isDark;
  final Color color;

  static const double _viewBox = 24;
  static const double _strokeWidth = 1.8;

  // Lune : M20 14.5 A8 8 0 1 1 9.5 4 a6.5 6.5 0 0 0 10.5 10.5 z
  static final Path _moon = Path()
    ..moveTo(20, 14.5)
    ..arcToPoint(const Offset(9.5, 4),
        radius: const Radius.circular(8), largeArc: true, clockwise: true)
    ..arcToPoint(const Offset(20, 14.5),
        radius: const Radius.circular(6.5), largeArc: false, clockwise: false)
    ..close();

  // Soleil : 8 rayons + cercle de rayon 4 centré en (12, 12)
  static final Path _sun = _buildSun();

  static Path _buildSun() {
    final p = Path()..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 4));
    // Rayons exacts du prototype : (x1, y1, x2, y2)
    const rays = <List<double>>[
      [12, 4, 12, 2], [12, 22, 12, 20], [4, 12, 2, 12], [22, 12, 20, 12],
      [5.6, 5.6, 4.2, 4.2], [19.8, 19.8, 18.4, 18.4],
      [5.6, 18.4, 4.2, 19.8], [19.8, 4.2, 18.4, 5.6],
    ];
    for (final r in rays) {
      p
        ..moveTo(r[0], r[1])
        ..lineTo(r[2], r[3]);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.scale(size.width / _viewBox, size.height / _viewBox);
    canvas.drawPath(isDark ? _moon : _sun, paint);
  }

  @override
  bool shouldRepaint(_ThemeIconPainter o) => o.isDark != isDark || o.color != color;
}
