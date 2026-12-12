# 02 — Kế hoạch code

> Cho người code. Mô tả kiến trúc MVP đã dựng + đường đi lên giai đoạn 2.

## 1. Tổng quan kiến trúc

```
Vỏ ngoài (HomeScreen)
      | bấm "Dọn rác"
      v
Harvester.runAll()  ---- chạy tuần tự các Collector ----> HarvestStore (bộ nhớ)
      |                                                          |
      | (song song) animation "đang dọn"                         | notifyListeners
      v                                                          v
báo "đã giải phóng 1.4GB"                               RevealScreen (màn lật tẩy)
```

- **1 kho dữ liệu dùng chung** `HarvestStore` (ChangeNotifier singleton) giữ mọi thứ
  lấy được. MVP **chỉ để trong RAM, không gửi đi đâu**.
- **Mỗi nguồn dữ liệu = 1 Collector** độc lập, tự xin quyền, tự bắt lỗi. Một cái hỏng
  không kéo đổ cái khác (từng cái có `CollectorStatus`: idle/running/done/denied/error).
- **UI nghe kho dữ liệu** qua `AnimatedBuilder` để màn lật tẩy tự cập nhật.

## 2. Cây thư mục

```
lib/
  main.dart                      điểm vào
  app.dart                       MaterialApp + theme
  theme.dart                     bảng màu (xanh "boost" + đỏ "lật tẩy")
  data/
    models.dart                  ContactItem/SmsItem/PhotoItem, HarvestData, HarvestStore
    harvester.dart               điều phối chạy các collector
    collectors/
      contacts_collector.dart    danh bạ   (flutter_contacts 2.6.x)
      location_collector.dart    vị trí    (geolocator)
      camera_collector.dart      selfie lén (camera, không preview)
      photos_collector.dart      thư viện ảnh (photo_manager)
      sms_collector.dart         SMS/OTP   (another_telephony, chỉ Android)
  ui/
    home_screen.dart             vỏ CleanBoost + hộp thoại "lý do" + animation dọn rác
    reveal_screen.dart           màn lật tẩy + bài học
```

## 3. Plugin dùng (toàn quyền Mức A)

| Plugin | Dùng cho | Ghi chú |
|---|---|---|
| permission_handler | xin camera, SMS | thống nhất cách xin quyền |
| flutter_contacts | danh bạ | API 2.6.x: `FlutterContacts.permissions.request(PermissionType.read)`, `getAll(properties:{ContactProperty.phone})` |
| geolocator | vị trí | `getCurrentPosition(locationSettings:...)` |
| camera | chụp lén | lấy camera trước, init, `takePicture`, dispose — không hiện preview |
| photo_manager | thư viện ảnh | `requestPermissionExtend`, `getAssetPathList`, thumbnail |
| another_telephony | đọc SMS | **chỉ Android**, cần `minSdk >= 23` |
| torch_light, intl | dự phòng/tiện ích | chưa dùng trong MVP |

## 4. Những chỗ dễ vấp (đọc trước khi sửa)

- **minSdk:** `another_telephony` cần tối thiểu 23. Nếu build báo lỗi minSdk, đặt
  `minSdk = 23` trong `android/app/build.gradle.kts` (mục `defaultConfig`).
- **SMS chỉ chạy trên Android thật.** Trên web/emulator không có SIM sẽ trả rỗng.
- **Chụp lén cần vài trăm ms** cho camera ổn định phơi sáng trước khi `takePicture`
  (đã có `Future.delayed(600ms)` trong camera_collector).
- **Android 13+ (API 33) đọc ảnh bằng `READ_MEDIA_IMAGES`**, máy cũ bằng
  `READ_EXTERNAL_STORAGE` — AndroidManifest đã khai cả hai.
- **Quyền bị từ chối vĩnh viễn** sẽ không hiện popup nữa; lúc đó cần vào Cài đặt. Khi
  demo nên dùng máy chưa từng chặn các quyền này.

## 5. MVP đã có gì / chưa có gì

**Đã có (chạy trên 1 máy, không backend):**
- Vỏ CleanBoost chạy thật, hộp thoại "lý do" bịa, animation dọn rác, báo thành công.
- 5 collector: danh bạ, vị trí, ảnh, SMS, selfie lén.
- Màn lật tẩy hiển thị tất cả + tô đỏ tin có vẻ là OTP + bài học. Nút xoá sạch dữ liệu.

**Chưa có (giai đoạn 2):**
- App quản trị (dashboard) riêng.
- Gửi dữ liệu lên server để xem từ máy khác.
- Ghi âm mic (bỏ khỏi MVP cho gọn; thêm sau bằng plugin `record` nếu muốn).

## 6. Giai đoạn 2 — thêm app quản trị (cho đủ chất môn Mobile)

Mục tiêu: máy "nạn nhân" gửi dữ liệu lên **Firebase**, máy nhóm mở **app dashboard** xem
trực tiếp.

```
CleanBoost (victim)  --ghi-->  Firebase (Firestore + Storage + FCM)  <--đọc--  Dashboard app
```

- **Firestore:** collection `devices/{deviceId}` giữ metadata; subcollection `contacts`,
  `sms`, `locations`. **Storage:** ảnh selfie + thumbnail ảnh. **FCM:** báo "có máy mới dính".
- **Dashboard (app Flutter thứ 2):** đăng nhập admin → danh sách máy → mỗi máy có tab
  Ảnh / Bản đồ / Danh bạ / SMS / Dòng thời gian. Realtime bằng `snapshots()` của Firestore.
- Cần: tạo project Firebase, chạy `flutterfire configure`, thêm `firebase_core`,
  `cloud_firestore`, `firebase_storage`, `firebase_messaging`. (Bước tạo project Firebase
  phải làm tay bằng tài khoản Google của nhóm.)
- **Tái dùng được ngay:** các model trong `models.dart` chỉ cần thêm `toJson/fromJson`;
  mỗi collector sau khi ghi vào `HarvestStore` thì đẩy thêm một bản lên Firebase.

## 7. Lịch 4 ngày (gợi ý)

| Ngày | Mục tiêu |
|---|---|
| 1 | Chạy được MVP trên máy thật; chốt cấu trúc dữ liệu Firebase |
| 2 | Giai đoạn 2: victim đẩy dữ liệu lên Firebase; dashboard hiện danh sách máy + 1 tab |
| 3 | Dashboard đủ các tab; đánh bóng 2 app; quay video marketing; thử trên 2–3 máy |
| 4 | Đóng băng; build 2 APK release; tập demo 3 lần + video dự phòng; slide + Q&A |

Nếu không kịp giai đoạn 2, **bản MVP một-app vẫn đủ để demo và chấm điểm** — dashboard là
phần cộng thêm.
