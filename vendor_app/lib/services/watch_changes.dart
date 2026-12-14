import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Initial query: all matching documents arrive as added changes.
/// Later events: decode only added/modified documents, remove deleted ones.
/// Firestore's oldIndex/newIndex maintain the query's ordering.
Stream<List<T>> watchChanges<T>(
  Query<Map<String, dynamic>> query,
  T Function(DocumentSnapshot<Map<String, dynamic>>) decode,
  String label,
) async* {
  final cache = <T>[];
  var initial = true;
  await for (final snapshot in query.snapshots()) {
    final changes = snapshot.docChanges;
    if (!initial && changes.isEmpty) continue;
    for (final change in changes) {
      switch (change.type) {
        case DocumentChangeType.added:
          cache.insert(change.newIndex, decode(change.doc));
          break;
        case DocumentChangeType.modified:
          cache.removeAt(change.oldIndex);
          cache.insert(change.newIndex, decode(change.doc));
          break;
        case DocumentChangeType.removed:
          cache.removeAt(change.oldIndex);
          break;
      }
    }
    debugPrint(
      '[DELTA $label] ${initial ? 'INITIAL' : 'UPDATE'}: '
      '${changes.length} changes; ${cache.length} cached records',
    );
    initial = false;
    yield List<T>.unmodifiable(cache);
  }
}
