import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../domain/entities/estimation.dart';

/// Rectangle où la photo de taille [image] s'affiche en entier
/// (« contain », centrée) dans [box].
Rect containRect(Size image, Size box) {
  final s = math.min(box.width / image.width, box.height / image.height);
  final w = image.width * s, h = image.height * s;
  return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
}

/// Zone [x1, y1, x2, y2] de 0 à 1 posée sur la photo affichée dans [photo].
Rect zoneRect(Rect photo, List<double> box) => Rect.fromLTRB(
      photo.left + box[0] * photo.width,
      photo.top + box[1] * photo.height,
      photo.left + box[2] * photo.width,
      photo.top + box[3] * photo.height,
    );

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
            final img = snap.data;
            if (img == null) return const SizedBox.shrink();
            final size = Size(img.width.toDouble(), img.height.toDouble());
            return LayoutBuilder(builder: (_, box) {
              // Un seul cadrage pour la photo ET les zones : elles restent alignées à toute taille.
              final photo = containRect(size, box.biggest);
              return Stack(children: [
                Positioned.fromRect(
                  rect: photo,
                  child: Image.memory(widget.bytes, fit: BoxFit.fill, excludeFromSemantics: true),
                ),
                for (final (i, line) in widget.lines.indexed)
                  if (line.damage.box.length == 4)
                    // Coordonnées de l'image : gauche / haut absolus, même en arabe.
                    Positioned.fromRect(
                      rect: zoneRect(photo, line.damage.box),
                      child: GoldCorners(child: Center(child: _Number(i + 1))),
                    ),
              ]);
            });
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
