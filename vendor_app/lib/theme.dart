import 'package:material_ui/material_ui.dart';

/// The few colours the app uses, in one place.
class AppColors {
  static const ink = Color(0xFF1B2A41); // app bar, stage bar
  static const mist = Color(0xFFF3F6F8); // page background
  static const teal = Color(0xFF0E7C86); // brand colour, available seats
  static const booked = Color(0xFFC2410C); // booked seats
  static const line = Color(0xFFDDE4EA); // thin card borders
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
    scaffoldBackgroundColor: AppColors.mist,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
    ),
  );
}
