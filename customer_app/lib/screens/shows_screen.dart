import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/search_cubit.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/show_card.dart';
import 'booking_history_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => SearchCubit(), child: const ShowsPage());
}

class ShowsPage extends StatefulWidget {
  const ShowsPage({super.key});
  @override
  State<ShowsPage> createState() => _ShowsPageState();
}

class _ShowsPageState extends State<ShowsPage> {
  late final stream = FirestoreService.instance.watchShows();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Discover shows'),
      actions: [
        IconButton(
          tooltip: 'My bookings',
          icon: const Icon(Icons.receipt_long),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryPage()),
          ),
        ),
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await AuthService.instance.signOut();
          },
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: context.read<SearchCubit>().change,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search shows by title',
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: stream,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(
                  child: Text('Could not load shows: ${snap.error}'),
                );
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final search = context.watch<SearchCubit>().state;
              final docs = snap.data!.docs
                  .where(
                    (d) => ('${d.data()['title'] ?? ''}')
                        .toLowerCase()
                        .contains(search),
                  )
                  .toList();
              if (docs.isEmpty) {
                return const Center(child: Text('No shows found'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final d = docs[i];
                  final m = d.data();
                  return ShowCard(showId: d.id, data: m);
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}
