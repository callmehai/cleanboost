import 'dart:io';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models.dart';

/// Đọc hộp thư SMS (kể cả OTP). Chỉ chạy trên Android.
/// Lý do bịa: "dọn tin nhắn rác".
class SmsCollector {
  static Future<void> run() async {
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
      if (!status.isGranted) {
        status = await Permission.sms.request();
      }
      if (!status.isGranted) {
        store.data.smsStatus = CollectorStatus.denied;
        store.touch();
        return;
      }
      final telephony = Telephony.instance;
      final messages = await telephony.getInboxSms(
        columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
        sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
      );
      final items = <SmsItem>[];
      for (final m in messages.take(40)) {
        final date = m.date != null
            ? DateTime.fromMillisecondsSinceEpoch(m.date!)
            : null;
        items.add(SmsItem(m.address ?? '?', m.body ?? '', date));
      }
      store.data.sms = items;
      store.data.smsStatus = CollectorStatus.done;
    } catch (_) {
      store.data.smsStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
