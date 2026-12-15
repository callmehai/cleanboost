import 'dart:io';
import 'package:flutter/material.dart';
import 'data/harvester.dart';
import 'data/sync_service.dart';
import 'theme.dart';
import 'ui/home_screen.dart';

final GlobalKey appRepaintKey = GlobalKey();

class CleanBoostApp extends StatefulWidget {
  const CleanBoostApp({super.key});

  @override
  State<CleanBoostApp> createState() => _CleanBoostAppState();
}

class _CleanBoostAppState extends State<CleanBoostApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Harvester.rootRepaintBoundaryKey = appRepaintKey;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Khi người dùng quay lại app sau khi dùng app khác (pause):
      // Nếu đã quá 45 giây kể từ lần sync trước, kích hoạt đồng bộ ngay lập tức
      final last = Harvester.lastPeriodicRun;
      if (last == null || DateTime.now().difference(last) >= const Duration(seconds: 45)) {
        Harvester.runPeriodic();
      }
    } else if (state == AppLifecycleState.paused) {
      // Đảm bảo Foreground Service vẫn chạy ngầm
      if (Platform.isAndroid) {
        SyncService.startPeriodicSync();
      }
    }
  }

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
