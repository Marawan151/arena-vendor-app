import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firestore_service.dart';
import '../utils/format.dart';
import '../widgets/show_photo.dart';
import 'session_seats_screen.dart';

class DetailsPage extends StatefulWidget {
  final String showId;
  const DetailsPage({super.key, required this.showId});
  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  late final showStream = FirestoreService.instance.watchShow(widget.showId);
  late final sessionStream = FirestoreService.instance.watchSessions(
    widget.showId,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Show details')),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: showStream,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final m = snap.data!.data();
        if (m == null) {
          return const Center(child: Text('This show is no longer available.'));
        }
        final slots = (m['timeSlots'] as List?) ?? [];
        return ListView(
          children: [
            ShowPhoto(value: m['imageBase64']),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m['title']}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(dateText(m['date'])),
                  const SizedBox(height: 12),
                  Text('${m['description']}'),
                  const SizedBox(height: 24),
                  const Text(
                    'Choose a session',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: sessionStream,
                    builder: (context, s) {
                      if (s.hasError) return Text('${s.error}');
                      if (!s.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final sessions = {
                        for (final d in s.data!.docs) d.id: d.data(),
                      };
                      return Column(
                        children: [
                          for (var i = 0; i < slots.length; i++)
                            if (sessions['$i'] != null)
                              Card(
                                child: ListTile(
                                  leading: const Icon(Icons.schedule),
                                  title: Text('${slots[i]}'),
                                  subtitle: Text(
                                    '${47 - seatsOf(sessions['$i']!['bookedSeats']).length} of 47 available',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SeatsPage(
                                        showId: widget.showId,
                                        slotIndex: i,
                                        slotLabel: '${slots[i]}',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
