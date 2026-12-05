import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../screens/show_details_screen.dart';
import 'show_photo.dart';

class ShowCard extends StatelessWidget {
  final String showId;
  final Map<String, dynamic> data;
  const ShowCard({super.key, required this.showId, required this.data});
  @override
  Widget build(BuildContext context) {
    final m = data;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailsPage(showId: showId)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShowPhoto(value: m['imageBase64']),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m['title']}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(dateText(m['date'])),
                  Text('${(m['timeSlots'] as List?)?.length ?? 0} sessions'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
