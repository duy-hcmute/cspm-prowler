# Worklog tuần 4 (25/12/2026 đến 01/01/2027)

Log và kết quả: [reports/week4/](../../../reports/week4/). Ảnh: [evidence/week4/](../../../evidence/week4/).

## Lê Quang Duy (24110181), tài khoản chính 338057626643

Mốc giờ (giờ VN) lấy từ log, ảnh, commit và tin nhắn, làm tròn đến 15 hoặc 30 phút; giờ chính xác xem trong log. Cột Giờ là độ dài của từng khung.

| Ngày | Việc | Mốc giờ | Giờ | Minh chứng |
| --- | --- | --- | --- | --- |
| 23/12 – 26/12 | Chuẩn bị tuần 4: đọc nhận xét của thầy, kế hoạch, checklist, tuan4.sh | Không có log | 2 giờ 30 phút | [plan.md](../../plans/week-04/plan.md) |
| 25/12 | Nhận hai lỗi script Khang báo, xem kết quả kiểm tra và bản sửa | 22:30 – 23:00 | 30 phút | Bản sửa: commit 9607d55 (đưa lên sáng 26/12) |
| | **Cộng ngày 25/12** (chưa gồm chuẩn bị và viết báo cáo) | | **30 phút** | |
| 26/12 | Kiểm tra hai lỗi script Khang phát hiện, đưa bản sửa `compare.py` và `tuan4.sh` lên GitHub; kiểm tra tiền điều kiện, quét cuối, so sánh FSBP, CIS 5.0, điểm, kiểm thử tổng thể trên runner | 07:30 – 08:00 | 30 phút | Commit 9607d55, d_t4_check, d_t4_quet_final, d_t4_so_sanh, d_t4_sosanh, d_t4_cis5, d_t4_diem, d_t4_kiemthu |
| 26/12 | Chụp điểm Security Hub CSPM, dashboard, email cảnh báo; tổng hợp chi phí lần 1 | 08:00 – 08:30 | 30 phút | d_t4_diem_console, d_t4_standards_console, d_t4_dashboard, d_t4_email_canhbao, d_t4_chiphi_truoc_credit |
| 26/12 | Đưa kết quả, 16 ảnh và lý do Chấp nhận rủi ro 9 FAIL mới lên GitHub | 08:30 – 09:00 | 30 phút | Commit 993b1cf, 8715448, 052d099 |
| 26/12 | Thử nghiệm Phase 2: quét theo lịch, email khi có FAIL mới | 09:00 – 09:30 | 30 phút | d_t4_lich_cai, d_t4_lich_trangthai, d_t4_lich_email, commit a5ead18, ac96e4a |
| 26/12 | Thử quét bù khi máy tắt đúng giờ hẹn (khoảng 09:30 – 10:30 máy tự chạy, không tính là giờ công); liệt kê tài nguyên trước khi dọn | 10:30 – 11:30 | 1 giờ | d_t4_lich_doi_gio, d_t4_lich_tat_bat, d_t4_lich_quet_bu, d_t4_don_truoc, commit c09d096 |
| 26/12 | Chạy dọn lần 1, không xóa được gì vì phiên lab đã hết | 11:30 – 12:00 | 30 phút | logs/don-lan1.txt |
| | **Cộng ngày 26/12** (chưa gồm chuẩn bị và viết báo cáo) | | **3 giờ 30 phút** | |
| 27/12 | Dọn tài nguyên lần 2, xóa thêm 3 volume và cspm-trail bằng lệnh tay, kiểm tra sau dọn, đẩy ảnh và log | 22:45 – 23:30 | 45 phút | d_t4_don_sau, logs/don.txt, logs/ds-sau.txt, commit 2d4ddad, b8f89cc |
| | **Cộng ngày 27/12** (chưa gồm chuẩn bị và viết báo cáo) | | **45 phút** | |
| 28/12 | Kiểm tra tag còn lại, chi phí cuối, tắt Security Hub CSPM và dừng AWS Config, đẩy ảnh và log | 10:30 – 11:00 | 30 phút | d_t4_tag_sau_don, d_t4_chiphi_sau_don, d_t4_tat, commit b0d8214, d88d191 |
| | **Cộng ngày 28/12** (chưa gồm chuẩn bị và viết báo cáo) | | **30 phút** | |
| 28/12 | Đọc, sửa đề xuất Phase 2; tổng hợp, viết và rà báo cáo cuối, worklog, AI-USAGE.md | 19:00 – 22:00 | 3 giờ | [phase-2.md](../../phase-2.md), [bao-cao-cuoi.md](../../../reports/week4/bao-cao-cuoi.md) |
| 28/12 | Sửa lại báo cáo, ghép phần của Khang, đẩy lên GitHub; nộp lên website lúc 23:45 | 22:00 – 23:00 | 1 giờ | Mục 3 của [bao-cao-cuoi.md](../../../reports/week4/bao-cao-cuoi.md) |

