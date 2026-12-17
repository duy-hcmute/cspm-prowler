# Worklog tuần 3 (16/12 đến 23/12/2026)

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
| 18/12 | Đo lại điểm Security Hub CSPM, rà báo cáo tuần 3, nộp lên website | 0,5 | Báo cáo tuần 3 |

Tổng giờ Lê Quang Duy: 10 giờ (yêu cầu ≥ 8 giờ).
