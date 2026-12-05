import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The seat map: a stage bar on top, then the seats in rows.
/// Booked seats are filled grey, free seats are outlined.
class SeatGrid extends StatelessWidget {
  final Set<int> bookedSeats;

  const SeatGrid({super.key, required this.bookedSeats});

  @override
  Widget build(BuildContext context) {
    const rows = 5;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Each seat has 4px margin on both sides. Shrink seats if the row is too wide.
        const gap = 8.0;
        final seatSize = math.min(48.0, (constraints.maxWidth - gap * 11) / 11);

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Stage',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (var row = 0; row < rows; row++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var col = 0; col < 11; col++)
                      if (row < 4 && (col == 4 || col == 5))
                        SizedBox(width: seatSize + gap)
                      else
                        _Seat(
                          number: row == 4
                              ? 37 + col
                              : row * 9 + col + 1 - (col >= 6 ? 2 : 0),
                          booked: bookedSeats.contains(
                            row == 4
                                ? 37 + col
                                : row * 9 + col + 1 - (col >= 6 ? 2 : 0),
                          ),
                          size: seatSize,
                        ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Seat extends StatelessWidget {
  final int number;
  final bool booked;
  final double size;

  const _Seat({required this.number, required this.booked, required this.size});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Seat $number, ${booked ? 'booked' : 'available'}',
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: booked ? AppColors.booked : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: booked ? AppColors.booked : AppColors.teal,
            width: 1.5,
          ),
        ),
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w600,
            color: booked ? AppColors.ink : AppColors.teal,
          ),
        ),
      ),
    );
  }
}

/// Small key under the seat map: what the two seat styles mean.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(
          fill: Colors.white,
          border: AppColors.teal,
          label: 'Available',
        ),
        SizedBox(width: 24),
        _LegendItem(
          fill: AppColors.booked,
          border: AppColors.booked,
          label: 'Booked',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color fill;
  final Color border;
  final String label;

  const _LegendItem({
    required this.fill,
    required this.border,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