Tổng giờ Lê Quang Duy: **11 giờ 45 phút** (yêu cầu ≥ 8 giờ).

## Bùi Sĩ Khang (24110238)

AWS Academy Learner Lab · 967702631932 · us-east-1 · Tháng 12/2026

**Tổng thời gian 8 giờ 10 phút (490 phút)**

| STT | Ngày | Công việc | Phút | Minh chứng hoặc ghi chú |
|---:|---|---|---:|---|
| 1 | 25/12 | Kiểm tra tài khoản, quyền, tag và điều kiện quét | 15 | [Kiểm tra ban đầu][a] |
| 2 | 25/12 | Quét cuối và đối chiếu PASS, FAIL, MANUAL qua ba tuần | 10 | [Bảng so sánh ba tuần][a] |
| 3 | 25/12 | Phân tích CIS 5.0 trên Prowler và phạm vi CIS trên Security Hub | 10 | [Kết quả CIS][a] |
| 4 | 25 và 26/12 | Đo điểm Security Hub hai lần, kiểm tra thời gian đánh giá AWS Config | 15 | [Lần 1][a] và [lần 2][b] |
| 5 | 25/12 | Đối chiếu Prowler với Security Hub cùng phạm vi FSBP | 15 | [Đối chiếu cùng chuẩn][a] |
| 6 | 25/12 | Kiểm thử sáu mục khắc phục và hệ thống giám sát | 10 | [Bảng kiểm thử][a] |
| 7 | 26/12 | Xác minh và giải trình ngoại lệ S3 ở lỗi 17 | 10 | [Giải trình bucket nhận log][b] |
| 8 | 25 và 26/12 | Tổng hợp ảnh, báo cáo và cập nhật GitHub | 75 | Commit `c371bc0` và `bea44a9` |
| 9 | 26 và 28/12 | Soạn kịch bản, chuẩn bị tab và thử lệnh CloudShell | 150 | Kịch bản, trình chiếu và lệnh theo cảnh |
| 10 | 28/12 | Quay các cảnh 1–8 và lời kết | 60 | Video demo |
| 11 | 28/12 | Kiểm tra chi phí, xác minh và đóng gói hai file gốc | 30 | Cost Explorer ước tính 3,04 USD. Đối chiếu `final.csv` và `sh-findings.json` |
| 12 | 26 và 28/12 | Kiểm kê, dọn tài nguyên và chụp kết quả | 20 | [Kiểm kê trước dọn][b] và ảnh CloudShell sau dọn |
| 13 | 28/12 | Quay cảnh 9, dựng video, kiểm tra thời lượng và quyền xem | 10 | Thời gian ghi nhận cho phần video bổ sung |
| 14 | 28/12 | Hoàn thiện nội dung báo cáo, góp ý Phase 2 và bàn giao nhóm | 60 | Báo cáo và đề xuất giai đoạn tiếp theo |
| | | **Tổng** | **490** | **8 giờ 10 phút** |

[a]: https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/minh-chung.md
[b]: https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/diem-26-12.md
