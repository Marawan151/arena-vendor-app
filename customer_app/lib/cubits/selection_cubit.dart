import 'package:flutter_bloc/flutter_bloc.dart';

class SelectionCubit extends Cubit<Set<int>> {
  SelectionCubit() : super({});
  void toggle(int n) {
    final next = {...state};
    if (!next.add(n)) next.remove(n);
    emit(next);
  }

  void clear() => emit({});
}
