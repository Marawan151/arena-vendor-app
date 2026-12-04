import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants.dart';
import 'firestore_service.dart';

/// Shows a phone notification whenever a customer books seats.
///
/// How it works: we listen to the "bookings" collection. When a NEW booking
/// document appears, we read how many seats are booked in that session and
/// show a local notification with that number.
///
/// Limit: this works while the app is open or in the background (process alive).
/// True push notifications when the app is fully closed would need Firebase
/// Cloud Messaging + a Cloud Function (paid Blaze plan), which is out of scope.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  final Set<String> _knownBookingIds = <String>{};
  bool _initialLoadDone = false;

  /// Call once at startup.
  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings =
        DarwinInitializationSettings(); // asks permission on first launch

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Android 13+ requires the user to allow notifications.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  /// Starts listening for new bookings.
  void startWatchingBookings() {
    _subscription?.cancel();
    _knownBookingIds.clear();
    _initialLoadDone = false;

    _subscription = FirestoreService.instance.watchBookings().listen((
      snapshot,
    ) {
      // First load: just remember the bookings that already exist (no notifications).
      if (!_initialLoadDone) {
        _knownBookingIds.addAll(snapshot.docs.map((doc) => doc.id));
        if (!snapshot.metadata.isFromCache) _initialLoadDone = true;
        return;
      }

      // After that: every newly added booking triggers a notification.
      for (final change in snapshot.docChanges) {
        if (change.type != DocumentChangeType.added) continue;
        final doc = change.doc;
        if (!_knownBookingIds.add(doc.id)) continue; // already handled
        unawaited(_notifyAboutBooking(doc.data() ?? <String, dynamic>{}));
      }
    }, onError: (Object error) => debugPrint('Booking listener error: $error'));
  }

  Future<void> _notifyAboutBooking(Map<String, dynamic> booking) async {
    try {
      final showId = booking['showId'] as String?;
      final slotIndex = (booking['slotIndex'] as num?)?.toInt();
      if (showId == null || slotIndex == null) return;

      final total = await FirestoreService.instance.countBookedSeats(
        showId,
        slotIndex,
      );
      final showTitle = (booking['showTitle'] as String?) ?? 'Your show';
      final slotLabel =
          (booking['slotLabel'] as String?) ?? 'Session ${slotIndex + 1}';

      await _showNotification(
        title: 'New booking: $showTitle',
        body: '$slotLabel: $total of $kTotalSeats seats booked',
      );
    } catch (error) {
      debugPrint('Could not show notification: $error');
    }
  }

  Future<void> _showNotification({
    required String title,
    required String body,
  }) {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'new_bookings', // channel id
        'New bookings', // channel name (visible in the phone's settings)
        channelDescription: 'Tells you when a customer books seats',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    // A fresh id per notification so they stack instead of replacing each other.
    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000000);
    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
