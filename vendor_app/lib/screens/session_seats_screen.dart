
import 'package:material_ui/material_ui.dart';

import '../models/show.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/seat_grid.dart';

class SessionSeatsScreen extends StatefulWidget {
  final Show show;
  final int slotIndex;

  const SessionSeatsScreen({
    super.key,
    required this.show,
    required this.slotIndex,
  });

  @override
  State<SessionSeatsScreen> createState() => _SessionSeatsScreenState();
}

class _SessionSeatsScreenState extends State<SessionSeatsScreen> {
  late final Stream<List<int>> _bookedSeats = FirestoreService.instance
      .watchBookedSeats(widget.show.id, widget.slotIndex);

  @override
  Widget build(BuildContext context) {
    final show = widget.show;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          show.timeSlots[widget.slotIndex],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: StreamBuilder<List<int>>(
        stream: _bookedSeats,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load seats.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final booked = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                show.title,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(formatDate(show.date), style: text.bodyMedium),
              const SizedBox(height: 16),
              _Summary(booked: booked.length, total: show.totalSeats),
              const SizedBox(height: 24),
              SeatGrid(bookedSeats: booked.toSet()),
              const SizedBox(height: 16),
              const SeatLegend(),
              const SizedBox(height: 24),
              Text('Booked seats', style: text.titleMedium),
              const SizedBox(height: 8),
              if (booked.isEmpty)
                Text('Nothing booked yet.', style: text.bodyMedium)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final seat in booked) Chip(label: Text('#$seat')),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int booked;
  final int total;

  const _Summary({required this.booked, required this.total});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$booked of $total seats booked',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text('${total - booked} still available', style: text.bodyMedium),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0.0 : booked / total,
              minHeight: 8,
              color: AppColors.booked,
              backgroundColor: const Color(0xFFE3EAEF),
            ),
          ),
        ],
      ),
    );
  }
}

