import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';
import '../utils/format.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();
  FirebaseFirestore get db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> show(String id) =>
      db.collection('shows').doc(id);
  Stream<QuerySnapshot<Map<String, dynamic>>> watchShows() =>
      db.collection('shows').orderBy('createdAt', descending: true).snapshots();
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchShow(String id) =>
      show(id).snapshots();
  Stream<QuerySnapshot<Map<String, dynamic>>> watchSessions(String id) =>
      show(id).collection('sessions').snapshots();
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchSession(
    String id,
    int slotIndex,
  ) => show(id).collection('sessions').doc('$slotIndex').snapshots();
  Stream<QuerySnapshot<Map<String, dynamic>>> watchBookings(String uid) =>
      db.collection('bookings').where('userId', isEqualTo: uid).snapshots();

  Future<void> bookSeats({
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
  }
}
