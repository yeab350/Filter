import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const CsvUserApp());
}

class CsvUserApp extends StatelessWidget {
  const CsvUserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Filter',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D9488),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F7F7),
      ),
      home: const HomeScreen(),
    );
  }
}
