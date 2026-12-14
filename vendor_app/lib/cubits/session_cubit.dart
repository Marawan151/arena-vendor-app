import '../services/firestore_service.dart';
import 'live_cubit.dart';

class SessionCubit extends LiveCubit<List<int>> {
  SessionCubit(String showId, int slotIndex)
    : super(FirestoreService.instance.watchBookedSeats(showId, slotIndex));
}
