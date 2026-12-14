import 'package:firebase_auth/firebase_auth.dart';

class VendorAuthService {
  Future<String> initialize() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) await auth.signInAnonymously();
    return auth.currentUser!.uid;
  }
}
