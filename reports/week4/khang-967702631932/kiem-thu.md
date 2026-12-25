# Kiểm thử tổng thể - Bùi Sĩ Khang (967702631932) - 25/12/2026 16:41

> **Đính chính sau kiểm tra trực tiếp.** Tích hợp Prowler đang bật, ghi nhận 123 finding Prowler ACTIVE và FAILED. Script tìm nhầm tiền tố ARN. Dòng phản ánh kết quả gốc được giữ bên dưới để đối chiếu. [Ảnh xác minh](https://github.com/user-attachments/assets/ae9e7139-2180-4610-85dd-96e5f99be929) · [Toàn bộ minh chứng](../../../evidence/week4/khang-967702631932/minh-chung.md)

## 1. Lỗi đã sửa ở tuần 3 (theo lần quét cuối)

| Lỗi | Việc sửa | FAIL | PASS | Kết luận |
| --- | --- | --- | --- | --- |
| 14 | IMDSv2 mặc định cấp tài khoản | 0 | 1 | Đạt |
| 6 | Chặn public S3 cấp tài khoản | 0 | 1 | Đạt |
| 7 | Versioning bucket | 0 | 4 | Đạt |
| 8 | Ép HTTPS cho bucket | 0 | 4 | Đạt |
| 17 | S3 server access logging | 1 | 3 | Còn FAIL: cspm-archive-967702631932 |
| 9 | VPC Flow Logs | 0 | 1 | Đạt |

## 2. Thành phần giám sát

| Thành phần | Trạng thái |
| --- | --- |
| Stack cspm-foundation | CREATE_COMPLETE |
| SNS cspm-alerts (subscription) | Confirmed |
| EventBridge rule cspm-high-findings | ENABLED |
| Dashboard CloudWatch CSPM-Prowler | CSPM-Prowler |
| Metric CSPM/Prowler | 4 metric |
| Security Hub CSPM | bật từ 2026-12-09T04:18:36.741Z |
| Tích hợp findings Prowler | chưa bật |
| AWS Config recorder | True |
| Bucket báo cáo prowler-reports-967702631932: versioning | Enabled |
| Mã hóa EBS mặc định | False |
| IMDSv2 mặc định cấp tài khoản | required |
| Chặn public S3 cấp tài khoản | True	True	True	True |
| Runner cspm-prowler-runner |  |

## 3. Đối chiếu [compare.csv](compare.csv)

1. Script gốc so 22 mã control FSBP có FAIL bên Prowler với 58 mã control lấy từ 66 finding Security Hub thuộc mọi chuẩn. Kết quả là 13 mã chung, 9 chỉ Prowler và 45 chỉ Security Hub.
2. Khi lọc AssociatedStandards theo FSBP v1.0.0, còn 41 finding thuộc 33 control Security Hub. **11 control cùng FAIL, 11 chỉ Prowler và 22 chỉ Security Hub** trong phạm vi này.
3. CloudTrail.1 và S3.9 thuộc nhóm chung. EC2.13 chỉ xuất hiện phía Prowler khi giới hạn trong FSBP, còn Config.1 chỉ xuất hiện phía Security Hub.
4. Prowler có thêm **49 check ID có FAIL không ánh xạ FSBP** trong CSV. Đây là số check riêng biệt có FAIL, không phải tổng số check mà Prowler hỗ trợ.
5. “Chỉ một bên” nghĩa là thiếu mã đó trong tập FAIL của bên kia. Cần xem tài nguyên và điều kiện đánh giá trước khi kết luận bên kia PASS.

Không gửi thư thử, không thay đổi cấu hình khi kiểm thử.
