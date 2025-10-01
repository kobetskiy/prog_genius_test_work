import 'package:flutter/material.dart';
import 'package:prog_genius_test_work/features/app_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Копія Telegram Mini App',
      home: const AppScreen(url: 'https://google.com'),
    );
  }
}
