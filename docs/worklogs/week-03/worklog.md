# Worklog tuần 3 (16/12 đến 21/12/2026)

Ảnh minh chứng: evidence/week3/duy-338057626643/. Log và kết quả: reports/week3/duy-338057626643/.

## Lê Quang Duy (24110181)

| Ngày | Việc | Giờ | Minh chứng |
| --- | --- | --- | --- |
| 16/12 | Chuẩn bị trước khi làm: tìm hiểu yêu cầu tuần 3, đọc code tuan3.sh và remediate.sh, đẩy 2 script lên GitHub | 3,5 | Commit 69e63f1, f889559 |
| 17/12 | Kiểm tra tiền điều kiện, quét riêng các check trước khi sửa, chụp ảnh FAIL 6 lỗi | 1 | d_t3_check, d_t3_quet_truoc, d_t3_loi*_truoc |
| 17/12 | Bật tích hợp Prowler trên Security Hub CSPM, gửi 140 finding, tạo insight, đẩy metric CloudWatch | 1 | d_t3_sh_truoc, d_t3_sh_insight |
| 17/12 | Sửa lỗi 1, 3, 4, 15, 13, 7 bằng remediate.sh | 1,5 | d_t3_loi*_lenh_sua |
| 17/12 | Quét lại riêng, chụp ảnh PASS, bảng trước/sau (12 FAIL về 0) | 1 | d_t3_quet_sau, d_t3_loi*_sau, d_t3_bang_truoc_sau |
| 17/12 | Quét lại toàn bộ trên runner EC2 (140 còn 129 FAIL), gửi lại Security Hub, thử lệnh IAM, đo điểm, dừng runner | 1 | d_t3_full_*, d_t3_sh_sau, d_t3_lab_accessdenied, d_t3_diem_securityhub, d_t3_runner_stop |
| 17/12 | Đẩy ảnh, kết quả quét, worklog lên GitHub bằng tài khoản duy-hcmute | 0,5 | Commit c289052, 6010d5d, efba102, 8b89138, a442203 |
| 20/12 – 21/12 | Chụp điểm Security Hub CSPM trên console (83%) và đẩy ảnh; rà báo cáo tuần 3, nộp lên website | 0,5 | d_t3_diem_console, commit 39f998a, báo cáo tuần 3 |

Tổng giờ Lê Quang Duy: 10 giờ (yêu cầu ≥ 8 giờ).

## Bùi Sĩ Khang (24110238)

[Ảnh và video](../../../evidence/week3/khang-967702631932/) · [Báo cáo và kết quả quét](../../../reports/week3/khang-967702631932/ket-qua-tuan-3.md)

| Ngày | Việc | Giờ | Minh chứng |
| --- | --- | --- | --- |
| Tuần 3 | Nghiên cứu yêu cầu tuần 3, đọc tài liệu và các script của Duy | 1,0 | [tuan3.sh](../../../scripts/tuan3.sh), [remediate.sh](../../../scripts/remediate.sh) |
| 17–18/12 | Chuẩn bị CloudShell, kiểm tra môi trường, quét baseline và lưu ảnh trước khi sửa | 0,25 | k_t3_check, k_t3_scan_truoc, commit b23a987 |
| 20/12 | Tích hợp Prowler với Security Hub, thiết lập Insight, dashboard CloudWatch và cảnh báo | 1,0 | k_t3_insight_136, k_t3_dashboard_136 |
| 20/12 | Bật S3 Versioning và bắt buộc HTTPS cho bucket, kiểm tra lại lỗi 7 và 8 | 0,5 | k_t3_78_truoc, k_t3_78_sau |
| 20/12 | Chuẩn bị kịch bản, xử lý lỗi CloudShell, cài lại Prowler và quay thử video | 2,0 | Kịch bản và video demo |
| 20/12 | Quay và chỉnh sửa video khắc phục lỗi 14 và 6 về IMDSv2 và S3 Block Public Access | 1,0 | Video demo, k_t3_14_6_truoc, k_t3_14_6_sau |
| 20/12 | Bật S3 Access Logging và VPC Flow Logs cho lỗi 17 và 9, xử lý sự cố tạo Flow Log và xác minh giao log | 1,0 | k_t3_loi9_active, k_t3_loi17_9_sau |
| 20/12 | Quét lại toàn tài khoản, đối chiếu 123 finding với Security Hub và mô phỏng quyền IAM trong Learner Lab | 0,5 | k_t3_full_cuoi, k_t3_insight_final, k_t3_iam_readonly |
| 20/12 | Tổng hợp báo cáo, đóng gói kết quả và tải minh chứng, video lên GitHub | 1,0 | Commit 77a2e85, 38e43ff và video demo |

Tổng giờ Bùi Sĩ Khang: 8,25 giờ (8 giờ 15 phút, yêu cầu ≥ 8 giờ).
