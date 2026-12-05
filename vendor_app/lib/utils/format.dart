import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

/// 12 Mar 2027 -> "Fri, 12 Mar 2027"
String formatDate(DateTime date) => DateFormat('EEE, d MMM yyyy').format(date);

/// TimeOfDay(14, 0) -> "2:00 PM" (same look on every phone, 12h or 24h setting)
String formatTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}
