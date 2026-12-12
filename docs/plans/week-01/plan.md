# Kế hoạch và phân công tuần 1 (04/12–11/12/2026)

Mục tiêu: sơ đồ kiến trúc, bucket báo cáo có tag, Prowler chạy được trong CloudShell, bật sớm Security Hub CSPM và AWS Config, tìm hiểu dịch vụ và giới hạn Learner Lab, quét baseline đầu tiên.

| # | Việc | Người làm | Trạng thái |
| --- | --- | --- | --- |
| 1 | Đọc Prowler (check, compliance, output) và CIS AWS Benchmark | Duy | Xong |
| 2 | Vẽ bản đầu sơ đồ kiến trúc | Duy | Xong |
| 3 | Khởi động lab, tạo bucket `prowler-reports-338057626643`, gắn tag | Duy | Xong 07/12 |
| 4 | Cài Prowler 5.54.0 (`install-cloudshell.sh`), chạy thử quét S3 | Duy | Xong 07/12 |
| 5 | Bật Security Hub CSPM và AWS Config tài khoản chính | Duy | Xong 07/12 |
| 6 | Ghi nhận VPC mặc định, LabRole | Duy | Xong 07/12 |
| 7 | Tạo tài nguyên lỗi có chủ đích, quét baseline, ghi điểm Security Hub | Duy | Xong 11/12 |
| 8 | Tìm hiểu Security Hub CSPM, Config, CloudWatch, EventBridge, SNS, bảng giá (`docs/research.md`) | Khang | Xong 10–11/12 |
| 9 | Hoàn thiện sơ đồ kiến trúc draw.io | Khang | Xong 10/12 |
| 10 | Kiểm thử độc lập trên tài khoản phụ: smoke test, Config, Security Hub, tài nguyên lỗi, baseline | Khang | Xong 10/12 |
| 11 | Triển khai stack `cspm-foundation` (CloudFormation) | Khang | Xong 10/12 |
| 12 | Hoàn thiện báo cáo và worklog | Khang | Xong 11/12 |
