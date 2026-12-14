import '../models/reservation.dart';
import '../services/firestore_service.dart';
import 'live_cubit.dart';
class ReservationCubit extends LiveCubit<Reservation?> {
  ReservationCubit(String id) : super(FirestoreService.instance.watchReservation(id));
}
