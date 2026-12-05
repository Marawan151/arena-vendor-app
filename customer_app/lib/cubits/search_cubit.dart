import 'package:flutter_bloc/flutter_bloc.dart';

class SearchCubit extends Cubit<String> {
  SearchCubit() : super('');
  void change(String text) => emit(text.trim().toLowerCase());
}
