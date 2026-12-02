# Bài làm DevOps – ShopLite

Họ tên: Doãn Ngọc Duy
Mã sinh viên:
Lớp: CNTT4
Repository: https://github.com/duydoan169/-HN-KS24-CNTT4_DevOps_DanhGiaNangLuc_De04

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile  - [ ] 4.2.2 docker-compose  - [ ] 4.2.3 CI

Ghi chú: các mục 4.2 hoàn thành ở Pha 2 (có AI hỗ trợ), không tính là tự làm ở mốc 1.

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose up` báo dịch vụ `web` phụ thuộc dịch vụ không tồn tại (`api`) | `depends_on: api` trong khi dịch vụ tên `shop` | Đổi thành `depends_on: shop` kèm `condition: service_healthy` | `docker compose -f junior/docker-compose.yml up -d --build` |
| 2 | Container `web` không khởi động hoặc báo lỗi mount | Volume gắn thư mục `./nginx` vào đường dẫn tệp `default.conf` | Đổi thành `./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro` | `docker compose -f junior/docker-compose.yml ps` |
| 3 | Log `shop`: không tìm thấy CSDL `shoplite` | `POSTGRES_DB: shop` lệch với `DB_NAME: shoplite` | Đặt `POSTGRES_DB: shoplite` | `docker compose -f junior/docker-compose.yml logs shop` |
| 4 | Lần khởi động đầu trên volume trống: `shop` lỗi kết nối rồi phải khởi động lại | Không có healthcheck cho `db`, `depends_on` không có điều kiện | Thêm healthcheck `pg_isready` cho `db`; `shop` dùng `condition: service_healthy` | `docker compose -f junior/docker-compose.yml down -v`, `up -d --build`, `docker inspect --format '{{.RestartCount}}' shoplite-tk-shop-1` (kết quả 0) |
| 5 | Truy cập qua cổng 8085 trả 502 Bad Gateway | `proxy_pass` trỏ cổng 8080, ứng dụng chạy cổng 9090 | Sửa thành `proxy_pass http://shop:9090` | `curl -i localhost:8085/api/products` (200) |
| 6 | `shop` ở trạng thái unhealthy | HEALTHCHECK trong image gọi cổng 8080, ứng dụng chạy cổng 9090 | Khai báo healthcheck riêng cho `shop` gọi cổng 9090 | `docker compose -f junior/docker-compose.yml ps` (db, shop đều healthy) |

### Pipeline phát hành (release.yml): lỗi đã sửa

| # | Hiện tượng | Nguyên nhân | Cách sửa |
|---|---|---|---|
| 1 | Push tag không kích hoạt pipeline | Trigger là `release: published` | Đổi thành `push: tags: ['phat-hanh-*']` |
| 2 | Bước `setup-java` lỗi | Thiếu tham số bắt buộc `distribution` | Thêm `distribution: temurin` |
| 3 | Bước test lỗi | Gọi `gradlew` thay vì `./gradlew`, chưa cấp quyền thực thi | Dùng `chmod +x gradlew && ./gradlew test` |
| 4 | Đẩy image bị từ chối | Thiếu quyền `packages: write` | Thêm `packages: write` vào `permissions` |
| 5 | Image không được đẩy lên GHCR | `push: false` | Đổi thành `push: true` |
| 6 | Tên image không hợp lệ nếu tài khoản có chữ hoa | GHCR yêu cầu tên chữ thường | Chuyển tên chủ sở hữu sang chữ thường bằng `${GITHUB_REPOSITORY_OWNER,,}` |

Phần nâng cao: test chạy trước bước đẩy image, gắn thêm tag `latest`, truyền `APP_VERSION` bằng `build-args` để `/api/version` trả đúng tên tag.

Lệnh kiểm chứng: `docker run -e SPRING_PROFILES_ACTIVE=local -p 8080:8080 ghcr.io/<tk>/shoplite-shop:phat-hanh-1` rồi `curl localhost:8080/api/version`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Soạn Dockerfile, docker-compose.yml, ci.yml cho mục 4.2 | Dockerfile nhiều giai đoạn (gradle JDK 17, JRE alpine, user thường, HEALTHCHECK); compose có healthcheck, volume, network; CI có cache Gradle và artifact | Giữ, vì khớp yêu cầu đề và `build.gradle`; kiểm chứng bằng build và chạy thử |
| 2 | Kiểm tra `.gitignore` | Đổi `.env` và `.env.*` thành `.env*` kèm `!.env.example` | Giữ, vì đề yêu cầu mọi tệp bắt đầu bằng `.env` |
| 3 | Kiểm tra `run_db.sh` | Phát hiện lỗi `-- memory` (thừa dấu cách) | Sửa thành `--memory 256m`, vì lỗi làm lệnh `docker run` thất bại |
| 4 | Rà soát `junior/docker-compose.yml` | Chỉ ra 6 lỗi (mục 1 đến 6 ở bảng sự cố) và đưa bản sửa | Giữ toàn bộ, kiểm chứng bằng `down -v` rồi `up -d --build` |
| 5 | Rà soát `default.conf` và `release.yml` | Sửa cổng proxy; sửa trigger, quyền, distribution, `push: true`, chữ thường cho tên image, thêm `latest` và `build-args` | Giữ, vì đúng yêu cầu 4.3.2 và 4.3.4 |
| 6 | Phần nâng cao cho hệ thống junior | `mem_limit: 512m` cho `shop`, `restart: unless-stopped` cho mọi dịch vụ | Giữ, vì đáp ứng 4.3.4a và 4.3.4b |