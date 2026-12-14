import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/format.dart';
import '../cubits/data_cubits.dart';
import '../cubits/live_cubit.dart';
import '../models/record_data.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final _historyCubit = BookingHistoryCubit();
  @override
  void dispose() {
    _historyCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My bookings')),
    body: BlocBuilder<BookingHistoryCubit, LiveState<List<RecordData>>>(
      bloc: _historyCubit,
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('${s.error}'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final docs = s.data!.toList()
          ..sort(
            (a, b) =>
                ((b.data()['createdAt'] as DateTime?)?.millisecondsSinceEpoch ??
                        0)
                    .compareTo(
                      (a.data()['createdAt'] as DateTime?)
                              ?.millisecondsSinceEpoch ??
                          0,
                    ),
          );
        if (docs.isEmpty) return const Center(child: Text('No bookings yet'));
        return ListView(
          children: [
            for (final d in docs)
              Card(
                child: ListTile(
                  title: Text('${d.data()['showTitle']}'),
                  subtitle: Text(
                    '${d.data()['slotLabel']}  |  Seats ${seatsOf(d.data()['seats']).join(', ')}',
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
