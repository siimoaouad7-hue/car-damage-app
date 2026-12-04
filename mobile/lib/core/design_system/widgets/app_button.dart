import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_durations.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

// ── Bouton principal pilule ────────────────────────────────────────────────────

class AppPrimaryButton extends StatefulWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  State<AppPrimaryButton> createState() => _AppPrimaryButtonState();
}

class _AppPrimaryButtonState extends State<AppPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.loading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: AppDurations.hover,
          height: AppSpacing.buttonHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: _pressed
                ? Color.lerp(c.btnBg, c.fg, 0.12)
                : c.btnBg,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Center(
            child: widget.loading
                ? SizedBox(
                    width: AppIconSize.md, height: AppIconSize.md,
                    child: CircularProgressIndicator(
                      color: c.btnFg.withValues(alpha: 0.6),
                      strokeWidth: 1.5,
                    ),
                  )
                : Text(
                    widget.label,
                    style: AppTextStyles.button(context).copyWith(color: c.btnFg),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Bouton texte secondaire ───────────────────────────────────────────────────

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.textButtonHeight,
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColorScheme.of(context).second,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
          ),
        ),
        child: Text(label, style: AppTextStyles.textButton(context)),
      ),
    );
  }
}

// AppOutlineButton conservé pour compatibilité — redirige vers AppTextButton
class AppOutlineButton extends AppTextButton {
  const AppOutlineButton({super.key, required super.label, required super.onTap});
}
