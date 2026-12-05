import 'package:material_ui/material_ui.dart';

const navy = Color(0xff19283f);
const cyan = Color(0xff9ce7ef);
const background = Color(0xfff5f7fb);
const outline = Color(0xffdce5ed);
const seatBorder = Color(0xff1c8c8c);
const seatBooked = Color(0xffd9dee7);
const seatSelected = Color(0xffb8f2c8);
const selectedBorder = Color(0xff1fa15a);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: navy,
    primary: navy,
    secondary: cyan,
    surface: Colors.white,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: outline),
    ),
  ),
  scaffoldBackgroundColor: background,
  appBarTheme: const AppBarTheme(
    backgroundColor: navy,
    foregroundColor: Colors.white,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: cyan,
      foregroundColor: navy,
      minimumSize: const Size(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: seatBorder, width: 1.8),
    ),
  ),
);
