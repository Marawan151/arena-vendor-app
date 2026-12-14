import 'package:flutter/foundation.dart';
import '../services/push_request_service.dart';
import '../models/record_data.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'live_cubit.dart';

class ShowsCubit extends LiveCubit<List<RecordData>> {
  ShowsCubit() : super(FirestoreService.instance.watchShows());
}
class ShowDetailsCubit extends LiveCubit<RecordData> {
  ShowDetailsCubit(String id) : super(FirestoreService.instance.watchShow(id));
}
class SessionsCubit extends LiveCubit<List<RecordData>> {
  SessionsCubit(String id) : super(FirestoreService.instance.watchSessions(id));
}
class SessionCubit extends LiveCubit<RecordData> {
  SessionCubit(String id, int index) : super(FirestoreService.instance.watchSession(id,index));
}
class BookingHistoryCubit extends LiveCubit<List<RecordData>> {
  BookingHistoryCubit() : super(FirestoreService.instance.watchBookings(
      AuthService.instance.currentUser!.uid));
}
class BookingCubit extends CommandCubit {
  bool notificationFailed = false;
  Future<void> bookSeats({required String showId, required int slotIndex,
    required Set<int> requested}) => run(() async {
      notificationFailed = false;
      final id = await FirestoreService.instance.bookSeats(
        showId: showId, slotIndex: slotIndex, requested: requested);
      try {
        await PushRequestService().notifyBooking(id);
      } catch (error) {
        notificationFailed = true;
        debugPrint('[FCM] Booking saved; notification request failed: $error');
      }
    });
}
