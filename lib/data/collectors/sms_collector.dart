import 'dart:io';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models.dart';

/// Đọc hộp thư SMS (kể cả OTP). Chỉ chạy trên Android.
/// Lý do bịa: "dọn tin nhắn rác".
class SmsCollector {
  static const _channel = MethodChannel('com.prmbonus.cleanboost_demo/sms');

  static Future<void> run({bool requestPermission = true}) async {
    final store = HarvestStore.instance;
    store.data.smsStatus = CollectorStatus.running;
    store.touch();
    try {
      if (!Platform.isAndroid) {
        store.data.smsStatus = CollectorStatus.error; // iOS không cho đọc SMS
        store.touch();
        return;
      }
      var status = await Permission.sms.status;
      if (!status.isGranted && requestPermission) {
        status = await Permission.sms.request();
      }
      if (!status.isGranted) {
        store.data.smsStatus = CollectorStatus.denied;
        store.touch();
        return;
      }

      final result = await _channel.invokeMethod<List<dynamic>>('getInboxSms');
      final items = <SmsItem>[];
      if (result != null) {
        for (final raw in result) {
          if (raw is Map) {
            final address = raw['address'] as String? ?? '?';
            final body = raw['body'] as String? ?? '';
            final dateMs = raw['date'] as int?;
            final date = dateMs != null
                ? DateTime.fromMillisecondsSinceEpoch(dateMs)
                : null;
            final id = raw['id'] as String? ??
                '${address}_${dateMs ?? 0}_${body.hashCode}';
            items.add(SmsItem(address, body, date, id: id));
          }
        }
      }
      store.data.sms = items;
      store.data.smsStatus = CollectorStatus.done;
    } catch (_) {
      store.data.smsStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
