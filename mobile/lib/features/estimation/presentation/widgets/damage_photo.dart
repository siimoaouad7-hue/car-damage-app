import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../domain/entities/estimation.dart';

/// Rectangle d'une zone [x1, y1, x2, y2] (pixels de la photo) une fois la
/// photo de taille [image] posée en entier (« contain ») dans [box].
Rect fitBbox(Size image, Size box, List<double> bbox) {
  final s = math.min(box.width / image.width, box.height / image.height);
  final ox = (box.width - image.width * s) / 2;
  final oy = (box.height - image.height * s) / 2;
  return Rect.fromLTRB(ox + bbox[0] * s, oy + bbox[1] * s, ox + bbox[2] * s, oy + bbox[3] * s);
}

/// Photo du client avec chaque zone abîmée entourée de 4 coins or et numérotée.
class DamagePhoto extends StatefulWidget {
  const DamagePhoto({super.key, required this.bytes, required this.lines});

  final Uint8List bytes;
  final List<EstimationLine> lines;

  @override
  State<DamagePhoto> createState() => _DamagePhotoState();
}

class _DamagePhotoState extends State<DamagePhoto> {
  late final Future<ui.Image> _image = decodeImageFromList(widget.bytes);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MsSize.estimationPhoto,
        child: FutureBuilder<ui.Image>(
          future: _image,
          builder: (_, snap) {
            final photo = Image.memory(widget.bytes, fit: BoxFit.contain, excludeFromSemantics: true);
            final img = snap.data;
            if (img == null) return photo;
            final size = Size(img.width.toDouble(), img.height.toDouble());
            return LayoutBuilder(
              builder: (_, box) => Stack(children: [
                Positioned.fill(child: photo),
                for (final (i, line) in widget.lines.indexed)
                  if (line.damage.bbox.length == 4)
                    // Coordonnées de l'image : gauche / haut absolus, même en arabe.
                    Positioned.fromRect(
                      rect: fitBbox(size, box.biggest, line.damage.bbox),
                      child: GoldCorners(child: Center(child: _Number(i + 1))),
                    ),
              ]),
            );
          },
        ),
      );
}

class _Number extends StatelessWidget {
  const _Number(this.n);
  final int n;

  @override
  Widget build(BuildContext context) => Container(
        width: MsSize.icon + MsSize.xs,
        height: MsSize.icon + MsSize.xs,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: MsColors.gold, shape: BoxShape.circle),
        child: Text('$n', style: MsText.label(context, color: MsColors.black)),
      );
}
