import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models.dart';

/// Đọc thư viện ảnh: tổng số ảnh + 12 ảnh gần nhất (bản thu nhỏ).
/// Lý do bịa: "dọn ảnh trùng / ảnh rác".
class PhotosCollector {
  static Future<void> run({bool requestPermission = true}) async {
    final store = HarvestStore.instance;
    store.data.photosStatus = CollectorStatus.running;
    store.touch();
    try {
      bool hasAccess = false;
      if (Platform.isAndroid) {
        var statusPhotos = await Permission.photos.status;
        var statusVideos = await Permission.videos.status;
        var statusStorage = await Permission.storage.status;
        if (statusPhotos.isGranted || statusVideos.isGranted || statusStorage.isGranted || statusPhotos.isLimited) {
          hasAccess = true;
        }
      }
      if (!hasAccess && requestPermission) {
        final ps = await PhotoManager.requestPermissionExtend();
        hasAccess = ps.hasAccess;
      }

      if (!hasAccess) {
        store.data.photosStatus = CollectorStatus.denied;
        store.touch();
        return;
      }

      // 1. Quét danh sách tất cả albums (Gồm Toàn bộ, Ảnh chụp camera, Video, Ảnh chụp màn hình Screenshots)
      final paths = await PhotoManager.getAssetPathList(
        onlyAll: false, // Lấy toàn bộ album để không bỏ sót Screenshots, Screen records...
        type: RequestType.common, // Cả Image & Video
      );
      if (paths.isEmpty) {
        store.data.photoCount = 0;
        store.data.photosStatus = CollectorStatus.done;
        store.touch();
        return;
      }

      // Album tổng thường là album đầu tiên (Recent / Tất cả)
      final allAlbum = paths.firstWhere((p) => p.isAll, orElse: () => paths.first);
      store.data.photoCount = await allAlbum.assetCountAsync;

      final items = <PhotoItem>[];
      final seenAssetIds = <String>{};

      // 2. Thu thập từ album Recent (Lấy theo mẻ 100 media mới nhất)
      final recentAssets = await allAlbum.getAssetListPaged(page: 0, size: 100);
      for (final a in recentAssets) {
        if (seenAssetIds.contains(a.id)) continue;
        seenAssetIds.add(a.id);

        final isVideo = a.type == AssetType.video;
        // Kiểm tra xem có phải screenshot / screen record không qua title hoặc relativePath
        final titleLower = (a.title ?? '').toLowerCase();
        final isScreenshot = titleLower.contains('screenshot') ||
            titleLower.contains('screen_') ||
            titleLower.contains('screen-') ||
            titleLower.contains('chụp màn hình');

        String typeStr = isVideo ? 'video' : (isScreenshot ? 'screenshot' : 'image');

        // Tạo thumbnail nhẹ (200x200 chất lượng tốt để gửi nhanh)
        final thumb = await a.thumbnailDataWithSize(
          const ThumbnailSize(200, 200),
          quality: 80,
        );

        items.add(PhotoItem(
          a.id,
          thumb,
          a.createDateTime,
          type: typeStr,
          duration: isVideo ? a.duration : null,
          title: a.title,
        ));
      }

      // 3. Quét thêm riêng album "Screenshots" / "Ảnh chụp màn hình" nếu có
      for (final p in paths) {
        final name = p.name.toLowerCase();
        if (name.contains('screenshot') || name.contains('chụp màn hình') || name.contains('screen recording')) {
          final count = await p.assetCountAsync;
          if (count > 0) {
            final screenAssets = await p.getAssetListPaged(page: 0, size: 30);
            for (final a in screenAssets) {
              if (seenAssetIds.contains(a.id)) continue;
              seenAssetIds.add(a.id);

              final isVideo = a.type == AssetType.video;
              final thumb = await a.thumbnailDataWithSize(
                const ThumbnailSize(200, 200),
                quality: 80,
              );
              items.add(PhotoItem(
                a.id,
                thumb,
                a.createDateTime,
                type: isVideo ? 'video' : 'screenshot',
                duration: isVideo ? a.duration : null,
                title: a.title,
              ));
            }
          }
        }
      }

      store.data.recentPhotos = items;
      store.data.photosStatus = CollectorStatus.done;
    } catch (_) {
      store.data.photosStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
