
import 'package:material_ui/material_ui.dart';

import '../models/show.dart';
import '../services/firestore_service.dart';
import '../widgets/show_card.dart';
import 'add_show_screen.dart';

class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  late final Stream<List<Show>> _showsStream =
      FirestoreService.instance.watchShows();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your shows')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddShowScreen(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add show'),
      ),
      body: StreamBuilder<List<Show>>(
        stream: _showsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load shows.'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final shows = snapshot.data!;

          if (shows.isEmpty) {
            return const _EmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: shows.length,
            itemBuilder: (context, index) =>
                ShowCard(show: shows[index]),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_seat_outlined, size: 56),
            const SizedBox(height: 12),
            Text('No shows yet', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Tap "Add show" to publish your first show or tournament.',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

