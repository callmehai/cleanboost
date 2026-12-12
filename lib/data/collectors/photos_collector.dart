import 'package:photo_manager/photo_manager.dart';
import '../models.dart';

/// Đọc thư viện ảnh: tổng số ảnh + 12 ảnh gần nhất (bản thu nhỏ).
/// Lý do bịa: "dọn ảnh trùng / ảnh rác".
class PhotosCollector {
  static Future<void> run() async {
    final store = HarvestStore.instance;
    store.data.photosStatus = CollectorStatus.running;
    store.touch();
    try {
      final ps = await PhotoManager.requestPermissionExtend();
      if (!ps.hasAccess) {
        store.data.photosStatus = CollectorStatus.denied;
        store.touch();
        return;
      }
      final paths = await PhotoManager.getAssetPathList(
        onlyAll: true,
        type: RequestType.image,
      );
      if (paths.isEmpty) {
        store.data.photoCount = 0;
        store.data.photosStatus = CollectorStatus.done;
        store.touch();
        return;
      }
      final album = paths.first;
      store.data.photoCount = await album.assetCountAsync;
      final assets = await album.getAssetListPaged(page: 0, size: 12);
      final items = <PhotoItem>[];
      for (final a in assets) {
        final thumb = await a.thumbnailDataWithSize(
          const ThumbnailSize(240, 240),
        );
        items.add(PhotoItem(a.id, thumb, a.createDateTime));
      }
      store.data.recentPhotos = items;
      store.data.photosStatus = CollectorStatus.done;
    } catch (_) {
      store.data.photosStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
