import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class PushRequestService {
  static const endpoint = 'https://arena-notification-service.marawan-15112.workers.dev/notify';

  Future<void> notifyBooking(String bookingId) async {
    final token = await AuthService.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Missing Firebase authentication.');
    final response = await http.post(Uri.parse(endpoint),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'bookingId': bookingId}),
    ).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('Notification request failed (${response.statusCode}).');
    }
  }
}
