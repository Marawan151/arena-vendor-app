import 'dart:convert';

import 'package:material_ui/material_ui.dart';

class ShowPhoto extends StatelessWidget {
  final dynamic value;
  const ShowPhoto({super.key, required this.value});
  @override
  Widget build(BuildContext context) {
    try {
      return Image.memory(
        base64Decode(value as String),
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const SizedBox(height: 120, child: Icon(Icons.image_not_supported)),
      );
    } catch (_) {
      return const SizedBox(
        height: 120,
        child: Icon(Icons.image_not_supported),
      );
    }
  }
}
