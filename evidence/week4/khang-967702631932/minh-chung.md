# Kiểm tra và quét ngày 25/12/2026
Bùi Sĩ Khang · 24110238 · 967702631932 · us-east-1 · CloudShell · Prowler 5.54.0

Đã dùng tuan4.sh do nhóm cung cấp trực tiếp, Git blob e5ca9723182b192b134ec8e01cebd9e7ad4f8fd9. Repo nền fb19e33. Giờ Việt Nam ghi trong ảnh CloudShell, giờ trong CSV là UTC. Ảnh trình duyệt giữ nguyên giao diện AWS, không ghép đồng hồ.

| Lần đo | PASS | FAIL | MANUAL | Tổng |
|---|---:|---:|---:|---:|
| Tuần 2 | 236 | 136 | 30 | 402 |
| Tuần 3 | 240 | 123 | 30 | 393 |
| Tuần 4 | 240 | 123 | 30 | 393 |

Lần quét ngày 25/12 bắt đầu 16:05:21. Từng CSV có một mốc quét. FAIL tuần 4 gồm 1 Critical, 33 High, 53 Medium và 36 Low. CIS 5.0 trên Prowler gồm 39 yêu cầu, 8 PASS, 29 FAIL và 2 MANUAL. Security Hub trên tài khoản phụ không bật CIS 5.0, vì vậy không dùng số 0 của script để chấm điểm.

| Security Hub CSPM | 21/12 | 25/12 | Passed | Failed |
|---|---:|---:|---:|---:|
| Tổng | 82% | 83% | 326 | 58 |
| FSBP v1.0.0 | 88% | 89% | 325 | 33 |
| CIS v1.2.0 | 13% | 15% | 6 | 29 |

Sử dụng điểm Console, không thay bằng con số FSBP 90% ước tính từ script. Hai trang tiêu chuẩn ghi nhận cập nhật cách thời điểm chụp 4 giờ. Không quy kết toàn bộ thay đổi điểm cho sáu mục đã sửa.

Dòng Config của tuan4.sh diem để trống. Truy vấn gốc sắp xếp theo thời điểm tăng dần rồi lấy dòng đầu, chưa loại giá trị thiếu. Đối chiếu riêng LastSuccessfulEvaluationTime của 377 rule cho thấy 136 có thời điểm và 241 thiếu thời điểm. Trong 136 rule có dữ liệu, mốc cũ nhất là 09/12/2026 11:49:12, mới nhất là 25/12/2026 16:00:37. Có 111 rule đánh giá thành công sau 20/12, gồm S3 Block Public Access cấp tài khoản và VPC Flow Logs. Chưa thể khẳng định mọi rule đều đã đánh giá lại. Xem k_t4_config.png cùng k_t4_diem.png.

Báo cáo và log nằm tại ~/cspm-tuan4/reports/week4/khang-967702631932/ và s3://prowler-reports-967702631932/tuan4/24110238/cloudshell/. Giữ log diem-25-12.txt trước lần đo tiếp. Chưa dọn hay tắt dịch vụ.

Dashboard 3 giờ và truy vấn metric trực tiếp cho kết quả khớp CSV. Tại 16:13:33 giờ Việt Nam, cspm-high-findings ở ALARM. MatchedEvents đạt 1 tại 08:57 UTC, bằng ngưỡng 1. Thời điểm này trước khi bắt đầu quét, chưa xác định finding nguồn. Không thay đổi cảnh báo.

## So sánh và kiểm thử · 25/12/2026, 16:41 (giờ Việt Nam)

Thực hiện sớm hai bước theo kế hoạch 26/12 trên tài khoản phụ của Bùi Sĩ Khang (24110238). Dữ liệu Prowler lấy từ final.csv đã quét ngày 25/12. Security Hub chỉ lấy finding ACTIVE, FAILED do chính Security Hub phát hành. Loại các finding Prowler nhập vào để tránh tự đối chiếu.

### Nhận xét từ compare.csv

1. Script gốc so 22 mã control FSBP có FAIL bên Prowler với 58 mã control lấy từ 66 finding Security Hub thuộc mọi chuẩn. Kết quả là 13 mã chung, 9 chỉ Prowler và 45 chỉ Security Hub.
2. Khi lọc AssociatedStandards theo FSBP v1.0.0, còn 41 finding thuộc 33 control Security Hub. **11 control cùng FAIL, 11 chỉ Prowler và 22 chỉ Security Hub** trong phạm vi này.
3. CloudTrail.1 và S3.9 thuộc nhóm chung. EC2.13 chỉ xuất hiện phía Prowler khi giới hạn trong FSBP, còn Config.1 chỉ xuất hiện phía Security Hub.
4. Prowler có thêm **49 check ID có FAIL không ánh xạ FSBP** trong CSV. Đây là số check riêng biệt có FAIL, không phải tổng số check mà Prowler hỗ trợ.
5. “Chỉ một bên” nghĩa là thiếu mã đó trong tập FAIL của bên kia. Cần xem tài nguyên và điều kiện đánh giá trước khi kết luận bên kia PASS.

### Kết quả sáu mục

| Mục | PASS | FAIL |
|---|---:|---:|
| 14 · IMDSv2 mặc định | 1 | 0 |
| 6 · Chặn public S3 | 1 | 0 |
| 7 · Versioning | 4 | 0 |
| 8 · Bắt buộc HTTPS | 4 | 0 |
| 17 · Access logging | 3 | 1 |
| 9 · VPC Flow Logs | 1 | 0 |
| Tổng | 14 | 1 |

Ngoại lệ duy nhất là cspm-archive-967702631932, bucket nhận access log của các bucket khác. Nhóm giữ ngoại lệ này để tránh ghi nhật ký về chính bucket nhận log.

### Xác minh giám sát

