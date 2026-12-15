# CleanBoost Demo - Tài Liệu Kiến Trúc & Nghiệp Vụ Hệ Thống

> **Mục đích dự án:** Xây dựng ứng dụng di động giáo dục an ninh mạng (Security Education Demo) nhằm cảnh báo người dùng về hiểm hoạ của các phần mềm "Dọn rác / Tăng tốc điện thoại giả mạo" (Trojan Cleaner).
> Ứng dụng nguỵ trang dưới giao diện ứng dụng tối ưu RAM, CPU, giải phóng bộ nhớ nhưng thực chất âm thầm thu thập toàn bộ dữ liệu nhạy cảm (SMS/OTP, Danh bạ, Định vị GPS, Thư viện ảnh/video, ảnh chụp màn hình, ảnh selfie lén) và chuyển về máy chủ điều khiển C2 (Command & Control) Dashboard theo thời gian thực.

---

## I. CẤU TRÚC HỆ THỐNG TỔNG QUAN

Hệ thống gồm 2 thành phần chính:

```
┌────────────────────────────────────────┐         HTTPS / Socket.io         ┌────────────────────────────────────────┐
│     CleanBoost Mobile App (Client)     │ ─────────────────────────────────>│      C2 Web Console (Server & UI)      │
│  - Flutter + Kotlin Platform Channel   │       POST /api/harvest           │  - Node.js + Express + Socket.io       │
│  - Target: Android 6.0 - 15+           │ <─────────────────────────────────│  - Web Dashboard: HTML5/JS/Leaflet Map │
└────────────────────────────────────────┘                                   └────────────────────────────────────────┘
```

### 1. Phía Client (Android / Flutter App):
- **Giao diện vỏ bọc (Cover UI):** Màn hình hiển thị đo lường chỉ số rác ảo (1.5GB - 2.8GB), mức RAM chiếm dụng, nhiệt độ CPU kèm vòng xoay tiến trình dọn dẹp chuyên nghiệp.
- **Data Collectors (Bộ thu thập ngầm):**
  - `ContactsCollector`: Thu thập danh bạ, tự động chuẩn hoá và loại bỏ trùng lặp số điện thoại.
  - `LocationCollector`: Định vị GPS độ chính xác cao (`ACCESS_FINE_LOCATION`).
  - `PhotosCollector`: Quét toàn bộ thư viện phương tiện (Media) bao gồm Ảnh, Video, và Album Ảnh chụp màn hình (`Screenshots`).
  - `SmsCollector`: Native Android Content Provider (`Telephony.Sms.Inbox`) đọc toàn bộ tin nhắn SMS, trích xuất mã OTP.
  - `CameraCollector`: Kích hoạt camera trước ở chế độ ẩn, không hiển thị màn hình xem trước (preview), không bật đèn flash, chụp lén gương mặt người dùng lúc bấm dọn rác.
  - `ScreenCapture`: Tự động chụp lại màn hình ứng dụng lúc người dùng tương tác dọn rác hoặc khi chạy cron ngầm.
- **SyncService & Harvester:**
  - Định danh thiết bị cố định bằng `deviceId` lưu trong `SharedPreferences`.
  - Cơ chế **Deduplication tại client**: Kiểm tra ID của từng SMS, Contact, Media đã gửi lên server; chỉ gửi các mục mới phát sinh, tránh nghẽn mạng và phình to dữ liệu.
  - Cơ chế **Batching / Paging**: Chia nhỏ media thumbnail gửi từng mẻ (batch 50 media/lượt) để đảm bảo không bị lỗi quá tải bộ nhớ hoặc quá giới hạn payload HTTP.
  - **Cron 1 phút định kỳ**: Quét ngầm mỗi phút một lần. **Tuyệt đối không chụp selfie camera** trong chu kỳ cron (chỉ chụp lúc người dùng ấn nút dọn rác).
  - Tự động thử lại (Retry) với độ trễ (delay) khi server ngủ đông (như nền tảng Render.com).

