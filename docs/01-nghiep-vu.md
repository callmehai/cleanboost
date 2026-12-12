# 01 — Nghiệp vụ: CleanBoost nói về cái gì

> Tài liệu cho **cả nhóm**. Đọc xong là hiểu sản phẩm, câu chuyện và phần demo —
> không cần biết code.

## 1. Vấn đề ngoài đời

Mỗi ngày ai cũng bấm "Cho phép" cho các popup xin quyền mà không đọc. Kẻ xấu lợi dụng
đúng thói quen đó: làm một app **trông vô hại** (đèn pin, dọn rác, game, đổi hình nền),
xin thật nhiều quyền với lý do nghe hợp lý, rồi **âm thầm lấy sạch dữ liệu** trong máy.

Đây **không phải** chuyện hacker phá mật khẩu hay bẻ khoá mã hoá. Lỗ hổng nằm ở **con
người**: người dùng tự tay trao quyền. Ở Việt Nam, rất nhiều vụ mất tiền, lộ ảnh, bị
theo dõi bắt đầu đúng kiểu này.

## 2. Sản phẩm của nhóm

Một app tên **CleanBoost** — vỏ ngoài là app "tăng tốc / dọn rác điện thoại" chạy thật
(có nút dọn rác, có animation, báo "đã giải phóng 1.4 GB"). Nhưng khi người dùng bấm dọn
rác và cho phép các quyền, app **ngầm thu thập**:

| Lấy được | Lý do bịa app đưa ra | Thực chất app dọn rác có cần không? |
|---|---|---|
| Danh bạ | "để gộp liên hệ trùng" | Không |
| Vị trí | "để tối ưu theo nhà mạng khu vực" | Không |
| Ảnh trong máy | "để tìm ảnh trùng, ảnh mờ" | Không |
| Tin nhắn SMS (kể cả OTP) | "để xoá SMS rác" | Không |
| Chụp lén ảnh camera trước | "để quét QR chia sẻ kết quả" | Không |

Sau đó có một **màn hình "lật tẩy"**: cho người dùng thấy toàn bộ những gì app vừa lấy —
tấm selfie chụp lén mặt họ, vị trí, danh bạ, ảnh, tin nhắn OTP — rồi kết bằng **bài học
phòng tránh**.

Thông điệp: *"App dọn rác thì cần gì danh bạ với tin nhắn của bạn?"*

## 3. Vì sao chọn đề tài này

- **Hợp thầy dạy bảo mật:** đúng một lỗ hổng an toàn thông tin thật, lại mang tính giáo dục.
- **Cả lớp muốn xem:** demo gây sốc (chiếu lên màn hình tấm ảnh vừa chụp lén một bạn).
- **Làm được trong 3–4 ngày:** thuần Flutter, không cần kỹ thuật cao siêu, không cần hack thật.
- **Đúng môn Mobile:** dùng camera, danh bạ, vị trí, SMS, lưu trữ — và (giai đoạn 2) có app
  quản trị realtime.

## 4. Giới hạn (chỉ làm "Mức A")

Nhóm **chỉ dùng các quyền thường** (danh bạ, vị trí, camera, ảnh, SMS) — những quyền chỉ
cần bấm một popup "Cho phép". Nhóm **KHÔNG** làm các đòn mạnh hơn như quyền Trợ năng
(đọc màn hình / bấm hộ), chiếm quyền thiết bị, hay root máy. Lý do: Mức A đã đủ gây sốc,
an toàn pháp lý hơn, và vừa sức 4 ngày.

Điều này cũng là một ý hay để nói khi thuyết trình: "Chúng em cố tình chỉ dùng quyền
thường — vậy mà đã lấy được bằng này thứ."

## 5. Ai lo phần gì (tóm tắt)

Chi tiết ở [02-ke-hoach-code.md](02-ke-hoach-code.md). Tóm tắt vai trò:

- **2 bạn code app** (vỏ ngoài + bộ thu thập) — xem kế hoạch code.
- **1 bạn lo giai đoạn 2** (app quản trị dashboard + Firebase).
- **1 bạn lo marketing + thuyết trình + quay video + làm tester** — vai này ăn nửa số điểm
  (điểm marketing), quan trọng ngang code.

Nếu "mình code hết" như đã bàn, thì 3 bạn còn lại tập trung: **hiểu nghiệp vụ để thuyết
trình & trả lời thầy**, lo **marketing (video TikTok, landing page, slide)**, và **test
app trên nhiều máy** trước buổi demo.

## 6. Bài học app truyền tải (phần kết của demo)

1. Trước khi bấm "Cho phép", hỏi: *app này cần quyền đó để làm gì?*
2. App càng tầm thường mà xin càng nhiều quyền thì càng đáng ngờ.
3. Vào **Cài đặt > Quyền riêng tư / Quyền ứng dụng** để xem và **thu hồi** quyền đã trót cấp.
4. Chỉ cài app từ nguồn tin cậy (CH Play), cảnh giác APK lạ gửi qua Zalo/Facebook.
5. Mất tiền vì lừa đảo thường bắt đầu từ **một app lạ xin quyền**, không phải từ hacker giỏi.
