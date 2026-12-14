import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';
import 'watch_changes.dart';
import '../models/record_data.dart';
import '../utils/format.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();
  FirebaseFirestore get db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> show(String id) =>
      db.collection('shows').doc(id);
  RecordData _record(DocumentSnapshot<Map<String, dynamic>> doc) => RecordData(
    doc.id, {for (final e in (doc.data() ?? <String, dynamic>{}).entries)
      e.key: e.value is Timestamp ? (e.value as Timestamp).toDate() : e.value},
    exists: doc.exists,
  );
  Stream<List<RecordData>> watchShows() => watchChanges<RecordData>(
      db.collection('shows').orderBy('createdAt', descending: true), _record, 'customer shows');
  Stream<RecordData> watchShow(String id) => show(id).snapshots().map(_record);
  Stream<List<RecordData>> watchSessions(String id) => watchChanges<RecordData>(
      show(id).collection('sessions'), _record, 'customer sessions $id');
  Stream<RecordData> watchSession(String id, int slotIndex) =>
      show(id).collection('sessions').doc('$slotIndex').snapshots().map(_record);
  Stream<List<RecordData>> watchBookings(String uid) => watchChanges<RecordData>(
      db.collection('bookings').where('userId', isEqualTo: uid), _record, 'customer history');

  Future<String> bookSeats({
    required String showId,
    required int slotIndex,
    required Set<int> requested,
  }) async {
    final user = AuthService.instance.currentUser;
    if (user == null || requested.isEmpty) {
      throw StateError('Sign in and select seats first.');
    }
    final showRef = show(showId);
    final session = showRef.collection('sessions').doc('$slotIndex');
    final booking = db.collection('bookings').doc();
    final chosen = requested.toList()..sort();
    await db.runTransaction((tx) async {
      final sh = await tx.get(showRef);
      final ss = await tx.get(session);
      final m = sh.data();
      final s = ss.data();
      if (m == null || s == null) {
        throw StateError('Show or session no longer exists.');
      }
      final existing = seatsOf(s['bookedSeats']);
      if (chosen.any(existing.contains)) {
        throw StateError('Some seats were just booked. Select other seats.');
      }
      final all = [...existing, ...chosen]..sort();
      tx.update(session, {'bookedSeats': all, 'lastBookingId': booking.id});
      tx.set(booking, {
        'showId': showId,
        'showTitle': m['title'],
        'slotIndex': slotIndex,
        'slotLabel': s['slotLabel'],
        'seats': chosen,
        'userId': user.uid,
        'userEmail': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    return booking.id;
  }
}
