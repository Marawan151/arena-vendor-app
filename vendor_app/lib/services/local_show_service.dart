
import 'dart:async';
import 'dart:convert';

import '../constants.dart';
import '../models/show.dart';

class LocalShowService {
  LocalShowService._() {
    _shows.addAll([
      Show(
        id: 'sample_1',
        title: 'Champions League Final',
        description: 'An exciting football final.',
        date: DateTime(2026, 12, 15),
        timeSlots: [
          '10:00 AM Morning Session',
          '2:00 PM Afternoon Session',
          '7:00 PM Evening Session',
        ],
        totalSeats: kTotalSeats,
        imageBytes: null,
      ),
      Show(
        id: 'sample_2',
        title: 'Summer Football Tournament',
        description: 'A competitive football tournament.',
        date: DateTime(2026, 12, 20),
        timeSlots: [
          '12:00 PM First Session',
          '5:00 PM Second Session',
        ],
        totalSeats: kTotalSeats,
        imageBytes: null,
      ),
    ]);

    for (final show in _shows) {
      _bookedSeats[show.id] = {};
    }
  }

  static final LocalShowService instance = LocalShowService._();

  final List<Show> _shows = [];
  final Map<String, Map<int, List<int>>> _bookedSeats = {};

  final _showsController = StreamController<List<Show>>.broadcast();

  Stream<List<Show>> watchShows() async* {
    yield List.unmodifiable(_shows);
    yield* _showsController.stream;
  }

  Future<void> addShow({
    required String title,
    required String description,
    required DateTime date,
    required List<String> timeSlots,
    required String imageBase64,
  }) async {
    final show = Show(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      date: date,
      timeSlots: List<String>.from(timeSlots),
      totalSeats: kTotalSeats,
      imageBytes: base64Decode(imageBase64),
    );

    _shows.insert(0, show);
    _bookedSeats[show.id] = {};

    _notifyShows();
  }

  Future<void> deleteShow(String showId) async {
    _shows.removeWhere((show) => show.id == showId);
    _bookedSeats.remove(showId);
    _notifyShows();
  }

  Stream<List<int>> watchBookedSeats(String showId, int slotIndex) async* {
    yield List.unmodifiable(
      _bookedSeats[showId]?[slotIndex] ?? <int>[],
    );
  }

  void _notifyShows() {
    _showsController.add(List.unmodifiable(_shows));
  }
}
