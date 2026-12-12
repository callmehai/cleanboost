# CleanBoost — Demo lỗ hổng "cấp quyền bừa" (PRM Bonus)

> ⚠️ **Đây là sản phẩm GIÁO DỤC an toàn thông tin.** App cố tình đóng vai một app
> "dọn rác" vô hại để cho thấy: chỉ cần người dùng bấm "Cho phép" vài lần, một app
> tầm thường đã lấy được danh bạ, vị trí, ảnh, tin nhắn (kể cả OTP) và chụp lén
> gương mặt họ. Mục tiêu là **dạy người dùng cảnh giác khi cấp quyền**, không phải
> để hại ai. Đọc docs/04-ranh-gioi.md trước khi demo.

## Ý tưởng một câu
App "tăng tốc điện thoại" xin một loạt quyền với lý do nghe hợp lý -> ngầm thu thập
dữ liệu -> một màn hình "lật tẩy" cho người dùng (và cả lớp) thấy app vừa lấy gì của họ,
kèm bài học phòng tránh.

## Chạy thử
Yêu cầu: Flutter 3.50+, một **máy Android thật** (SMS/đọc danh bạ không chạy trên web/emulator rỗng).

```bash
flutter pub get
flutter run            # cắm điện thoại Android, bật USB debugging
```

Trên màn chính bấm **"TĂNG TỐC & DỌN RÁC"** -> cho phép các quyền -> **nhấn giữ** chữ
"CleanBoost" ở góc trên trái để mở màn **báo cáo lật tẩy**.

## Tài liệu (đọc theo thứ tự)
| File | Cho ai | Nội dung |
|---|---|---|
| docs/01-nghiep-vu.md | **Cả nhóm** | Sản phẩm là gì, câu chuyện, kịch bản demo, bài học — không cần biết code |
| docs/02-ke-hoach-code.md | Người code | Kiến trúc, cây thư mục, MVP vs giai đoạn 2, chia việc, lịch |
| docs/03-kich-ban-demo.md | Người thuyết trình | Kịch bản 5 phút + câu hỏi thầy hay hỏi |
| docs/04-ranh-gioi.md | **Cả nhóm** | Ranh giới đạo đức & pháp lý — bắt buộc đọc |

## Trạng thái
- **MVP (xong):** 1 app, thu thập **danh bạ, vị trí, ảnh, SMS, selfie chụp lén**, màn lật tẩy + bài học. Chạy trên 1 máy, không cần backend.
- **Giai đoạn 2 (kế hoạch):** tách thêm **app quản trị (dashboard)** xem dữ liệu nhiều máy theo thời gian thực qua Firebase — xem docs/02.
