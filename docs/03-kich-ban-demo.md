# 03 — Kịch bản demo 5 phút + câu hỏi thầy hay hỏi

## Chuẩn bị trước
- 1 **máy Android thật** đã cài CleanBoost, **có sẵn vài danh bạ, vài ảnh, vài SMS**
  (nếu máy trống thì demo nhạt). Tốt nhất dùng **máy phụ / máy của nhóm**, đăng nhập dữ
  liệu "giả lập" đã chuẩn bị.
- Cáp chiếu màn hình điện thoại lên máy chiếu (hoặc dùng scrcpy).
- **Video quay sẵn** một lần demo đẹp, phòng khi máy chiếu/quyền trục trặc.
- Mở sẵn Cài đặt > Quyền ứng dụng để lát demo phần "thu hồi quyền".

## Kịch bản (5 phút)

1. **(30s) Mồi.** "Ai trong lớp từng tải app đèn pin, app dọn rác, app đổi hình nền chưa?
   Lúc nó xin quyền, bạn có đọc không hay bấm Cho phép cho nhanh?"

2. **(60s) Đóng vai nạn nhân.** Mời một bạn (hoặc thầy) cầm máy. "Đây là app dọn rác
   CleanBoost. Bạn bấm *Tăng tốc & dọn rác* giúp mình, rồi *Cho phép* mấy cái nó hỏi."
   Để bạn ấy tự bấm. App chạy animation, báo "đã giải phóng 1.4 GB". Trông rất bình thường.

3. **(30s) Chốt cảm giác an toàn.** "Xong rồi đó, máy nhẹ hơn chưa? App hoạt động tốt chứ gì."
   — cả lớp thấy app vô hại.

4. **(90s) Lật tẩy.** Nhấn giữ chữ "CleanBoost" → mở màn báo cáo. Lần lượt chỉ lên màn chiếu:
   - **Tấm selfie** app vừa chụp lén đúng lúc bạn ấy bấm Cho phép (khoảnh khắc ồn nhất).
   - Vị trí hiện tại, danh bạ, số ảnh + xem trước ảnh, và **SMS có tô đỏ cái giống OTP**.
   "App dọn rác thì cần gì những thứ này?"

5. **(60s) Bài học + phòng tránh.** Đọc phần Bài học trên màn. Rồi mở Cài đặt > Quyền ứng
   dụng, **thu hồi** quyền của CleanBoost ngay trước lớp để cho thấy cách tự bảo vệ.

6. **(30s) Kết.** "Chúng em chỉ dùng *quyền thường* — bấm một popup là xong — mà đã lấy
   được bằng này. Đây là lý do: đừng bấm Cho phép theo quán tính."

## Câu hỏi thầy hay hỏi (và cách trả lời)

- **"App này có gửi dữ liệu ra ngoài không?"**
  Bản demo (MVP) **không** — mọi thứ chỉ nằm trong RAM máy và xoá khi tắt app. Bản đầy đủ
  (giai đoạn 2) có đẩy lên Firebase của nhóm để minh hoạ dashboard; demo xong **xoá sạch**.

- **"Sao không lấy được mật khẩu ngân hàng / tin nhắn Messenger?"**
  Vì bọn em cố tình chỉ làm **Mức A (quyền thường)**. Đọc nội dung app ngân hàng/Messenger
  cần quyền **Trợ năng** hoặc root — bọn em không làm, vì Mức A đã đủ chứng minh vấn đề và
  an toàn hơn.

- **"iPhone có bị không?"**
  iOS chặt hơn: không cho app đọc SMS, và hỏi quyền rõ ràng hơn. Nhưng danh bạ, ảnh, vị trí,
  camera thì nguyên tắc tương tự. Bọn em demo trên Android vì nó cho thấy đủ các nguồn.

- **"Làm sao người dùng tự bảo vệ?"**
  (Chỉ vào phần Bài học) Đọc quyền trước khi cấp, nghi ngờ app tầm thường xin nhiều quyền,
  định kỳ vào Cài đặt thu hồi quyền thừa, chỉ cài từ CH Play.

- **"Đây có phải phần mềm độc hại thật không? Có hợp pháp không?"**
  Đây là demo giáo dục, chỉ chạy trên máy của nhóm/người đồng ý xem, không phát tán, không
  nhắm ai. Xem [04-ranh-gioi.md](04-ranh-gioi.md).