Stack CREATE_COMPLETE, SNS Confirmed, EventBridge ENABLED, dashboard CSPM-Prowler có 4 metric, Config đang ghi, bucket báo cáo bật versioning. IMDSv2 mặc định required, cả bốn cờ S3 Block Public Access đều bật. Mã hóa EBS mặc định đang tắt. Không thấy runner mang tên cspm-prowler-runner trên tài khoản phụ. Không gửi email thử.

Dòng “chưa bật” của tích hợp Prowler trong kiem-thu.md là kết quả nhận diện sai. Script tìm product/prowler/prowler trong khi AWS trả về product-subscription/prowler/prowler. Truy vấn độc lập xác nhận đăng ký còn bật và có 123 finding Prowler ACTIVE, FAILED. Xem k_t4_xacminh.png. Giữ nguyên đầu ra gốc để truy vết.

## Minh chứng theo bước

### Chuẩn bị

[k_t4_check.png](https://github.com/user-attachments/assets/d20e7490-da39-43d1-9316-17f52610fa21)

![k_t4_check.png](https://github.com/user-attachments/assets/d20e7490-da39-43d1-9316-17f52610fa21)

[k_t4_check_tag.png](https://github.com/user-attachments/assets/12cfe35b-b3a5-4245-9e84-fa8ddc29ac97)

![k_t4_check_tag.png](https://github.com/user-attachments/assets/12cfe35b-b3a5-4245-9e84-fa8ddc29ac97)

### Kết quả quét và so sánh ba tuần

[k_t4_quet_final.png](https://github.com/user-attachments/assets/21dec69a-ef53-469a-89c0-4e48dc752ff8)

![k_t4_quet_final.png](https://github.com/user-attachments/assets/21dec69a-ef53-469a-89c0-4e48dc752ff8)

[k_t4_so_sanh.png](https://github.com/user-attachments/assets/dd6f6151-4853-40b1-bbb3-8dc3a1f05a94)

![k_t4_so_sanh.png](https://github.com/user-attachments/assets/dd6f6151-4853-40b1-bbb3-8dc3a1f05a94)

[k_t4_cis5.png](https://github.com/user-attachments/assets/a6e7d0aa-3225-4db5-9e24-709002e1743a)

![k_t4_cis5.png](https://github.com/user-attachments/assets/a6e7d0aa-3225-4db5-9e24-709002e1743a)

### Điểm và thời điểm đánh giá

[k_t4_diem.png](https://github.com/user-attachments/assets/13dbd7c8-a023-47fa-b59c-c55041320236)

![k_t4_diem.png](https://github.com/user-attachments/assets/13dbd7c8-a023-47fa-b59c-c55041320236)

[k_t4_diem_fsbp.png](https://github.com/user-attachments/assets/3ef88379-36b7-416e-9ece-bd5a69173c68)

![k_t4_diem_fsbp.png](https://github.com/user-attachments/assets/3ef88379-36b7-416e-9ece-bd5a69173c68)

[k_t4_diem_console.png](https://github.com/user-attachments/assets/14327915-845d-4902-82ae-753408849655)

![k_t4_diem_console.png](https://github.com/user-attachments/assets/14327915-845d-4902-82ae-753408849655)

[k_t4_diem_cis12.png](https://github.com/user-attachments/assets/7968a6b3-ed94-447e-918f-63b980a1d31a)

![k_t4_diem_cis12.png](https://github.com/user-attachments/assets/7968a6b3-ed94-447e-918f-63b980a1d31a)

[k_t4_config.png](https://github.com/user-attachments/assets/38ce5642-a8af-49c5-9541-17284f497f3b)

![k_t4_config.png](https://github.com/user-attachments/assets/38ce5642-a8af-49c5-9541-17284f497f3b)

### CloudWatch

[k_t4_dashboard.png](https://github.com/user-attachments/assets/df28665c-91fb-41a0-9c6c-69bbd12d7fc8)

![k_t4_dashboard.png](https://github.com/user-attachments/assets/df28665c-91fb-41a0-9c6c-69bbd12d7fc8)

[k_t4_metric.png](https://github.com/user-attachments/assets/67946676-5170-44de-817a-6e5cda85ab32)

![k_t4_metric.png](https://github.com/user-attachments/assets/67946676-5170-44de-817a-6e5cda85ab32)

### Đối chiếu và kiểm thử

[k_t4_sosanh.png](https://github.com/user-attachments/assets/98d7e411-cf22-45b2-8540-f06ba1cd7588)

![k_t4_sosanh.png](https://github.com/user-attachments/assets/98d7e411-cf22-45b2-8540-f06ba1cd7588)

[k_t4_fsbp.png](https://github.com/user-attachments/assets/d9ec077e-883b-4209-b554-5d9fc5de2232)

![k_t4_fsbp.png](https://github.com/user-attachments/assets/d9ec077e-883b-4209-b554-5d9fc5de2232)

[k_t4_kiemthu.png](https://github.com/user-attachments/assets/f7f8a42e-aca4-49d0-be53-2bdf8046ef66)

![k_t4_kiemthu.png](https://github.com/user-attachments/assets/f7f8a42e-aca4-49d0-be53-2bdf8046ef66)

[k_t4_kiemthu_giamsat.png](https://github.com/user-attachments/assets/65766b00-eda5-426d-b393-7ca6fdaa5112)

![k_t4_kiemthu_giamsat.png](https://github.com/user-attachments/assets/65766b00-eda5-426d-b393-7ca6fdaa5112)

[k_t4_xacminh.png](https://github.com/user-attachments/assets/ae9e7139-2180-4610-85dd-96e5f99be929)

![k_t4_xacminh.png](https://github.com/user-attachments/assets/ae9e7139-2180-4610-85dd-96e5f99be929)
