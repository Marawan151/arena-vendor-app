import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';

/// One show / tournament created by the vendor.
/// This is just a plain Dart object that mirrors one Firestore document.
class Show {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final List<String>
  timeSlots; // e.g. ["10:00 AM Matinee", "2:00 PM Afternoon Session"]
  final int totalSeats;
  final Uint8List? imageBytes; // the poster, already decoded (null if missing)

  const Show({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.timeSlots,
    required this.totalSeats,
    required this.imageBytes,
  });

  /// Turns a Firestore document into a Show.
  factory Show.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    Uint8List? bytes;
    final imageBase64 = data['imageBase64'];
    if (imageBase64 is String && imageBase64.isNotEmpty) {
      try {
        bytes = base64Decode(imageBase64);
      } catch (_) {
        bytes = null; // broken image data: show the placeholder instead
      }
    }

    return Show(
      id: doc.id,
      title: (data['title'] as String?) ?? 'Untitled',
      description: (data['description'] as String?) ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlots: List<String>.from(data['timeSlots'] ?? const <String>[]),
      totalSeats: (data['totalSeats'] as num?)?.toInt() ?? kTotalSeats,
      imageBytes: bytes,
    );
  }
}
