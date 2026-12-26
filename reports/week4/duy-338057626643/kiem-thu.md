# Kiểm thử tổng thể - Lê Quang Duy (338057626643) - 26/12/2026 08:03

## 1. Lỗi đã sửa ở tuần 3 (theo lần quét cuối)

| Lỗi | Việc sửa | FAIL | PASS | Kết luận |
| --- | --- | --- | --- | --- |
| 1 | Gỡ cổng 22/3389 mở cho Internet | 0 | 8 | Đạt |
| 3 | IMDSv2 trên EC2 | 0 | 2 | Đạt |
| 4 | Mã hóa EBS mặc định | 0 | 1 | Đạt |
| 15 | Mã hóa EBS volume | 0 | 3 | Đạt |
| 13 | CloudTrail đa Region | 0 | 2 | Đạt |
| 7 | Versioning bucket | 0 | 4 | Đạt |

## 2. Thành phần giám sát

| Thành phần | Trạng thái |
| --- | --- |
| Stack cspm-foundation | CREATE_COMPLETE |
| SNS cspm-alerts (subscription) | Confirmed |
| EventBridge rule cspm-high-findings | ENABLED |
| Dashboard CloudWatch CSPM-Prowler | CSPM-Prowler |
| Metric CSPM/Prowler | 4 metric |
| Security Hub CSPM | bật từ 2026-12-07T02:17:21.632Z |
| Tích hợp findings Prowler | bật |
| AWS Config recorder | True |
| Bucket báo cáo prowler-reports-338057626643: versioning | Enabled |
| Mã hóa EBS mặc định | True |
| IMDSv2 mặc định cấp tài khoản | None |
| Chặn public S3 cấp tài khoản |  |
| Runner cspm-prowler-runner | i-09df15ab3ff8ee2fa running required  |

Kiểm thử cảnh báo email (tùy chọn, sẽ có 1 email): bash scripts/tuan2.sh 7 thu
