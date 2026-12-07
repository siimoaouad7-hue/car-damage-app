import 'dart:async';
import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// « Renvoyer le lien dans 0:45 » : compte à rebours, puis lien actif
/// (le tap relance le compte à rebours).
class ResendCountdown extends StatefulWidget {
  const ResendCountdown({super.key, required this.onResend});

  final VoidCallback onResend;

  @override
  State<ResendCountdown> createState() => _ResendCountdownState();
}

class _ResendCountdownState extends State<ResendCountdown> {
  Timer? _timer;
  late int _left;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _left = MsDurations.resendDelay.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_left > 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: MsSize.md),
        child: Text(l.verifyResendIn(_clock(_left)),
            textAlign: TextAlign.center, style: MsText.label(context, color: MsColors.textMuted)),
      );
    }
    return MsLink(
      label: l.verifyResend,
      onTap: () {
        widget.onResend();
        setState(_start);
      },
    );
  }
}
