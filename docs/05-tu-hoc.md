# 05 — Lộ trình tự học để tự làm app

> Mục tiêu: học đủ để **tự dựng** bản hợp lệ gồm (1) app "lộ tẩy tại chỗ" và
> (2) app "quét phòng thủ". Bám theo syllabus PRM393 (Flutter/Dart).
> Mỗi mục ghi: **học gì** + **từ khoá tra cứu** + **buổi tương ứng trong syllabus**.

## Phần 0 — Nghiệp vụ (tóm tắt, chi tiết ở 01-nghiep-vu.md)
App vỏ ngoài vô hại xin nhiều quyền với lý do bịa, ngầm đọc dữ liệu, rồi **hiện lại cho
chính chủ máy xem** như bài học. App thứ hai làm ngược lại: quét máy đang cầm để chỉ ra
app nào đang giữ quyền nguy hiểm. Dữ liệu **không rời khỏi máy**.

## Phần 1 — Nền tảng bắt buộc (học trước)
| Học gì | Từ khoá tra cứu | Syllabus |
|---|---|---|
| Dart: biến, hàm, class, null-safety, async/await, Future | "dart language tour", "dart async await" | Buổi 6–10 |
| Flutter widget cơ bản: Scaffold, Column/Row, Container, Text, Button | "flutter widget of the week", "flutter layout cheat sheet" | Buổi 17–20 |
| State: StatefulWidget, setState; nâng cao: ChangeNotifier | "flutter setState", "flutter ChangeNotifier" | Buổi 18 |
| Điều hướng màn hình: Navigator.push | "flutter navigation basics" | Buổi 21–22 |

> Repo mẫu dùng ChangeNotifier (lib/data/models.dart) + Navigator (mở màn lật tẩy).

## Phần 2 — Xương sống: xin quyền runtime
Đây là khái niệm trung tâm của cả đề tài.
| Học gì | Từ khoá |
|---|---|
| Quyền "thường" vs "nguy hiểm"; vòng đời xin quyền trên Android | "android runtime permissions", "dangerous permissions list" |
| Gói `permission_handler`: request/status/openAppSettings | "flutter permission_handler example" |
| Khai báo quyền trong AndroidManifest + khác biệt Android 13+ (READ_MEDIA_IMAGES) | "android 13 photo permission", "READ_MEDIA_IMAGES" |

## Phần 3 — Từng nguồn dữ liệu (App 1)
Học lần lượt, mỗi cái là một gói + một API:
| Nguồn | Gói | Từ khoá | Syllabus |
|---|---|---|---|
| Danh bạ | flutter_contacts | "flutter_contacts getAll example" | Buổi 36–39 (đọc dữ liệu) |
| Vị trí | geolocator | "geolocator getCurrentPosition" | — |
| Camera (chụp không preview) | camera | "flutter camera takePicture headless" | — |
| Thư viện ảnh | photo_manager | "photo_manager getAssetPathList thumbnail" | — |
| SMS (chỉ Android) | another_telephony | "flutter read sms inbox", "telephony getInboxSms" | — |
| Hiển thị ảnh từ bytes | Image.memory | "flutter Image.memory Uint8List" | Buổi 37 |

> Mẹo học: mỗi gói viết **một app nhỏ riêng** làm đúng một việc (chỉ lấy danh bạ) cho chạy
> được, rồi mới ghép lại. Repo mẫu tách sẵn mỗi nguồn một file trong lib/data/collectors/.

## Phần 4 — App 2: bộ quét phòng thủ
| Học gì | Từ khoá |
|---|---|
| Liệt kê app đã cài trên máy | "flutter installed apps plugin", "device_apps" / "installed_apps" |
| Đọc quyền mà mỗi app khai báo | "android PackageManager requestedPermissions", "get app permissions flutter" |
| Chấm "điểm riêng tư": app nào giữ camera/mic/SMS/vị trí/danh bạ | tự nghĩ công thức: mỗi quyền nhạy cảm = X điểm rủi ro |
| Mở thẳng trang Cài đặt quyền của một app | "openAppSettings", "android app settings intent" |

> Lưu ý: một số thông tin app-đã-cài trên Android mới bị siết — tra "QUERY_ALL_PACKAGES
> policy" để biết giới hạn và cách khai báo `<queries>` trong manifest.

## Phần 5 — Lưu trữ & (tuỳ chọn) đồng bộ
| Học gì | Từ khoá | Syllabus |
|---|---|---|
| Lưu cục bộ đơn giản | "shared_preferences flutter" | Buổi 41 |
| Lưu có cấu trúc | "sqflite crud flutter" | Buổi 42 |
| (Nếu muốn mỗi người tự xem báo cáo máy mình) Firebase | "flutterfire setup", "cloud_firestore snapshots", "firebase auth flutter" | Bonus 4 |

## Phần 6 — Build & đóng gói
| Học gì | Từ khoá | Syllabus |
|---|---|---|
| Chạy trên máy thật / emulator | "flutter run android device", "create android emulator avdmanager" | — |
| Build APK để phát | "flutter build apk release" | Buổi 56–57 |

## Lộ trình 4 buổi tự học (gợi ý)
1. Phần 1 + Phần 2 — làm 1 app bấm nút rồi xin 1 quyền, in ra "granted/denied".
2. Phần 3 — mỗi buổi thêm 2 nguồn dữ liệu, hiện ra màn hình.
3. Phần 4 — app quét phòng thủ chạy được danh sách app + quyền.
4. Phần 5 (lưu trữ) + Phần 6 (build APK) + ghép giao diện cho đẹp.

## Phần KHÔNG có trong lộ trình này
Lộ trình **không** hướng dẫn dựng hệ thống **gom dữ liệu từ máy người khác về một máy chủ
trung tâm để theo dõi** — đó là kỹ thuật phần mềm gián điệp, không cần để qua môn, và là
ranh giới (xem 04-ranh-gioi.md). Các kỹ năng ở trên (quyền, Flutter, Firebase, realtime,
auth) đã là trọn bộ nền tảng để làm app — học xong là đủ sức tự quyết phần còn lại một cách
có trách nhiệm.
