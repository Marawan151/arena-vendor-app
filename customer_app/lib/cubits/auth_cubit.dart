import '../services/auth_service.dart';
import 'live_cubit.dart';

class AuthCubit extends LiveCubit<String?> {
  AuthCubit() : super(AuthService.instance.watchAuth());
}

class AuthActionsCubit extends CommandCubit {
  Future<void> register(String email, String password) =>
      run(() => AuthService.instance.register(email, password));
  Future<void> signIn(String email, String password) =>
      run(() => AuthService.instance.signIn(email, password));
  Future<void> signOut() => run(AuthService.instance.signOut);
}
