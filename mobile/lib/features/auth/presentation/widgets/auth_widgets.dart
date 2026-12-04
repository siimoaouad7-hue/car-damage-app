import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';

class AuthBackBtn extends StatelessWidget {
  const AuthBackBtn({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.backBtnSize,
        height: AppSpacing.backBtnSize,
        decoration: BoxDecoration(
          color: c.panel,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: c.line),
        ),
        child: Icon(Icons.arrow_back_ios_new_rounded, size: 15, color: c.soft),
      ),
    );
  }
}

class AuthRedAccent extends StatelessWidget {
  const AuthRedAccent({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Row(
      children: [
        Container(width: 28, height: 2,
            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1))),
        const SizedBox(width: 10),
        Text(text, style: TextStyle(color: c.muted, fontFamily: 'Inter', fontSize: 13)),
      ],
    );
  }
}

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: c.line),
        boxShadow: [
          BoxShadow(
            color: c.fg.withValues(alpha: 0.06),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthBgPainter extends CustomPainter {
  const AuthBgPainter(this.t, this.colors);
  final double t;
  final AppColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    final cx = size.width * 0.9;
    final cy = size.height * 0.08;
    for (int i = 0; i < 5; i++) {
      final r = 50.0 + i * 48.0;
      paint
        ..color = colors.accent.withValues(alpha: 0.04 - i * 0.006)
        ..strokeWidth = 1;
      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          (t + i * 0.2) * 2 * math.pi,
          math.pi * 1.4, false, paint);
    }
    final cx2 = size.width * 0.08;
    final cy2 = size.height * 0.92;
    for (int i = 0; i < 3; i++) {
      paint
        ..color = colors.line.withValues(alpha: 0.5)
        ..strokeWidth = 1;
      canvas.drawCircle(Offset(cx2, cy2), 40.0 + i * 38.0, paint);
    }
    final linePaint = Paint()
      ..shader = LinearGradient(colors: [
        Colors.transparent,
        colors.line.withValues(alpha: 0.6),
        Colors.transparent,
      ]).createShader(Rect.fromLTWH(0, size.height * 0.5, size.width, 1))
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5),
        linePaint);
  }

  @override
  bool shouldRepaint(AuthBgPainter old) => old.t != t || old.colors != colors;
}
