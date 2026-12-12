# 04 — Ranh giới đạo đức & pháp lý (BẮT BUỘC đọc)

Đề tài này dựng lại một kỹ thuật tấn công thật. Giữ đúng các ranh giới sau thì nó là
**bài giảng an toàn thông tin**; làm sai thì thành **hành vi vi phạm**. Không có vùng xám.

## Được làm
- Cài và chạy **chỉ trên máy của nhóm**, hoặc máy của người đã **đồng ý xem demo**.
- Dữ liệu thu được chỉ để **hiện lên cho chính người đó + cả lớp thấy**, rồi **xoá ngay**.
- Dùng **dữ liệu giả lập** (danh bạ mẫu, ảnh mẫu, SMS mẫu) đặt sẵn trên máy demo.
- Nói **rõ ràng với người cầm máy và cả lớp** rằng đây là mô phỏng giáo dục.

## KHÔNG được làm
- **Không** cài lén lên máy người khác, không gửi APK cho người lạ "thử cho vui".
- **Không** lưu trữ lâu dài hay **gửi dữ liệu thật** của người khác đi đâu (kể cả giai đoạn 2:
  chỉ dùng tài khoản/dữ liệu của nhóm, và **xoá Firebase sau demo**).
- **Không** nhái thương hiệu thật (logo/tên CH Play, ngân hàng, cơ quan nhà nước).
- **Không** đưa app lên CH Play hay bất kỳ chợ ứng dụng nào. Đây là **APK local để demo**.
- **Không** dùng để lấy dữ liệu thật của bạn bè/người thân mà họ không biết — kể cả "đùa".

## Vì sao nghiêm túc
Theo **Luật An ninh mạng** và **Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15** (hiệu lực từ
2026-01-01), thu thập trái phép dữ liệu cá nhân (danh bạ, vị trí, ảnh, tin nhắn, dữ liệu
sinh trắc) là hành vi bị cấm và có thể bị xử lý. Sự khác nhau giữa "đồ án bảo mật" và "phần
mềm gián điệp" **chỉ nằm ở sự đồng ý và phạm vi** — nên phải giữ đúng.

## Checklist trước và sau buổi demo
Trước:
- [ ] Máy demo là máy nhóm, dữ liệu trên đó là dữ liệu giả lập hoặc của chính nhóm.
- [ ] Người cầm máy biết đây là demo.
- [ ] (Giai đoạn 2) Firebase chỉ chứa dữ liệu nhóm.

Sau:
- [ ] Bấm nút **Xoá sạch dữ liệu** trong màn lật tẩy.
- [ ] Gỡ app khỏi các máy mượn.
- [ ] (Giai đoạn 2) Xoá sạch dữ liệu trên Firebase.
- [ ] Không còn bản APK nào lưu hành ngoài nhóm.

> Trình bày đúng khung "tấn công để phòng thủ, trong phạm vi được phép" chính là cách
> người làm bảo mật chuyên nghiệp làm việc — và là điểm cộng lớn với thầy.
