# Báo cáo tuần 4 · Bùi Sĩ Khang (24110238)

[**Xem video demo 10 cảnh trên Google Drive**](https://drive.google.com/file/d/1kB3VV0Jid2XH3Xxlbl16J8rjiJjcjCEd/view?usp=sharing)

Tài khoản AWS Academy Learner Lab `967702631932` · `us-east-1`

## Kết quả kiểm thử và đối chiếu

- Ngày 25/12, Prowler ghi nhận 240 PASS, 123 FAIL và 30 MANUAL. Số FAIL giảm 13 so với tuần 2 và giữ nguyên so với tuần 3.
- Khi giới hạn cả hai nguồn trong FSBP v1.0.0, có 11 mã kiểm soát cùng FAIL, 11 mã chỉ trong tập FAIL của Prowler và 22 mã chỉ trong tập FAIL của Security Hub. [Bảng đối chiếu gốc](compare.csv) có phạm vi rộng hơn ở phía Security Hub. [Minh chứng lọc cùng chuẩn](../../../evidence/week4/khang-967702631932/minh-chung.md).
- [Kiểm thử sáu mục](kiem-thu.md) ghi nhận 14 PASS và 1 FAIL. Bucket nhận nhật ký không tự ghi access log về chính nó để tránh vòng lặp. [Giải trình lỗi 17 và đo điểm ngày 26/12](../../../evidence/week4/khang-967702631932/diem-26-12.md).
- Điểm Security Hub CSPM ngày 25 và 26/12 giữ nguyên ở 83% tổng thể, 89% FSBP và 15% CIS v1.2.0.

## Chi phí và dọn tài nguyên

Cost Explorer ghi nhận chi phí ước tính 3,04 USD từ 01/12 đến 28/12/2026 tại thời điểm tra cứu. Ngày 28/12, nhóm đã dọn máy thử nghiệm, ổ EBS, nhóm bảo mật thử nghiệm, Flow Log, bucket thử, bucket nhận nhật ký và stack cspm-foundation. Tại thời điểm quay cảnh 9, hai bucket còn lại phục vụ báo cáo và AWS Config.

## Góp ý cho Phase 2

Lên lịch quét định kỳ, lưu kết quả theo ngày và ghép theo mã kiểm soát, tài nguyên, vùng và thời điểm đánh giá. Theo dõi riêng các lỗi mới, lỗi tái xuất hiện và ngoại lệ đến hạn xem xét.

[Nhật ký tuần 4](../../../docs/worklogs/week-04/worklog.md)
