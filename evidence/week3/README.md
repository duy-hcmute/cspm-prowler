# Minh chứng tuần 3 (18/12 đến 25/12/2026)

Ảnh chụp màn hình thật trên AWS Console, CloudShell và EC2 runner. Giải thích chi tiết: [reports/week3/chi-tiet-tuan-3.md](../../reports/week3/chi-tiet-tuan-3.md).

- `duy-338057626643/`: tài khoản chính (Lê Quang Duy, đẩy bằng duy-hcmute).
- `khang-967702631932/`: tài khoản phụ (Bùi Sĩ Khang, đẩy bằng TieuKhang06). Ảnh FAIL trước nằm trong thư mục này; ảnh PASS sau, Security Hub, dashboard nằm trong [reports/week3/khang-967702631932/ket-qua-tuan-3.md](../../reports/week3/khang-967702631932/ket-qua-tuan-3.md) (mục 5).

## Tài khoản chính: ảnh FAIL trước, lệnh sửa, PASS sau

| Lệnh | Lỗi | Trước | Lệnh sửa | Sau |
| --- | --- | --- | --- | --- |
| 1 | Cổng 22, 3389 mở Internet | [truoc](duy-338057626643/d_t3_loi1_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi1_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi1_sau.png) |
| 3 | IMDSv2 cspm-target | [truoc](duy-338057626643/d_t3_loi3_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi3_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi3_sau.png) |
| 4 | Mã hóa EBS mặc định | [truoc](duy-338057626643/d_t3_loi4_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi4_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi4_sau.png) |
| 15 | Volume EBS chưa mã hóa | [truoc](duy-338057626643/d_t3_loi15_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi15_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi15_sau.png) |
| 13 | CloudTrail đa Region | [truoc](duy-338057626643/d_t3_loi13_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi13_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi13_sau.png) |
| 7 | Versioning bucket báo cáo | [truoc](duy-338057626643/d_t3_loi7_truoc.png) | [lenh_sua](duy-338057626643/d_t3_loi7_lenh_sua.png) | [sau](duy-338057626643/d_t3_loi7_sau.png) |

## Tài khoản chính: ảnh khác

| File | Nội dung |
| --- | --- |
| [d_t3_check.png](duy-338057626643/d_t3_check.png) | Kiểm tra tiền điều kiện (`tuan3.sh check`) |
| [d_t3_quet_truoc.png](duy-338057626643/d_t3_quet_truoc.png), [d_t3_quet_sau.png](duy-338057626643/d_t3_quet_sau.png) | Quét riêng các check trước (12 FAIL) và sau khi sửa (0 FAIL) |
| [d_t3_bang_truoc_sau.png](duy-338057626643/d_t3_bang_truoc_sau.png) | Bảng trước/sau từng lỗi |
| [d_t3_sh_truoc.png](duy-338057626643/d_t3_sh_truoc.png), [d_t3_sh_sau.png](duy-338057626643/d_t3_sh_sau.png) | Gửi findings Prowler lên Security Hub (140, rồi 129 và 20 lưu trữ) |
| [d_t3_sh_insight.png](duy-338057626643/d_t3_sh_insight.png) | Insight FAIL theo mức độ trên Security Hub |
| [d_t3_dashboard_cloudwatch.png](duy-338057626643/d_t3_dashboard_cloudwatch.png) | Dashboard CloudWatch CSPM-Prowler |
| [d_t3_full_tong_quan.png](duy-338057626643/d_t3_full_tong_quan.png), [d_t3_full_so_sanh.png](duy-338057626643/d_t3_full_so_sanh.png) | Quét lại toàn bộ trên EC2 runner, so với tuần 2 (140 → 129 FAIL) |
| [d_t3_lab_accessdenied.png](duy-338057626643/d_t3_lab_accessdenied.png) | Thử lệnh IAM bị AccessDenied |
| [d_t3_diem_securityhub.png](duy-338057626643/d_t3_diem_securityhub.png) | Đếm control Security Hub bằng `tuan3.sh diem` (17/12) |
| [d_t3_diem_console.png](duy-338057626643/d_t3_diem_console.png) | Điểm Security Hub CSPM trên console: 83%, CIS 5.0.0 45% |
| [d_t3_runner_stop.png](duy-338057626643/d_t3_runner_stop.png) | Runner EC2 đã dừng sau khi quét |

## Tài khoản phụ

| File | Nội dung |
| --- | --- |
| [k_t3_check.png](khang-967702631932/k_t3_check.png) | Kiểm tra tiền điều kiện |
| [k_t3_scan_truoc.png](khang-967702631932/k_t3_scan_truoc.png) | Quét trước khi sửa |
| [k_t3_loi14_loi6_loi7_loi8_truoc.png](khang-967702631932/k_t3_loi14_loi6_loi7_loi8_truoc.png) | FAIL trước lỗi 14, 6, 7, 8 |
| [k_t3_loi17_loi9_truoc.png](khang-967702631932/k_t3_loi17_loi9_truoc.png) | FAIL trước lỗi 17, 9 |
| [k_t3_securityhub_summary_truoc.png](khang-967702631932/k_t3_securityhub_summary_truoc.png), [k_t3_securityhub_standards_truoc.png](khang-967702631932/k_t3_securityhub_standards_truoc.png) | Security Hub trước khi sửa (82%) |
| [tuan3-24110238.zip](khang-967702631932/tuan3-24110238.zip) | Gói log và kết quả của Khang |
