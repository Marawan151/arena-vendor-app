import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: const [
        _LegendItem(
          color: Colors.white,
          borderColor: seatBorder,
          label: 'Available',
        ),
        _LegendItem(
          color: seatBooked,
          borderColor: seatBooked,
          label: 'Booked',
        ),
        _LegendItem(
          color: seatSelected,
          borderColor: selectedBorder,
          label: 'Selected',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final Color borderColor;
  final String label;

  const _LegendItem({
    required this.color,
    required this.borderColor,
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
            color: color,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF22324A),
          ),
        ),
      ],
    );
  }
}
