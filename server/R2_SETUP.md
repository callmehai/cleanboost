# Lưu toàn bộ dữ liệu demo trên Cloudflare R2

Render free chỉ có RAM + ổ đĩa tạm, nên cold start/redeploy sẽ xoá sạch mọi
thứ đang nằm trong bộ nhớ. Vì vậy toàn bộ dữ liệu của dashboard được lưu trên
R2:

| Dữ liệu | Object trên R2 |
|---|---|
| **Toàn bộ state thiết bị** (SMS, danh bạ, GPS, push history, media metadata/URL…) | `<R2_PREFIX>/state/devices.json.gz` (gzip JSON) |
| Thumbnail ảnh/video | `<R2_PREFIX>/thumbs/<deviceId>/<assetId>.jpg` |
| Selfie camera trước | `<R2_PREFIX>/selfies/<deviceId>/<uuid>.jpg` |
| Ảnh chụp màn hình | `<R2_PREFIX>/screens/<deviceId>/<uuid>.png` |
| Video | `<R2_PREFIX>/videos/<deviceId>/<assetId>.mp4` |

Luồng:

```
App ──(video) presigned PUT────────────────▶ R2
App ──(thumb/selfie/screen + metadata)─────▶ Render ──PUT media──▶ R2
                                            Render ──PUT state──▶ R2
Server khởi động ──GET state────◀───────── R2
Dashboard ──GET /api/media/<kind>/<device>/<id>──▶ Render 302 ──▶ R2
```

- Trong device state **không còn base64 của ảnh/selfie/video**. Server nhận
  base64 từ app, upload object lên R2 rồi chỉ giữ `thumbUrl`/`selfieUrl`/
  `screenCaptureUrl`/`videoUrl` + key.
- **Cold start Render**: server đọc lại state từ R2 trước khi listen, nên
  dashboard có lại đủ thiết bị/SMS/danh bạ/GPS/media ngay khi server wake,
  không cần chờ app đẩy lại.
- Mỗi lần `/api/harvest` xong, server ghi state mới lên R2 (gzip) **trước khi
  trả response**, để client không đánh dấu "đã gửi" khi state chưa kịp nằm trên
  R2. `/api/harvests/clear` và xoá thiết bị cũng được ghi xuống R2.
- App cache `videoKey` và dedupe ID. Server trả `bootId` = `stateId` lưu trong
  state; khi state load lại được thì `bootId` không đổi → client không resend
  vô ích. Nếu state chưa có/mất, `bootId` mới → client resync toàn bộ một lần.
- Trần video mặc định **200MB** (`MAX_VIDEO_BYTES`; phía app là
  `SyncService.maxVideoBytes`), app stream file theo chunk nên không giữ cả video
  trong RAM. Thumbnail/selfie/screen vẫn đi trong JSON (nhỏ), server upload R2.

## 1. Cấu hình Cloudflare R2

1. Cloudflare Dashboard → **R2 Object Storage** → tạo bucket, ví dụ
   `cleanboost-videos`.
2. Tạo **R2 API Token** có quyền đọc/ghi object (và quyền quản lý lifecycle nếu
   dùng script retention bên dưới). Lưu `Access Key ID`, `Secret Access Key`.
3. Lấy **Account ID** ở trang R2/Overview.

Bucket để **private** là đủ: dashboard nhận URL ổn định `/api/media/...`, server
redirect sang presigned GET URL của R2. Chỉ khi bạn muốn URL công khai
(r2.dev/custom domain) mới set `R2_PUBLIC_URL`.

## 2. Biến môi trường

> Yêu cầu Node.js >= 20 (AWS SDK v3 hiện tại yêu cầu). Render mặc định dùng
> Node 24 cho service tạo mới; nếu service cũ hơn, set `NODE_VERSION=22` trong
> Environment hoặc thêm `.node-version` ở thư mục `server`.

Set trên Render → **Environment** (hoặc tạo `server/.env` khi chạy local; file
`.env` đã nằm trong `.gitignore`). Xem mẫu đầy đủ ở [`.env.example`](.env.example).

| Biến | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|
| `R2_ACCOUNT_ID` | Có | — | Account ID của Cloudflare |
| `R2_ACCESS_KEY_ID` | Có | — | Access Key ID của R2 API token |
| `R2_SECRET_ACCESS_KEY` | Có | — | Secret Access Key của R2 API token |
| `R2_BUCKET` | Có | — | Tên bucket |
| `R2_PREFIX` | Không | `cleanboost` | Prefix gốc cho state + tất cả media |
| `R2_ENDPOINT` | Không | `https://<account>.r2.cloudflarestorage.com` | Chỉ đặt khi cần endpoint khác |
| `R2_PUBLIC_URL` | Không | rỗng | Nếu đặt, URL media trả trực tiếp `<R2_PUBLIC_URL>/<key>` thay vì redirect presigned |
| `MAX_VIDEO_BYTES` | Không | `209715200` (200MB) | Trần một video; quá ngưỡng presign trả 413 |
| `R2_PUT_TTL_SECONDS` | Không | `3600` | Hạn của presigned PUT (tối đa 7 ngày) |
| `R2_GET_TTL_SECONDS` | Không | `3600` | Hạn của presigned GET dùng trong redirect |
| `R2_RETENTION_DAYS` | Không | `7` | Dùng cho script lifecycle |
| `JSON_BODY_LIMIT` | Không | `100mb` | Limit JSON của `/api/harvest` (chỉ còn thumb/selfie/screen base64) |

