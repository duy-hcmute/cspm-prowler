# Tuần 3 · Bùi Sĩ Khang (24110238)

Tài khoản 967702631932 · us-east-1 · CloudShell · Prowler 5.54.0

## Kết quả tại mốc quay demo ngày 20/12/2026

| Mục | Check ID | FAIL gốc | FAIL sau 7, 8 | FAIL sau 14, 6 | PASS sau 14, 6 |
|---|---|---:|---:|---:|---:|
| 14 | ec2_instance_account_imdsv2_enabled | 1 | 1 | 0 | 1 |
| 6 | s3_account_level_public_access_blocks | 1 | 1 | 0 | 1 |
| 7 | s3_bucket_object_versioning | 3 | 0 | 0 | 4 |
| 8 | s3_bucket_secure_transport_policy | 3 | 0 | 0 | 4 |
| 17 | s3_bucket_server_access_logging_enabled | 4 | 4 | 4 | 0 |
| 9 | vpc_flow_logs_enabled | 1 | 1 | 1 | 0 |
| Tổng | 6 check, 15 kết quả | 13 | 7 | 5 | 10 |

Nguồn đối chiếu gồm truoc.csv ngày 17/12, demo78.csv ngày 20/12 lúc 13:40 và bản sao demo14-6/sau.csv cùng bang-truoc-sau.md lúc quay. Các giờ trong tài liệu dùng múi giờ Việt Nam.

Versioning và yêu cầu HTTPS đạt trên cả bốn bucket. Bucket báo cáo có Lifecycle 30 ngày cho phiên bản không còn hiện hành. Cấu hình mặc định EC2 tại us-east-1 đã đặt HttpTokens thành required. Cả bốn tùy chọn Block Public Access của S3 cấp tài khoản đều bật.

## Phạm vi so sánh

Lần quét toàn tài khoản trước sửa ngày 20/12 có 402 kết quả gồm 236 PASS, 136 FAIL và 30 MANUAL. Security Hub Insight và CloudWatch cùng ghi nhận 1 Critical, 35 High, 63 Medium và 37 Low. Điểm Security Hub trước sửa là 82%, FSBP 88% và CIS v1.2.0 13%. Bảng trên chỉ so sánh sáu check. Mốc 5 FAIL là kết quả trung gian của video.

[Ảnh minh chứng](../../../evidence/week3/khang-967702631932/)
