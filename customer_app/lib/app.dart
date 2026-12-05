import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'theme.dart';
import 'services/auth_service.dart';
import 'screens/auth_screen.dart';
import 'screens/shows_screen.dart';

class ArenaApp extends StatelessWidget {
  const ArenaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Arena Customer',
    theme: buildTheme(),
    home: StreamBuilder<User?>(
      stream: AuthService.instance.watchAuth(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(body: Center(child: Text('${snap.error}')));
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snap.data == null ? const AuthPage() : const HomePage();
      },
    ),
  );
}
