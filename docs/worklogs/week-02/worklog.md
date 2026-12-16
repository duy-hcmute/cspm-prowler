# Worklog tuần 2 (11/12 đến 18/12/2026)

Mỗi người ≥ 8 giờ/tuần. Cột Minh chứng ghi tên ảnh trong evidence/week2/duy-338057626643/ (tên file giữ số cũ hinh-NN; số Hình trong báo cáo tuần 2 xem evidence/week2/README.md). Phần Bùi Sĩ Khang do Khang cung cấp, Duy đẩy lên.

## Lê Quang Duy (24110181)

| Ngày | Việc | Giờ | Minh chứng |
| --- | --- | --- | --- |
| 11/12–12/12 | Tìm hiểu đề bài, hướng dẫn lab và tài liệu (CIS 5.0.0, FSBP, Prowler, Security Hub CSPM) | 3 | Ghi chú tìm hiểu |
| 11/12 | Tạo máy runner EC2, cài Prowler 5.55.0 | 0,25 | hinh-40 |
| 12/12 | Quét baseline trên runner, đưa báo cáo lên S3, dừng máy | 0,25 | hinh-41, hinh-42 |
| 11/12 | Triển khai stack cspm-foundation, xác nhận SNS, đẩy metrics CloudWatch | 0,25 | hinh-44, hinh-45 |
| 11/12 | Xuất finding Security Hub CSPM (securityhub-export.sh) | 0,25 | hinh-56 |
| 12/12 | Viết script tuan2.sh, kiểm tra tiền điều kiện | 0,25 | hinh-38 |
| 12/12 | Việc 5: bật CIS 5.0.0 trên Security Hub CSPM | 0,25 | hinh-39 |
| 12/12 | Việc 1: tải baseline từ S3, tạo danh sách phân loại | 0,25 | hinh-43 |
| 12/12 | Việc 2: so sánh lần quét CloudShell và EC2 | 0,25 | hinh-54, hinh-55 |
| 12/12 | Việc 3: đối chiếu Prowler với Security Hub theo FSBP | 0,25 | hinh-56 |
| 12/12 | Kiểm tra tag tài nguyên tài khoản chính | 0,25 | hinh-48 |
| 12/12 | Việc 6: đối chiếu CIS 5.0 (Prowler và Security Hub) | 0,25 | hinh-57, hinh-58 |
| 12/12 | Việc 7: kiểm chứng luồng cảnh báo EventBridge, SNS, alarm | 0,25 | hinh-46, hinh-47 |
| 12/12 | Phân loại 12 lỗi, duyệt báo cáo | 0,5 | reports/week2/duy-338057626643/findings-duy.xlsx |
| 12/12 | Đưa kết quả tuần 2 lên GitHub bằng tài khoản duy-hcmute | 0,75 | Lịch sử commit |
| 13/12 | Rà sâu 12 lỗi của mình: mở tài nguyên trên console, xác nhận lỗi, ghi cách sửa cho tuần 3 | 1,5 | findings-duy.xlsx |
| 14/12 | Chuẩn bị tuần 3: đọc các mục 1, 2, 3, 4, 5, 13, 15 của remediate.sh, ghi lệnh sửa và cách kiểm tra lại | 1 | docs/tuan3-chuan-bi-duy.md |
| 15/12 | Viết phần của mình trong báo cáo, rà phần của Khang | 1,25 | Báo cáo tuần 2 |
| 16/12 | Kiểm tra link, ảnh, nộp lên website | 0,5 | Trang nộp bài |

Tổng giờ Lê Quang Duy: 11,5 giờ (yêu cầu ≥ 8 giờ).

Ghi chú: thời gian chạy lệnh do tuan2.sh tự ghi nằm ở reports/week2/duy-338057626643/logs/.

## Bùi Sĩ Khang (24110238)

| Ngày | Việc | Giờ | Minh chứng |
| --- | --- | --- | --- |
| 15/12 | Đọc sơ đồ tuần 2, cài Prowler, kiểm tra tiền điều kiện (tuan2.sh check) | 0,5 | evidence/week2/khang-967702631932/k03_kiem_tra_tien_dieu_kien.png |
| 12/12 | Kiểm tra tag tài nguyên tài khoản phụ (tuan2.sh K, việc 4) | 0,5 | evidence/week2/khang-967702631932/k04_kiem_tra_tag_tai_nguyen.png |
| 15/12 | Quét lại baseline tài khoản phụ, đọc kết quả (việc 8) | 2 | k05, k06 |
| 15/12 | Chụp và ghi nhận Security Hub CSPM có điểm | 0,5 | k07_securityhub_summary_co_diem.png |
| 15/12 | Phân loại 12 lỗi | 2,5 | reports/week2/khang-967702631932/findings-classification-khang.csv |
| 15/12 | Viết báo cáo tuần 2, chèn ảnh, worklog; đẩy ảnh và kết quả lên GitHub bằng tài khoản TieuKhang06 | 2,5 | Lịch sử commit TieuKhang06 |

Tổng giờ Bùi Sĩ Khang: 8,5 giờ (yêu cầu ≥ 8 giờ).