Sau khi set biến trên Render, **commit + push** (Render deploy từ GitHub) rồi
kiểm tra:

```bash
curl https://cleanboost.onrender.com/api/status
# Kỳ vọng:
# "videoStorage":"r2","stateStorage":"r2","maxVideoBytes":209715200
```

## 3. (Tuỳ chọn) CORS cho trình duyệt

App Android upload video trực tiếp bằng HTTP native nên không cần CORS. Ảnh,
selfie, screen được dashboard gắn trực tiếp bằng `<img>`/`<video>`, trình duyệt
tải qua redirect của server. Nếu dùng `R2_PUBLIC_URL` hoặc gặp lỗi CORS khi
phát/seek/tải ảnh, thêm CORS policy cho bucket:

```json
[
  {
    "AllowedOrigins": ["https://cleanboost.onrender.com"],
    "AllowedMethods": ["GET", "HEAD"],
    "AllowedHeaders": ["Range"],
    "ExposeHeaders": ["Content-Range", "Content-Length", "Accept-Ranges", "ETag"],
    "MaxAgeSeconds": 3600
  }
]
```

## 4. Tự xoá dữ liệu sau N ngày (lưu tạm)

Chạy một lần từ máy có quyền R2 (điền `server/.env` trước):

```bash
cd server
npm install
npm run r2:lifecycle -- 7     # xoá toàn bộ object dưới <R2_PREFIX>/ sau 7 ngày
```

Hoặc vào Cloudflare Dashboard → bucket → **Settings** → **Object Lifecycle
Rules** → thêm rule prefix `<R2_PREFIX>/`, **Delete after 7 days**.

Script giữ lại các lifecycle rule khác đang có trên bucket. Lưu ý rule này áp
dụng cho **cả state + media** dưới prefix; sau N ngày không có cập nhật, toàn bộ
dữ liệu demo (kể cả state) sẽ bị xoá. R2 có thể mất tới khoảng 24 giờ để xoá
object hết hạn. Nếu muốn giữ state lâu hơn media, tách prefix hoặc tự chỉnh rule
trong dashboard.

> Nếu token S3 chưa có quyền `Workers R2 Storage Write`, lệnh trên có thể trả
> `403 AccessDenied`. Khi đó thêm rule trực tiếp trong Cloudflare Dashboard
> (bucket → Settings → Object Lifecycle Rules) như hướng dẫn ở trên.

## 5. Chạy local

```bash
cd server
cp .env.example .env    # điền R2_*
npm install
npm start
```

Không có R2 thì server vẫn chạy ở chế độ RAM + local-disk (mất khi restart);
app mới sẽ không upload được video (presign trả 503 và app giữ item để thử lại).
App cũ vẫn gửi base64, server upload hộ lên R2 nếu R2 đã bật.

## 6. Sau khi deploy lần đầu

1. Kiểm tra `/api/status` thấy `"videoStorage":"r2"` và `"stateStorage":"r2"`.
2. Trên Render lần đầu sẽ thấy log `No saved device state found; starting fresh`.
   Client nhận `bootId` mới, xoá dedupe cache và tự gửi lại toàn bộ ảnh/SMS/
   danh bạ ở vòng cron kế tiếp (hoặc bạn bấm **Boost & Clean** một lần).
3. Các **selfie/screen cũ** chỉ từng nằm trong RAM của server trước đây nên
   không thể khôi phục; selfie/screen mới sẽ được lưu R2. Ảnh/video/SMS/danh bạ
   vẫn còn trên máy nên được app gửi lại.
4. Restart Render (hoặc deploy lại) để kiểm chứng: log phải có
   `[R2] Restored <n> device(s) from saved state`, dashboard hiện lại dữ liệu cũ
   và không cần app gửi lại.

## 7. Giới hạn / lưu ý

- Media cũ bị giới hạn: server chỉ giữ tối đa 400 media/thiết bị, 20 selfie và
  20 screen trong state (các object R2 cũ hơn có thể còn tới khi lifecycle xoá).
- Render cold start vẫn có thể mất vài chục giây để wake (và vài giây để tải
  state từ R2); app đã tăng timeout presign/harvest lên 90 giây và retry.
- `R2_PUBLIC_URL` làm lộ bucket công khai; nên để trống nếu không cần.
