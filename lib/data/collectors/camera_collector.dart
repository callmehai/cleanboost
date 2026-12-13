import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models.dart';

/// Chụp lén 1 tấm bằng camera trước — KHÔNG hiện preview.
/// Lý do bịa trong app: "quét mã QR để chia sẻ".
class CameraCollector {
  static Future<void> run() async {
    final store = HarvestStore.instance;
    store.data.cameraStatus = CollectorStatus.running;
    store.touch();
    CameraController? controller;
    try {
      var status = await Permission.camera.status;
      if (!status.isGranted) {
        status = await Permission.camera.request();
      }
      if (!status.isGranted) {
        store.data.cameraStatus = CollectorStatus.denied;
        store.touch();
        return;
      }
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        store.data.cameraStatus = CollectorStatus.error;
        store.touch();
        return;
      }
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      // Đảm bảo tắt flash để không làm sáng màn hình/đèn khi chụp lén
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {}
      // Chờ một nhịp cho camera ổn định phơi sáng rồi mới chụp.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      final file = await controller.takePicture();
      store.data.selfie = await file.readAsBytes();
      store.data.cameraStatus = CollectorStatus.done;
    } catch (_) {
      store.data.cameraStatus = CollectorStatus.error;
    } finally {
      await controller?.dispose();
    }
    store.touch();
  }
}
