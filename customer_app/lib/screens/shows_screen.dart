import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/search_cubit.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/data_cubits.dart';
import '../cubits/live_cubit.dart';
import '../models/record_data.dart';
import '../widgets/show_card.dart';
import 'booking_history_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SearchCubit()),
      BlocProvider(create: (_) => ShowsCubit()),
    ],
    child: const ShowsPage(),
  );
}

class ShowsPage extends StatefulWidget {
  const ShowsPage({super.key});
  @override
  State<ShowsPage> createState() => _ShowsPageState();
}

class _ShowsPageState extends State<ShowsPage> {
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
            await context.read<AuthActionsCubit>().signOut();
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
          child: BlocBuilder<ShowsCubit, LiveState<List<RecordData>>>(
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
              final docs = snap.data!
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
