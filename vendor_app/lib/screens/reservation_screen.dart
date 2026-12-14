import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/reservation.dart';
import '../cubits/reservation_cubit.dart';
import '../cubits/session_cubit.dart';
import '../cubits/live_cubit.dart';
import '../widgets/seat_grid.dart';

class ReservationScreen extends StatelessWidget {
  final String bookingId;
  const ReservationScreen({super.key, required this.bookingId});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ReservationCubit(bookingId),
    child: Scaffold(appBar: AppBar(title: const Text('Reservation details')),
      body: BlocBuilder<ReservationCubit, LiveState<Reservation?>>(
        builder: (context, state) {
          if (state.hasError) return Center(child: Text('Could not load reservation: ${state.error}'));
          if (!state.hasData) return const Center(child: CircularProgressIndicator());
          final r = state.data;
          if (r == null) return const Center(child: Text('Reservation no longer exists.'));
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(r.title, style: Theme.of(context).textTheme.headlineSmall),
            Text(r.slotLabel), const SizedBox(height: 16),
            Text('Seats in this reservation (${r.seats.length})'),
            Wrap(spacing: 8, children: [for (final n in r.seats) Chip(label: Text('#$n'))]),
            const SizedBox(height: 16), const Text('Live session occupancy'),
            BlocProvider(key: ValueKey('${r.showId}/${r.slotIndex}'),
              create: (_) => SessionCubit(r.showId, r.slotIndex),
              child: BlocBuilder<SessionCubit, LiveState<List<int>>>(builder: (context, s) {
                if (s.hasError) return Text('Could not load seats: ${s.error}');
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final booked = s.data!;
                return Column(children: [Text('${booked.length} of 47 seats booked'),
                  const SizedBox(height: 12), SeatGrid(bookedSeats: booked.toSet()),
                  const SizedBox(height: 12), const SeatLegend()]);
              })),
            const SizedBox(height: 16), Text('Reservation ID: ${r.id}'),
          ]);
        },
      )),
  );
}
