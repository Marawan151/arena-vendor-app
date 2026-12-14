import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/auth_cubit.dart';
import 'cubits/live_cubit.dart';

import 'theme.dart';
import 'screens/auth_screen.dart';
import 'screens/shows_screen.dart';

class ArenaApp extends StatelessWidget {
  const ArenaApp({super.key});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthCubit()),
      BlocProvider(create: (_) => AuthActionsCubit()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arena Customer',
      theme: buildTheme(),
      home: BlocBuilder<AuthCubit, LiveState<String?>>(
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(body: Center(child: Text('${snap.error}')));
          }
          if (!snap.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snap.data == null ? const AuthPage() : const HomePage();
        },
      ),
    ),
  );
}
