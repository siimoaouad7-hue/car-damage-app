import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import 'damage_photo.dart';

/// Photo du client : un appui pose (ou retire) un point or, en coordonnées
/// de 0 à 1 de l'image (gauche / haut absolus, même en arabe).
class ReportPhoto extends StatefulWidget {
  const ReportPhoto({super.key, required this.bytes, required this.points, required this.onTap});

  final Uint8List bytes;
  final List<(double, double)> points;
  final void Function(double x, double y)? onTap;

  @override
  State<ReportPhoto> createState() => _ReportPhotoState();
}

class _ReportPhotoState extends State<ReportPhoto> {
  late final Future<ui.Image> _image = decodeImageFromList(widget.bytes);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MsSize.analysisPhoto,
        child: FutureBuilder<ui.Image>(
          future: _image,
          builder: (_, snap) {
            final img = snap.data;
            if (img == null) return const SizedBox.shrink();
            final size = Size(img.width.toDouble(), img.height.toDouble());
            return LayoutBuilder(builder: (_, box) {
              final photo = containRect(size, box.biggest);
              return GestureDetector(
                onTapUp: widget.onTap == null
                    ? null
                    : (d) {
                        final p = d.localPosition - photo.topLeft;
                        if (p.dx < 0 || p.dy < 0 || p.dx > photo.width || p.dy > photo.height) return;
                        widget.onTap!(p.dx / photo.width, p.dy / photo.height);
                      },
                child: Stack(children: [
                  Positioned.fill(child: Container(color: MsColors.black)),
                  Positioned.fromRect(
                    rect: photo,
                    child: Image.memory(widget.bytes, fit: BoxFit.fill, excludeFromSemantics: true),
                  ),
                  for (final (x, y) in widget.points)
                    Positioned(
                      left: photo.left + x * photo.width - MsSize.icon / 2,
                      top: photo.top + y * photo.height - MsSize.icon / 2,
                      child: Container(
                        width: MsSize.icon,
                        height: MsSize.icon,
                        decoration: BoxDecoration(
                          color: MsColors.gold,
                          shape: BoxShape.circle,
                          border: Border.all(color: MsColors.black, width: MsSize.cornerStroke),
                        ),
                      ),
                    ),
                ]),
              );
            });
          },
        ),
      );
}
