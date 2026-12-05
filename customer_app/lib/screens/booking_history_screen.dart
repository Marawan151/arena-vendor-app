import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/format.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final stream = FirestoreService.instance.watchBookings(
    AuthService.instance.currentUser!.uid,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My bookings')),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('${s.error}'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final docs = s.data!.docs.toList()
          ..sort(
            (a, b) =>
                ((b.data()['createdAt'] as Timestamp?)
                            ?.millisecondsSinceEpoch ??
                        0)
                    .compareTo(
                      (a.data()['createdAt'] as Timestamp?)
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
