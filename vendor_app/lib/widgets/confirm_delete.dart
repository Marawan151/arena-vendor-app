
import 'package:material_ui/material_ui.dart';

import '../models/show.dart';
import '../services/firestore_service.dart';

/// Asks for confirmation, then deletes the show locally.
/// Returns true if the show was deleted.
Future<bool> confirmAndDeleteShow(BuildContext context, Show show) async {
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete show?'),
      content: Text(
        '"${show.title}" and all of its bookings will be removed. This can\'t be undone.',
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

  if (confirmed != true) return false;

  try {
    await FirestoreService.instance.deleteShow(show.id);

    messenger.showSnackBar(
      SnackBar(content: Text('Deleted "${show.title}"')),
    );

    return true;
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text('Could not delete the show: $error')),
    );
    return false;
  }
}

