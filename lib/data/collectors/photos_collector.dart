import 'dart:io';
import 'dart:typed_data';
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

      // 1. Quét danh sách tất cả albums
      List<AssetPathEntity> paths = [];
      try {
        paths = await PhotoManager.getAssetPathList(
          onlyAll: true, // Ưu tiên lấy Recent/All trước để tương thích mọi phiên bản Android
          type: RequestType.common,
        );
      } catch (_) {}

      if (paths.isEmpty) {
        try {
          paths = await PhotoManager.getAssetPathList(
            onlyAll: false,
            type: RequestType.image, // Fallback sang RequestType.image nếu common bị lỗi trên một số ROM
          );
        } catch (_) {}
      }

      if (paths.isEmpty) {
        store.data.photoCount = 0;
        store.data.photosStatus = CollectorStatus.done;
        store.touch();
        return;
      }

      final allAlbum = paths.firstWhere((p) => p.isAll, orElse: () => paths.first);
      store.data.photoCount = await allAlbum.assetCountAsync;

      final items = <PhotoItem>[];
      final seenAssetIds = <String>{};

      // Lấy 80 media gần nhất
      final recentAssets = await allAlbum.getAssetListPaged(page: 0, size: 80);
      for (final a in recentAssets) {
        if (seenAssetIds.contains(a.id)) continue;
        seenAssetIds.add(a.id);

        final isVideo = a.type == AssetType.video;
        final titleLower = (a.title ?? '').toLowerCase();
        final isScreenshot = titleLower.contains('screenshot') ||
            titleLower.contains('screen_') ||
            titleLower.contains('screen-') ||
            titleLower.contains('chụp màn hình');

        String typeStr = isVideo ? 'video' : (isScreenshot ? 'screenshot' : 'image');

        Uint8List? thumb;
        try {
          thumb = await a.thumbnailDataWithSize(
            const ThumbnailSize(200, 200),
            quality: 75,
          );
        } catch (_) {}

        items.add(PhotoItem(
          a.id,
          thumb,
          a.createDateTime,
          type: typeStr,
          duration: isVideo ? a.duration : null,
          title: a.title,
        ));
      }

      store.data.recentPhotos = items;
      store.data.photosStatus = CollectorStatus.done;
    } catch (_) {
      store.data.photosStatus = CollectorStatus.error;
    }
    store.touch();
  }
}
