import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants.dart';
import '../models/show.dart';
import '../models/reservation.dart';
import 'watch_changes.dart';

/// Every Firestore call of the vendor app lives in this one class.
/// Cubits call these methods; screens consume Cubit states.
///
/// Database layout (share it with the customer-app and database teammates):
///
///   shows/{showId}
///       title, description, imageBase64, date, timeSlots, totalSeats, createdAt
///   shows/{showId}/sessions/{slotIndex}     <- doc ids are "0", "1", "2" ...
///       bookedSeats: [12, 13, ...]
///   bookings/{bookingId}                    <- written by the CUSTOMER app
///       showId, showTitle, slotIndex, slotLabel, seats, userEmail, createdAt
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _shows =>
      _db.collection('shows');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  DocumentReference<Map<String, dynamic>> _session(
    String showId,
    int slotIndex,
  ) => _shows.doc(showId).collection('sessions').doc('$slotIndex');

  // ---------------------------------------------------------------- shows

  /// Live list of all shows, newest first.
  /// Only changed documents are decoded after the initial snapshot.
  Stream<List<Show>> watchShows() {
    return watchChanges<Show>(_shows.orderBy('createdAt', descending: true),
        Show.fromDoc, 'vendor shows');
  }

  /// Saves a new show plus one empty "session" document per time slot.
  /// A batch means: either everything is saved, or nothing is.
  Future<void> addShow({
    required String title,
    required String description,
    required DateTime date,
    required List<String> timeSlots,
    required String imageBase64,
  }) async {
    if (title.trim().isEmpty ||
        title.length > 200 ||
        description.trim().isEmpty ||
        description.length > 4000 ||
        timeSlots.isEmpty ||
        timeSlots.length > kMaxSlots ||
        timeSlots.toSet().length != timeSlots.length ||
        timeSlots.any((slot) => slot.trim().isEmpty || slot.length > 120)) {
      throw ArgumentError('Invalid show details or time slots.');
    }
    if (imageBase64.isEmpty || imageBase64.length > 900000) {
      throw ArgumentError('Image too large. Choose a smaller image.');
    }
    final showRef = _shows.doc(); // Firestore invents a unique id for us
    final batch = _db.batch();

    batch.set(showRef, {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'timeSlots': timeSlots,
      'totalSeats': kTotalSeats,
      'imageBase64': imageBase64,
      'createdAt': FieldValue.serverTimestamp(),
    });

    for (var i = 0; i < timeSlots.length; i++) {
      batch.set(_session(showRef.id, i), {
        'slotLabel': timeSlots[i],
        'bookedSeats': <int>[],
      });
    }

    await batch.commit();
  }

  /// Deletes the show, its sessions and its bookings.
  /// Firestore does NOT delete sub-collections automatically, so we do it by hand.
  Future<void> deleteShow(String showId) async {
    final batch = _db.batch();

    final sessions = await _shows.doc(showId).collection('sessions').get();
    for (final doc in sessions.docs) {
      batch.delete(doc.reference);
    }

    final bookings = await _bookings.where('showId', isEqualTo: showId).get();
    for (final doc in bookings.docs) {
      batch.delete(doc.reference);
    }

    batch.delete(_shows.doc(showId));
    await batch.commit();
  }

  // ------------------------------------------------------ seats & bookings

  /// Live list of booked seat numbers for one session (one time slot of a show).
  Stream<List<int>> watchBookedSeats(String showId, int slotIndex) {
    return _session(
      showId,
      slotIndex,
    ).snapshots().map((doc) => _seatsFrom(doc.data()));
  }

  Stream<Reservation?> watchReservation(String id) => _bookings.doc(id).snapshots().map((doc) {
    final data = doc.data();
    if (data == null) return null;
    return Reservation(id: id, showId: data['showId'] as String,
      title: data['showTitle'] as String, slotLabel: data['slotLabel'] as String,
      slotIndex: (data['slotIndex'] as num).toInt(), seats: _seatsFrom({'bookedSeats': data['seats']}));
  });

  /// One-time read: how many seats are booked in this session right now.
  Future<int> countBookedSeats(String showId, int slotIndex) async {
    final doc = await _session(showId, slotIndex).get();
    return _seatsFrom(doc.data()).length;
  }

  /// Live feed of the bookings collection (used to trigger notifications).
  Stream<QuerySnapshot<Map<String, dynamic>>> watchBookings() =>
      _bookings.snapshots(includeMetadataChanges: true);

  List<int> _seatsFrom(Map<String, dynamic>? data) {
    final raw = data?['bookedSeats'];
    if (raw is! List) return <int>[];
    final seats = raw.whereType<num>().map((n) => n.toInt()).toList();
    seats.sort();
    return seats;
  }
}
