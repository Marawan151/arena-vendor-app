import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  Stream<String> get taps => _taps.stream;
  static const channel = AndroidNotificationChannel('new_bookings', 'New bookings',
    description: 'New Arena reservations', importance: Importance.high);
  bool _initialized = false;
  void _open(String? id) {
    if (id != null && RegExp(r'^[A-Za-z0-9_-]{1,128}$').hasMatch(id)) _taps.add(id);
  }
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _plugin.initialize(settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ), onDidReceiveNotificationResponse: (response) => _open(response.payload));
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
    FirebaseMessaging.onMessageOpenedApp.listen((message) => _open(message.data['bookingId'] as String?));
    FirebaseMessaging.onMessage.listen((message) async {
      try {
        final id = message.data['bookingId'] as String?;
        if (id == null) return;
        await _plugin.show(id: id.hashCode & 0x7fffffff,
          title: message.notification?.title ?? 'New reservation',
          body: message.notification?.body ?? 'Tap to view reservation',
          notificationDetails: const NotificationDetails(android: AndroidNotificationDetails(
            'new_bookings', 'New bookings', importance: Importance.high, priority: Priority.high)),
          payload: id);
      } catch (error) { debugPrint('[FCM] Foreground notification: $error'); }
    });
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _open(initial.data['bookingId'] as String?);
    final local = await _plugin.getNotificationAppLaunchDetails();
    if (local?.didNotificationLaunchApp ?? false) _open(local?.notificationResponse?.payload);
    final settings = await FirebaseMessaging.instance.requestPermission();
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');
    await FirebaseMessaging.instance.subscribeToTopic('arena_vendor_demo_v1');
    debugPrint('[FCM] Vendor subscribed');
  }
}
