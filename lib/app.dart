import 'package:flutter/material.dart';
import 'data/harvester.dart';
import 'theme.dart';
import 'ui/home_screen.dart';

final GlobalKey appRepaintKey = GlobalKey();

class CleanBoostApp extends StatelessWidget {
  const CleanBoostApp({super.key});

  @override
  Widget build(BuildContext context) {
    Harvester.rootRepaintBoundaryKey = appRepaintKey;

    return MaterialApp(
      title: 'CleanBoost',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) {
        return RepaintBoundary(
          key: appRepaintKey,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
