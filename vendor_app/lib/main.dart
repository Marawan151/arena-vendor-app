import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'services/auth_service.dart';
import 'cubits/shows_cubit.dart';

import 'firebase_options.dart';
import 'screens/shows_screen.dart';
import 'theme.dart';
import 'cubits/notification_cubit.dart';
import 'screens/reservation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final uid = await VendorAuthService().initialize();

  debugPrint('Firebase initialized successfully');
  debugPrint('Vendor UID: $uid');

  runApp(const VendorApp());
}

class VendorApp extends StatefulWidget {
  const VendorApp({super.key});
  @override
  State<VendorApp> createState() => _VendorAppState();
}
class _VendorAppState extends State<VendorApp> {
  final _navigator = GlobalKey<NavigatorState>();
  final _notifications = NotificationCubit();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifications.start();
    });
  }
  @override
  void dispose() { _notifications.close(); super.dispose(); }
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [BlocProvider(create: (_) => ShowsCubit()),
      BlocProvider(create: (_) => ShowMutationCubit()),
      BlocProvider.value(value: _notifications)],
    child: BlocListener<NotificationCubit, String?>(
      listener: (context, id) {
        if (id == null) return;
        _navigator.currentState?.push(MaterialPageRoute<void>(
          builder: (_) => ReservationScreen(bookingId: id)));
      },
      child: MaterialApp(navigatorKey: _navigator, title: 'Arena Vendor',
        debugShowCheckedModeBanner: false, theme: buildTheme(), home: const ShowsScreen()),
    ),
  );
}
