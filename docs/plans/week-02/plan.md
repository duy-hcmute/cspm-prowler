# Kế hoạch tuần 2 (11/12–18/12/2026)

| Việc | Người làm |
| --- | --- |
| Dựng EC2 `cspm-prowler-runner` (`launch-runner.sh`: t3.medium, LabInstanceProfile, IMDSv2 bắt buộc, EBS mã hóa, SG không mở cổng), quét baseline trên EC2 | Duy |
| Xuất findings Security Hub (`securityhub-export.sh`) và đối chiếu với Prowler (`compare.py`) | Duy |
| Bật CIS AWS Foundations Benchmark 5.0.0 trên Security Hub CSPM, quét Prowler `--compliance cis_5.0_aws` để hai công cụ cùng phiên bản chuẩn | Duy |
| Kiểm chứng luồng cảnh báo EventBridge → SNS → email và CloudWatch alarm của stack `cspm-foundation` | Duy |
| Quét lại baseline tài khoản phụ sau khi đủ tài nguyên lỗi; chụp Security Hub khi đã có điểm | Khang |
| Phân loại ≥ 20 lỗi (mỗi người ≥ 10) từ `findings-classify.csv` vào `findings.xlsx` | Cả hai |
| Viết báo cáo tuần 2 | Cả hai |
