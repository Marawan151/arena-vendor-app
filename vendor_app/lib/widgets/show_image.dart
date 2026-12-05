import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Shows the poster of a show, or a grey placeholder if there is none.
class ShowImage extends StatelessWidget {
  final Uint8List? bytes;
  final double aspectRatio;

  const ShowImage({super.key, required this.bytes, this.aspectRatio = 16 / 9});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: bytes == null
          ? Container(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const Icon(Icons.image_not_supported_outlined, size: 40),
            )
          : Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true),
    );
  }
}
