# Lý do Chấp nhận rủi ro cho 9 FAIL mới (tài khoản chính 338057626643)

Nguồn: [so-sanh-tuan2-tuan4.txt](so-sanh-tuan2-tuan4.txt), lần quét cuối ngày 26/12/2026 bằng Prowler 5.55.0. 9 FAIL này xuất hiện từ lần quét sau khi sửa ở tuần 3 (17/12) và vẫn còn ở lần quét cuối.

| Check Prowler | Tài nguyên | Lý do |
| --- | --- | --- |
| cloudtrail_bucket_requires_mfa_delete | cspm-trail | MFA delete chỉ bật được bằng tài khoản root, Learner Lab không cho dùng root (Learner Lab chặn) |
| cloudtrail_cloudwatch_logging_enabled | cspm-trail | Cần IAM role cho CloudTrail ghi sang CloudWatch Logs, Learner Lab chặn tạo role; thêm phí lưu log |
| cloudtrail_insights_exist | cspm-trail | CloudTrail Insights tính phí theo số sự kiện phân tích; trail chỉ phục vụ đồ án |
| cloudtrail_kms_encryption_enabled | cspm-trail | Cần khóa KMS riêng (tính phí theo tháng); log đã mã hóa SSE-S3 mặc định của bucket |
| cloudtrail_logs_s3_bucket_access_logging_enabled | cspm-trail | Bucket nhận log trail là cspm-archive, cùng nguyên nhân với lỗi 17 (bucket log không tự ghi log chính nó) |
| ec2_ebs_volume_protected_by_backup_plan (×2) | 2 volume mã hóa mới | AWS Backup cần backup plan và role, tốn phí lưu bản sao; volume chỉ chứa dữ liệu thử |
| ec2_ebs_volume_snapshots_exists (×2) | 2 volume mã hóa mới | Snapshot tốn phí lưu trữ; volume là dữ liệu thử, sẽ xóa ở bước cleanup |

Kết luận: cả 9 FAIL thuộc tài nguyên phục vụ đồ án và bị xóa ở bước cleanup tuần 4 (`tuan4.sh don`, bước 2 và 5). Nếu triển khai thật (Phase 2) thì bật KMS, CloudWatch Logs, AWS Backup.
