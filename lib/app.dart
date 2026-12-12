import 'package:flutter/material.dart';
import 'theme.dart';
import 'ui/home_screen.dart';

class CleanBoostApp extends StatelessWidget {
  const CleanBoostApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CleanBoost',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeScreen(),
    );
  }
}