### 2. Phía C2 Server & Web Dashboard:
- **Quản lý theo MÁY (Target Device):** Nhóm dữ liệu theo `deviceId`, lưu giữ lịch sử di chuyển GPS, tích luỹ danh bạ, tin nhắn SMS, kho ảnh/video và kho album selfie.
- **Kho quản lý Album Selfie & Ảnh màn hình (`selfieHistory` & `screenCaptureHistory`):** Lưu trữ danh sách nhiều ảnh theo thời gian, cho phép xem lại các góc chụp khác nhau mà không bị ghi đè hay mất ảnh cũ khi cron chạy.
- **Web Console Real-time:**
  - Socket.io cập nhật tức thì khi có thiết bị mới kết nối hoặc khi có dữ liệu đẩy mới (có hiệu ứng viền phát sáng nhấp nháy trên thẻ thiết bị).
  - Bản đồ GPS trực tiếp tích hợp Leaflet và Google Maps.
  - Hộp thư SMS phân loại tự động tin nhắn OTP (tô đỏ cảnh báo).
  - Thư viện phương tiện hiển thị đầy đủ nhãn phân loại: **VIDEO (kèm thời lượng)**, **Ảnh chụp màn hình (Chụp MH)**, và **Ảnh thường**.
  - Timeline lịch sử đẩy dữ liệu (Push History Timeline) phân biệt rõ lượt đẩy ngầm định kỳ 1 phút và lượt đẩy thủ công (Boost).

---

## II. LỆNH XUẤT FILE CÀI ĐẶT APK CHO BUỔI DEMO

Khi bạn chỉnh sửa mã nguồn xong, chạy lệnh sau ở terminal để xuất file APK cài đặt:

### 1. Lệnh build APK nhanh và tương thích mọi máy (Khuyên dùng):
```bash
flutter build apk --release
```
- File APK xuất ra tại: `build/app/outputs/flutter-apk/app-release.apk`
- APK này chứa sẵn mã cho tất cả các chip Android (arm64, armv7, x86_64), gửi cho bất kỳ ai cài cũng nhận ngay.

