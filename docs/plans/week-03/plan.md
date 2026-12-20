# Kế hoạch tuần 3 (18/12–25/12/2026)

Mục tiêu theo nhận xét của thầy khi duyệt tuần 2: sửa 14 lỗi Sửa được bằng `remediate.sh`, bật versioning bucket báo cáo, đưa findings Prowler vào Security Hub CSPM kèm dashboard và demo, mỗi lỗi có ảnh FAIL trước và PASS sau, quét lại chứng minh điểm tăng, hạn chế commit sát giờ nộp. Nhóm nộp sớm ngày 21/12.

| Việc | Người làm |
| --- | --- |
| Viết `scripts/tuan3.sh` (check, truoc, sua, sau, bang, sh, full, lab, diem) và cập nhật `remediate.sh` (gộp bucket policy, thêm lỗi 17, tự tìm tài nguyên) | Duy |
| Sửa lỗi 1, 3, 4, 15, 13 (8 lỗi Sửa được) và 7 (versioning bucket báo cáo) trên tài khoản chính, chụp FAIL trước, PASS sau | Duy |
| Sửa lỗi 14, 6, 7, 8, 17, 9 (6 lỗi Sửa được) trên tài khoản phụ, chụp FAIL trước, PASS sau | Khang |
| Đưa findings Prowler vào Security Hub CSPM (`--security-hub --send-sh-only-fails`), tạo insight, dashboard CloudWatch, trên tài khoản của mình | Cả hai |
| Thử lệnh sửa các lỗi IAM "Learner Lab chặn" để có log AccessDenied | Duy (lệnh thật), Khang (Policy Simulator) |
| Quét lại toàn bộ, so với baseline tuần 2; chụp điểm Security Hub CSPM | Cả hai |
| Quay video demo sửa lỗi | Khang |
| Mỗi người tự đẩy ảnh, kết quả, worklog bằng tài khoản GitHub của mình; viết báo cáo tuần 3 | Cả hai |
