import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/shows_screen.dart';
import 'theme.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  debugPrint('Firebase initialized successfully');
  debugPrint('Vendor UID: ${FirebaseAuth.instance.currentUser?.uid}');

  try {
    await NotificationService.instance.init();
    NotificationService.instance.startWatchingBookings();
  } catch (error) {
    debugPrint('Notification initialization failed: $error');
  }

  runApp(const VendorApp());
}

class VendorApp extends StatelessWidget {
  const VendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arena Vendor',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const ShowsScreen(),
    );
  }
}
