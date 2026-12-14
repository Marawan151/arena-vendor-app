import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme.dart';
import '../utils/format.dart';
import '../cubits/data_cubits.dart';
import '../cubits/live_cubit.dart';
import '../models/record_data.dart';
import '../cubits/selection_cubit.dart';
import '../widgets/seat_grid.dart';
import '../widgets/seat_legend.dart';

class SeatsPage extends StatelessWidget {
  final String showId, slotLabel;
  final int slotIndex;
  const SeatsPage({
    super.key,
    required this.showId,
    required this.slotIndex,
    required this.slotLabel,
  });
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [BlocProvider(create: (_) => SelectionCubit()), BlocProvider(create: (_) => BookingCubit())],
    child: SeatBody(showId: showId, slotIndex: slotIndex, slotLabel: slotLabel),
  );
}

class SeatBody extends StatefulWidget {
  final String showId, slotLabel;
  final int slotIndex;
  const SeatBody({
    super.key,
    required this.showId,
    required this.slotIndex,
    required this.slotLabel,
  });
  @override
  State<SeatBody> createState() => _SeatBodyState();
}

class _SeatBodyState extends State<SeatBody> {
  late final _sessionCubit = SessionCubit(widget.showId, widget.slotIndex);
  @override
  void dispose() {
    _sessionCubit.close();
    super.dispose();
  }
  bool busy = false;
  Future<void> book(Set<int> requested) async {
    if (requested.isEmpty || busy) {
      return;
    }
    setState(() => busy = true);
    final chosen = requested.toList()..sort();
    try {
      final bookingCubit = context.read<BookingCubit>();
      await bookingCubit.bookSeats(
        showId: widget.showId,
        slotIndex: widget.slotIndex,
        requested: requested,
      );
      if (mounted) {
        context.read<SelectionCubit>().clear();
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Booking confirmed'),
            content: Text("Seats ${chosen.join(', ')} reserved successfully." + (bookingCubit.notificationFailed ? '\nVendor notification could not be confirmed. Your booking is saved.' : '')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Booking failed: $e')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.slotLabel)),
    body: BlocBuilder<SessionCubit, LiveState<RecordData>>(
      bloc: _sessionCubit,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Unable to load seats: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snap.data!.exists) {
          return const Center(child: Text('Session no longer available.'));
        }
        final booked = seatsOf(snap.data!.data()['bookedSeats']).toSet();
        final selected = context.watch<SelectionCubit>().state;
        final availableSelected = selected.difference(booked);
        final stale = selected.intersection(booked).isNotEmpty;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LIVE AVAILABILITY',
                      style: TextStyle(
                        color: seatBorder,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${47 - booked.length} of 47 seats available',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: booked.length / 47,
                        minHeight: 7,
                        color: seatBorder,
                        backgroundColor: outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Stage',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            SeatGrid(
              booked: booked,
              selected: availableSelected,
              disabled: busy,
              onToggle: context.read<SelectionCubit>().toggle,
            ),
            const SizedBox(height: 20),
            const SeatLegend(),
            const SizedBox(height: 16),
            if (stale)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xfffff3f1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xfff3c2bc)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xffb5473d)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Some selected seats are now occupied. They will not be included.',
                        style: TextStyle(color: Color(0xffb5473d)),
                      ),
                    ),
                  ],
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${availableSelected.length} seats selected',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (availableSelected.isEmpty)
                      const Text('Tap available seats to begin.')
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final n in (availableSelected.toList()..sort()))
                            Chip(label: Text('#$n')),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy || availableSelected.isEmpty
                  ? null
                  : () => book(availableSelected),
              child: Text(busy ? 'Booking...' : 'Confirm booking'),
            ),
            TextButton(
              onPressed: busy ? null : context.read<SelectionCubit>().clear,
              child: const Text('Clear selection'),
            ),
          ],
        );
      },
    ),
  );
}
