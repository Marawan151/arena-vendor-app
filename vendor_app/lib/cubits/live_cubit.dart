import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Explicit loading/data/error state, independent of Firestore snapshots.
class LiveState<T> {
  final T? data;
  final Object? error;
  final bool hasData;
  const LiveState.loading() : data = null, error = null, hasData = false;
  const LiveState.value(this.data) : error = null, hasData = true;
  const LiveState.failed(this.error) : data = null, hasData = false;
  bool get hasError => error != null;
}

/// Owns exactly one subscription for the lifetime of this Cubit.
class LiveCubit<T> extends Cubit<LiveState<T>> {
  LiveCubit(Stream<T> source) : super(const LiveState.loading()) {
    _subscription = source.listen(
      (value) {
        if (!isClosed) emit(LiveState<T>.value(value));
      },
      onError: (Object error, StackTrace stack) {
        if (!isClosed) emit(LiveState<T>.failed(error));
      },
    );
  }
  late final StreamSubscription<T> _subscription;
  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}

class CommandState {
  final bool busy;
  final Object? error;
  const CommandState({this.busy = false, this.error});
}

/// Keeps writes behind state management; the UI handles navigation/snackbars.
class CommandCubit extends Cubit<CommandState> {
  CommandCubit() : super(const CommandState());
  Future<void> run(Future<void> Function() operation) async {
    if (state.busy) throw StateError('An operation is already running.');
    emit(const CommandState(busy: true));
    try {
      await operation();
      if (!isClosed) emit(const CommandState());
    } catch (error) {
      if (!isClosed) emit(CommandState(error: error));
      rethrow;
    }
  }
}
