
import 'package:material_ui/material_ui.dart';

import '../models/show.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/show_image.dart';
import 'session_seats_screen.dart';

class ShowDetailsScreen extends StatelessWidget {
  final Show show;

  const ShowDetailsScreen({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(show.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Delete show',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete show?'),
                  content: Text(
                    'Are you sure you want to delete "${show.title}"?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await FirestoreService.instance.deleteShow(show.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          ShowImage(bytes: show.imageBytes),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  show.title,
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.event, size: 18),
                    const SizedBox(width: 8),
                    Text(formatDate(show.date), style: text.bodyMedium),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.event_seat_outlined, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${show.totalSeats} seats per session',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(show.description, style: text.bodyLarge),
                const SizedBox(height: 24),
                Text('Sessions', style: text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Tap a session to see which seats are booked.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < show.timeSlots.length; i++)
                  _SessionTile(show: show, slotIndex: i),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatefulWidget {
  final Show show;
  final int slotIndex;

  const _SessionTile({
    required this.show,
    required this.slotIndex,
  });

  @override
  State<_SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends State<_SessionTile> {
  late Stream<List<int>> _bookedSeats;

  @override
  void initState() {
    super.initState();
    _initializeStream();
  }

  void _initializeStream() {
    _bookedSeats = FirestoreService.instance.watchBookedSeats(
      widget.show.id,
      widget.slotIndex,
    );
  }

  @override
  void didUpdateWidget(covariant _SessionTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.show.id != widget.show.id ||
        oldWidget.slotIndex != widget.slotIndex) {
      _initializeStream();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ListTile(
        leading: const Icon(Icons.schedule),
        title: Text(widget.show.timeSlots[widget.slotIndex]),

        subtitle: StreamBuilder<List<int>>(
          stream: _bookedSeats,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'Unable to load booked seats',
                style: TextStyle(color: Colors.red),
              );
            }

            if (!snapshot.hasData) {
              return const Text('Loading booked seats...');
            }

            final booked = snapshot.data!.length;
            final total = widget.show.totalSeats;

            return Text('$booked of $total seats booked');
          },
        ),

        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SessionSeatsScreen(
              show: widget.show,
              slotIndex: widget.slotIndex,
            ),
          ),
        ),
      ),
    );
  }
}
