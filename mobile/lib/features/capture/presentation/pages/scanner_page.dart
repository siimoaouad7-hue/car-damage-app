import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/media/live_camera.dart';
import '../../../../core/media/pending_photo.dart';
import '../../../../core/media/photo_picker.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../widgets/guest_sheet.dart';
import '../widgets/scan_hints.dart';
import '../widgets/shutter_button.dart';

/// Écran 6 — Scanner (sombre). Connecté : rend la photo à l'écran
/// précédent (qui lance l'analyse). Invité : garde la photo et demande un compte.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final LiveCamera _camera = getIt<LiveCamera>();
  bool? _ready; // null : ouverture, false : caméra indisponible
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _camera.start().then(
          (_) => mounted ? setState(() => _ready = true) : null,
          onError: (_) => mounted ? setState(() => _ready = false) : null,
        );
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _done(PickedPhoto? photo) {
    if (photo == null || !mounted) return;
    if (context.read<AuthBloc>().state is AuthSuccess) {
      context.pop(photo);
    } else {
      getIt<PendingPhoto>().keep(photo); // analysée juste après l'inscription
      showGuestSheet(context);
    }
  }

  Future<void> _shoot() async {
    setState(() => _busy = true);
    try {
      _done(await _camera.capture());
    } catch (_) {
      if (mounted) showAppError(context, AppLocalizations.of(context)!.scanUnavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _gallery() async => _done(await getIt<PhotoPicker>().pick(PhotoSource.gallery));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: MsColors.black,
      body: Stack(fit: StackFit.expand, children: [
        if (_ready == true) _camera.preview(),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MsSize.screenPadding),
            child: Column(children: [
              Row(children: [
                MsBackButton(
                  onDark: true,
                  tooltip: l.actionBack,
                  onTap: () => context.canPop() ? context.pop() : context.go(AppRoutes.welcome),
                ),
                const Spacer(),
                Text(l.scanPhotoCount(1, 1), style: MsText.label(context, color: MsColors.white)),
              ]),
              Expanded(
                child: Center(
                  child: _ready == false
                      ? Text(l.scanUnavailable,
                          textAlign: TextAlign.center, style: MsText.body(context, color: MsColors.onDarkSecondary))
                      : const AspectRatio(aspectRatio: 1, child: MsPulse(child: GoldCorners())),
                ),
              ),
              Text(l.scanHint, textAlign: TextAlign.center, style: MsText.body(context, color: MsColors.white)),
              const SizedBox(height: MsSize.lg),
              ScanHints(light: _ready == true ? _camera.light : null),
              const SizedBox(height: MsSize.xl),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconButton(
                  tooltip: l.homeGallery,
                  onPressed: _gallery,
                  style: IconButton.styleFrom(
                    backgroundColor: MsColors.scrim,
                    side: const BorderSide(color: MsColors.onDarkBorder),
                    fixedSize: const Size.square(MsSize.avatar),
                  ),
                  icon: const Icon(Icons.photo_library_outlined, color: MsColors.white, size: MsSize.icon),
                ),
                ShutterButton(label: l.scanShutter, onTap: _ready == true && !_busy ? _shoot : null),
                const SizedBox.square(dimension: MsSize.avatar),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
