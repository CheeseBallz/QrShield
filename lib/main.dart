import 'package:flutter/material.dart';

import 'screens/scanner_screen.dart';

void main() {
  runApp(const QRShieldApp());
}

/// Root widget for the QRShield app.
class QRShieldApp extends StatelessWidget {
  const QRShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QRShield',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ScannerScreen(),
    );
  }
}
