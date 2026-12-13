import 'package:flutter/material.dart';
import 'app.dart';
import 'data/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SyncService.loadConfig();
  runApp(const CleanBoostApp());
}