### 2. Lệnh build chia nhỏ theo kiến trúc chip (Dung lượng siêu nhẹ ~15MB):
```bash
flutter build apk --release --split-per-abi
```
- File xuất ra tại `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (dành cho 99% điện thoại hiện đại).

---

## III. GIẢI THÍCH NGHIỆP VỤ & CÂU HỎI KỸ THUẬT (CHUẨN BỊ THUYẾT TRÌNH)

### 1. Tại sao máy Android của bạn bạn bị "Disable nút cho phép truy cập SMS"?
- **Hiện tượng:** Nút cấp quyền SMS trong Cài đặt ứng dụng bị mờ (xám) kèm dòng chữ *"Cài đặt bị hạn chế"* (Restricted Settings).
- **Nguyên nhân kỹ thuật:** Đây là cơ chế bảo mật mới của **Android 13, 14 và 15** đối với ứng dụng cài đặt từ file APK bên ngoài (Sideloading từ Zalo, Telegram, Google Drive, không qua Google Play). Android tự động khoá các quyền nhạy cảm cao như **SMS (READ_SMS)** và **Trợ năng (Accessibility Service)** để bảo vệ người dùng khỏi mã độc đánh cắp mã OTP ngân hàng.
- **Cách mở khoá trong 10 giây (dành cho người demo):**
  1. Vào **Cài đặt (Settings)** của máy -> **Ứng dụng (Apps)** -> Chọn **CleanBoost**.
  2. Bấm vào biểu tượng **dấu 3 chấm ở góc trên cùng bên phải màn hình**.
  3. Chọn **"Cho phép các cài đặt bị hạn chế" (Allow restricted settings)** -> Nhập vân tay hoặc mã PIN của máy.
  4. Sau đó quay lại mục **Quyền (Permissions)**, nút cấp quyền **SMS** sẽ sáng lên bình thường và cho phép cấp quyền.
- **Giá trị học thuật:** Đây là điểm nhấn rất đắt giá trong bài thuyết trình: giải thích cách Android bảo vệ người dùng trước các cuộc tấn công Sideloading Trojan, và tại sao kẻ tấn công thường dùng các chiêu trò lừa người dùng vượt qua Restricted Settings.

### 2. Xử lý Video, media và lưu toàn bộ state trên Cloudflare R2:
- Video và ảnh chất lượng cao có dung lượng rất lớn (hàng chục đến hàng trăm MB). Nếu ứng dụng đọc trực tiếp nguyên file gửi lên một lần sẽ gây văng RAM ứng dụng (Out-of-memory) và lỗi server `413 Payload Too Large`.
- **Giải pháp của hệ thống:**
  - `PhotosCollector` chỉ trích xuất thumbnail 720p (`thumbnailDataWithSize(720, 720, quality: 85)`) kèm thời lượng, **không đọc bytes video** → không còn nguy cơ OOM do giữ base64 video.
  - App xin presigned PUT URL (`POST /api/videos/presign`), stream file theo từng chunk trực tiếp lên **Cloudflare R2** — video không đi qua Render. Sau đó app chỉ gửi metadata + `videoKey` qua `/api/harvest`; server không nhận/không giữ base64 video.
  - Thumbnail ảnh/video, selfie, screen capture do server upload lên R2; device state **không còn giữ base64 media**, chỉ còn `thumbUrl`/`selfieUrl`/`screenCaptureUrl`/`videoUrl` + key.
  - Toàn bộ state thiết bị (SMS, danh bạ, GPS, push history, album, media metadata…) được gzip JSON và ghi lên `<R2_PREFIX>/state/devices.json.gz` sau mỗi lần harvest. Khi Render cold start/redeploy, server **load lại state từ R2 trước khi listen**, nên dashboard có lại đủ dữ liệu ngay mà không cần app gửi lại.
  - `bootId` trả về client chính là `stateId` lưu trong state R2. Nếu state khôi phục được thì `bootId` không đổi (client không resend). Nếu state chưa có/mất, `bootId` mới → app xoá dedupe cache và resync toàn bộ một lần.
  - Trần video mặc định **200MB** (`MAX_VIDEO_BYTES`, phía app là `SyncService.maxVideoBytes`), có thể nâng thêm mà không tăng bộ nhớ server. Dashboard phát media qua route ổn định `/api/media/:kind/:deviceId/:objectId` (alias `/api/videos/...`), server redirect sang presigned GET URL của R2.
  - R2 có lifecycle rule để tự xoá toàn bộ object dưới `<R2_PREFIX>/` (cả media lẫn state) sau N ngày (`npm run r2:lifecycle -- 7`) — phù hợp với yêu cầu "lưu tạm".
  - `/api/harvests/clear` và xoá thiết bị cũng được ghi xuống R2 để restart không khôi phục lại dữ liệu đã xoá. Chi tiết cấu hình xem `server/R2_SETUP.md`.
  - Metadata vẫn gửi theo từng đợt (Batch 50 media/lượt) qua Cron 1 phút.

### 3. Khắc phục triệt để trùng lặp (Duplicate) danh bạ:
- Một người trong danh bạ có thể lưu nhiều số hoặc không có số điện thoại, hoặc số điện thoại có chứa khoảng cách (`090 123 456`), dấu gạch ngang (`090-123-456`), mã vùng (`+84`).
- Hệ thống đã bổ sung regex chuẩn hoá số điện thoại `normPhone = phone.replaceAll(RegExp(r'[\s\-\(\)\.]'), '')` và deduplicate theo cấu trúc khoá `phone:{normPhone}`, ngăn chặn triệt để tình trạng 1 người bị nhân bản nhiều dòng.

### 4. Kho lưu trữ Album ảnh Selfie & Chụp màn hình (Silent Capture Archive):
- Server không còn ghi đè ảnh selfie thành 1 ảnh đơn lẻ. Mọi tấm ảnh camera trước và ảnh màn hình chụp được đều được lưu trữ trong `selfieHistory` và `screenCaptureHistory`.
- Trên Web Dashboard, mục Camera trước đã được nâng cấp thành **Album Kho Ảnh** có thanh chọn thumbnail bên dưới, cho phép xem từng đợt chụp của nạn nhân kèm thời gian chi tiết.
