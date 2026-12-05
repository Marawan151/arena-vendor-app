import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class SeatGrid extends StatelessWidget {
  final Set<int> booked, selected;
  final bool disabled;
  final ValueChanged<int> onToggle;
  const SeatGrid({
    super.key,
    required this.booked,
    required this.selected,
    required this.disabled,
    required this.onToggle,
  });
  @override
  Widget build(BuildContext context) {
    Widget seat(int n) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AspectRatio(
          aspectRatio: 1,
          child: Semantics(
            button: true,
            label:
                'Seat $n ${booked.contains(n)
                    ? 'booked'
                    : selected.contains(n)
                    ? 'selected'
                    : 'available'}',
            child: InkWell(
              onTap: disabled || booked.contains(n) ? null : () => onToggle(n),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: booked.contains(n)
                      ? seatBooked
                      : selected.contains(n)
                      ? seatSelected
                      : Colors.white,
                  border: Border.all(
                    color: booked.contains(n)
                        ? seatBooked
                        : selected.contains(n)
                        ? selectedBorder
                        : seatBorder,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FittedBox(
                  child: Text(
                    '$n',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        for (var r = 0; r < 4; r++)
          Row(
            children: [
              for (var c = 1; c <= 4; c++) seat(r * 9 + c),
              const Expanded(flex: 2, child: SizedBox()),
              for (var c = 5; c <= 9; c++) seat(r * 9 + c),
            ],
          ),
        Row(children: [for (var n = 37; n <= 47; n++) seat(n)]),
      ],
    );
  }
}
