import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'live_camera.dart';
import 'photo_picker.dart';

/// Implémentation [LiveCamera] avec le package camera.
class CameraLiveCamera implements LiveCamera {
  CameraController? _ctrl;
  final _light = StreamController<double>.broadcast();
  DateTime _lastMeasure = DateTime(0);

  static const _measureEvery = Duration(milliseconds: 500);
  static const _sampleStep = 64; // un pixel sur 64 suffit pour une moyenne

  @override
  Future<void> start() async {
    final cams = await availableCameras();
    if (cams.isEmpty) throw CameraException('none', 'No camera');
    final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
    final ctrl = CameraController(back, ResolutionPreset.high,
        enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);
    await ctrl.initialize();
    _ctrl = ctrl;
    // Le flux d'images (mesure de la lumière) n'existe pas sur le web.
    if (!kIsWeb) await ctrl.startImageStream(_measure);
  }

  /// Moyenne du plan Y (luminance) d'une image, deux fois par seconde.
  void _measure(CameraImage image) {
    final now = DateTime.now();
    if (now.difference(_lastMeasure) < _measureEvery) return;
    _lastMeasure = now;
    final y = image.planes.first.bytes;
    var sum = 0, n = 0;
    for (var i = 0; i < y.length; i += _sampleStep) {
      sum += y[i];
      n++;
    }
    if (n > 0) _light.add(sum / n / 255);
  }

  @override
  Widget preview() {
    final ctrl = _ctrl!;
    // Remplit l'écran sans déformer (portrait : hauteur = ratio × largeur).
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: 1, height: ctrl.value.aspectRatio, child: CameraPreview(ctrl)),
      ),
    );
  }

  @override
  Stream<double>? get light => kIsWeb ? null : _light.stream;

  @override
  Future<PickedPhoto> capture() async {
    final ctrl = _ctrl!;
    if (ctrl.value.isStreamingImages) await ctrl.stopImageStream();
    final file = await ctrl.takePicture();
    return PickedPhoto(bytes: await file.readAsBytes(), filename: file.name);
  }

  @override
  Future<void> dispose() async {
    await _ctrl?.dispose();
    await _light.close();
  }
}
