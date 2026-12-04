
import 'package:flutter/material.dart';

import 'screens/shows_screen.dart';
import 'theme.dart';

void main() {
  runApp(const VendorApp());
}

class VendorApp extends StatelessWidget {
  const VendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arena Vendor',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const ShowsScreen(),
    );
  }
}
