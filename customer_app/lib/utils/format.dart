import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

String dateText(dynamic value) => value is Timestamp
    ? DateFormat('EEE, d MMM yyyy').format(value.toDate())
    : 'Date unavailable';
List<int> seatsOf(dynamic raw) => raw is List
    ? raw.whereType<int>().where((s) => s >= 1 && s <= 47).toSet().toList()
    : <int>[];
