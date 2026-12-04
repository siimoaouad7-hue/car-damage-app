import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';

/// Champ numéro de téléphone marocain (+212).
class PhoneField extends StatefulWidget {
  const PhoneField({super.key, required this.controller, required this.errorMsg});
  final TextEditingController controller;
  final String errorMsg;
  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return AnimatedContainer(
      key: const ValueKey('phone'),
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: _focused ? c.accentUi : c.line,
            width: _focused ? 1.5 : 1),
      ),
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              child: Row(children: [
                const Text('🇲🇦', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text('+212',
                    style: TextStyle(
                        color: _focused ? c.accentUi : c.muted,
                        fontFamily: 'Inter', fontSize: 14)),
                const SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down_rounded,
                    color: _focused ? c.accentUi : c.muted, size: 16),
              ]),
            ),
            Container(width: 1, height: 24, color: c.line),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                keyboardType: TextInputType.phone,
                style: TextStyle(fontFamily: 'Inter', color: c.fg, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '6 XX XX XX XX',
                  hintStyle: TextStyle(color: c.muted.withValues(alpha: 0.5), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                  errorStyle: const TextStyle(color: AppColorScheme.errorText, fontSize: 11),
                ),
                validator: (v) => v == null || v.trim().length < 9 ? widget.errorMsg : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
