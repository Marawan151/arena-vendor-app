import 'package:intl/intl.dart';

String dateText(dynamic value) => value is DateTime
    ? DateFormat('EEE, d MMM yyyy').format(value)
    : 'Date unavailable';
List<int> seatsOf(dynamic raw) => raw is List
    ? raw.whereType<int>().where((s) => s >= 1 && s <= 47).toSet().toList()
    : <int>[];
