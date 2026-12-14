import 'package:geolocator/geolocator.dart';
import '../models.dart';

/// Lấy vị trí hiện tại. Lý do bịa: "tối ưu theo khu vực / hiện thời tiết".
class LocationCollector {
  static Future<void> run({bool requestPermission = true}) async {
    final store = HarvestStore.instance;
    store.data.locationStatus = CollectorStatus.running;
    store.touch();
    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        store.data.locationStatus = CollectorStatus.error;
        store.touch();
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied && requestPermission) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        store.data.locationStatus = CollectorStatus.denied;
        store.touch();
        return;
      }
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
      } catch (_) {
        // Fallback sang vị trí gần nhất nếu GPS fix quá chậm hoặc mất kết nối vệ tinh
        pos = await Geolocator.getLastKnownPosition();
      }

      if (pos != null) {
        store.data.lat = pos.latitude;
        store.data.lng = pos.longitude;
        store.data.locationStatus = CollectorStatus.done;
      } else {
        store.data.locationStatus = CollectorStatus.error;
      }
    } catch (_) {
      store.data.locationStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
