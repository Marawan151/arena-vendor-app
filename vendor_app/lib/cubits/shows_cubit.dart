import '../models/show.dart';
import '../services/firestore_service.dart';
import 'live_cubit.dart';

class ShowsCubit extends LiveCubit<List<Show>> {
  ShowsCubit() : super(FirestoreService.instance.watchShows());
}

class ShowMutationCubit extends CommandCubit {
  Future<void> addShow({
    required String title,
    required String description,
    required DateTime date,
    required List<String> timeSlots,
    required String imageBase64,
  }) => run(
    () => FirestoreService.instance.addShow(
      title: title,
      description: description,
      date: date,
      timeSlots: timeSlots,
      imageBase64: imageBase64,
    ),
  );
  Future<void> deleteShow(String id) =>
      run(() => FirestoreService.instance.deleteShow(id));
}
