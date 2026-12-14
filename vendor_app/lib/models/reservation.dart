class Reservation {
  final String id, showId, title, slotLabel;
  final int slotIndex;
  final List<int> seats;
  const Reservation({required this.id, required this.showId, required this.title,
    required this.slotLabel, required this.slotIndex, required this.seats});
}
