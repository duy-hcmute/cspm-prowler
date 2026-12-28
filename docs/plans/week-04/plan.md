# Kế hoạch tuần 4 (25/12/2026 – 01/01/2027)

Mục tiêu theo nhận xét của thầy khi duyệt tuần 3 (21/12): kiểm thử tổng thể, tổng hợp chi phí, dọn tài nguyên (giữ bucket báo cáo `prowler-reports-338057626643` đến sau hội đồng), báo cáo cuối kèm video demo ≤ 10 phút, đề xuất Phase 2, chuẩn bị phản biện 04/01/2027. Thêm: chụp lại điểm Security Hub CSPM tài khoản phụ sau khi Config đánh giá lại; nêu lý do giữ 1 FAIL lỗi 17 ở `cspm-archive-967702631932`; nêu lý do Chấp nhận rủi ro cho 9 FAIL mới (cspm-trail, 2 volume mới). Mọi commit tuần 4 nằm trong khung 25/12–01/01.

Script dùng chung: `scripts/tuan4.sh` (check, quet, cis, diem, sosanh, kiemthu, chiphi, ds, don, tat). Mỗi bước ghi log, worklog vào `reports/week4/<ten>-<acc>/`, sao lưu `s3://prowler-reports-<acc>/tuan4/`. Bước dọn hỏi `yes` từng mục.

| Ngày | Việc | Người làm |
| --- | --- | --- |
| 25/12 | Đẩy plan tuần 4 và `scripts/tuan4.sh`. Bật runner, `tuan4.sh check`, `tuan4.sh quet` (quét cuối, so với tuần 2 và tuần 3) | Duy |
| 25/12 | `tuan4.sh check`, `quet` trên CloudShell tài khoản phụ; `tuan4.sh diem` lần 1 | Khang |
| 26/12 | `tuan4.sh cis`, `diem`, `kiemthu`; chụp điểm Security Hub CSPM và CIS 5.0.0 trên console; Stop runner | Duy |
| 26/12 | `tuan4.sh diem` lần 2 khi Config đã đánh giá lại, chụp console; `tuan4.sh sosanh` (độ bao phủ Prowler và Security Hub), `kiemthu` | Khang |
| 27/12 | `tuan4.sh chiphi` (Cost Explorer hoặc ô ngân sách Learner Lab); viết lý do Chấp nhận rủi ro 9 FAIL mới | Duy |
| 27/12 | `tuan4.sh ds truoc`; viết lý do giữ 1 FAIL lỗi 17 (bucket nhận log); kịch bản video | Khang |
| 28/12 | `tuan4.sh keo`, `ds truoc`, `don`, `ds sau` trên CloudShell tài khoản chính; chụp trước/sau; giữ bucket báo cáo | Duy |
| 28/12 | `tuan4.sh don`, `ds sau`; Tag Editor lọc Project=CSPM-Prowler (chỉ còn bucket báo cáo) | Khang |
| 29/12 | Kiểm thử tổng thể (rà lại `kiem-thu.md`), viết đề xuất Phase 2 (quét theo lịch, theo dõi xu hướng) | Duy |
| 29/12 | Quay video demo cuối ≤ 10 phút, góp ý Phase 2; `tuan4.sh tat` sau khi quay xong | Khang |
| 29/12 | `tuan4.sh tat` (tắt Security Hub CSPM, dừng Config) khi đã đủ số liệu và ảnh | Duy |
| 30/12 | Báo cáo web tuần 4 + báo cáo cuối (khung 7 mục), worklog, dòng tuần 4 trong AI-USAGE.md | Duy |
| 30/12 | Worklog, phần so sánh Prowler/Security Hub và link video vào báo cáo | Khang |
| 31/12 | Mỗi người tự commit bằng tài khoản của mình, kiểm tra mọi link, nộp sớm | Cả hai |
| 01/01 | Dự phòng; slide và tập trả lời phản biện 04/01/2027 | Cả hai |

Lưu ý: lấy đủ số liệu và ảnh (điểm Security Hub, CIS, dashboard, kiểm thử cảnh báo) TRƯỚC khi chạy `don` và `tat`. Không commit trước 25/12.
