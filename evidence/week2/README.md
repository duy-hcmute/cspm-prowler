# Minh chứng tuần 2 (11/12 đến 18/12/2026)

Ảnh chụp màn hình thật trên AWS Console/CloudShell, đặt tên theo số Hình trong báo cáo tuần 2 (đánh số nối tiếp tuần 1, Hình 38 đến 58). Kết quả chi tiết và bảng phân loại: `reports/week2/README.md`.

- `duy-338057626643/`: tài khoản chính (Lê Quang Duy): Hình 38 đến 48, 54 đến 58.
- `khang-967702631932/`: tài khoản phụ (Bùi Sĩ Khang): Hình 49 đến 53.

| Hình | File | Nội dung |
| --- | --- | --- |
| 38 | duy-338057626643/hinh-38-kiem-tra-tien-dieu-kien.png | Kiểm tra tiền điều kiện (`tuan2.sh check`), tài khoản chính |
| 39 | duy-338057626643/hinh-39-bat-cis-5.0.0.png | Bật CIS 5.0.0 trên Security Hub CSPM |
| 40 | duy-338057626643/hinh-40-tao-ec2-runner.png | Tạo máy cspm-prowler-runner |
| 41 | duy-338057626643/hinh-41-runner-quet-baseline-xong.png | Lần quét baseline trên runner hoàn tất |
| 42 | duy-338057626643/hinh-42-ec2-runner-stopped.png | Runner ở trạng thái stopped |
| 43 | duy-338057626643/hinh-43-tai-baseline-findings-classify.png | Tải baseline từ S3, tạo findings-classify.csv |
| 44 | duy-338057626643/hinh-44-cloudformation-deploy-thanh-cong.png | Triển khai stack cspm-foundation |
| 45 | duy-338057626643/hinh-45-sns-xac-nhan.png | Xác nhận subscription email của cspm-alerts |
| 46 | duy-338057626643/hinh-46-canh-bao-rule-alarm.png | MatchedEvents của rule và lịch sử alarm |
| 47 | duy-338057626643/hinh-47-email-canh-bao-sns.png | Email cảnh báo từ SNS |
| 48 | duy-338057626643/hinh-48-kiem-tra-tag-tai-khoan-chinh.png | Kiểm tra tag tài nguyên tài khoản chính |
| 49 | khang-967702631932/k03_kiem_tra_tien_dieu_kien.png | Kiểm tra tiền điều kiện, tài khoản phụ |
| 50 | khang-967702631932/k04_kiem_tra_tag_tai_nguyen.png | Tài nguyên và tag Project, Owner tài khoản phụ |
| 51 | khang-967702631932/k05_baseline_tuan2_minh_chung.png | Quét lại baseline tài khoản phụ |
| 52 | khang-967702631932/k06_baseline_tuan2_fail_theo_muc_do.png | FAIL theo mức độ lần quét lại |
| 53 | khang-967702631932/k07_securityhub_summary_co_diem.png | Security Hub CSPM tài khoản phụ đã có điểm |
| 54 | duy-338057626643/hinh-54-so-sanh-cloudshell-ec2.png | So sánh lần quét CloudShell và EC2 |
| 55 | duy-338057626643/hinh-55-accessdenied-hai-ben.png | AccessDenied và số check hai lần quét |
| 56 | duy-338057626643/hinh-56-doi-chieu-prowler-securityhub.png | Đối chiếu Prowler và Security Hub theo FSBP |
| 57 | duy-338057626643/hinh-57-cis-5.0-prowler-va-securityhub.png | Đối chiếu CIS 5.0 (Prowler và Security Hub) |
| 58 | duy-338057626643/hinh-58-securityhub-cis-5.0.0-diem.png | Điểm Security Hub CSPM: CIS 5.0.0 42%, tổng 81% |
| (phụ) | duy-338057626643/phu-guardduty-list-detectors.png | `aws guardduty list-detectors` trả rỗng, minh chứng cho lỗi GuardDuty (không đánh số trong báo cáo) |

Bảng phân loại lỗi: `reports/week2/duy-338057626643/findings-duy.xlsx` (Duy, 12 lỗi) và `reports/week2/khang-967702631932/findings-khang.xlsx` (Khang, 12 lỗi).
