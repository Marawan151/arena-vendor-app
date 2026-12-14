import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

class NotificationCubit extends Cubit<String?> {
  NotificationCubit() : super(null);
  StreamSubscription<String>? _subscription;
  Future<void> start() async {
    if (_subscription != null) return;
    final service = NotificationService.instance;
    _subscription = service.taps.listen((id) {
      if (!isClosed) { emit(null); emit(id); }
    });
    try { await service.init(); }
    catch (error) { debugPrint('[FCM] Initialization failed: $error'); }
  }
  @override
  Future<void> close() async { await _subscription?.cancel(); await super.close(); }
}
