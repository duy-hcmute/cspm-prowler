# Minh chứng tuần 2 (11/12 đến 18/12/2026)

Ảnh chụp màn hình thật trên AWS Console/CloudShell, tên file giữ theo cách đánh số cũ (hinh-38 đến hinh-58); cột "Hình" là số Hình trong báo cáo tuần 2 đã nộp (Hình 1 đến 13), "-" là ảnh không đưa vào báo cáo mà chỉ dẫn link. Kết quả chi tiết và bảng phân loại: `reports/week2/README.md`.

- `duy-338057626643/`: tài khoản chính (Lê Quang Duy, đẩy bằng duy-hcmute).
- `khang-967702631932/`: tài khoản phụ (Bùi Sĩ Khang, đẩy bằng TieuKhang06).

| Hình | File | Nội dung |
| --- | --- | --- |
| 2 | [duy-338057626643/hinh-38-kiem-tra-tien-dieu-kien.png](duy-338057626643/hinh-38-kiem-tra-tien-dieu-kien.png) | Kiểm tra tiền điều kiện (`tuan2.sh check`), tài khoản chính |
| 3 | [duy-338057626643/hinh-39-bat-cis-5.0.0.png](duy-338057626643/hinh-39-bat-cis-5.0.0.png) | Bật CIS 5.0.0 trên Security Hub CSPM |
| - | [duy-338057626643/hinh-40-tao-ec2-runner.png](duy-338057626643/hinh-40-tao-ec2-runner.png) | Tạo máy cspm-prowler-runner |
| 4 | [duy-338057626643/hinh-41-runner-quet-baseline-xong.png](duy-338057626643/hinh-41-runner-quet-baseline-xong.png) | Lần quét baseline trên runner hoàn tất |
| 5 | [duy-338057626643/hinh-42-ec2-runner-stopped.png](duy-338057626643/hinh-42-ec2-runner-stopped.png) | Runner ở trạng thái stopped |
| - | [duy-338057626643/hinh-43-tai-baseline-findings-classify.png](duy-338057626643/hinh-43-tai-baseline-findings-classify.png) | Tải baseline từ S3, tạo findings-classify.csv |
| - | [duy-338057626643/hinh-44-cloudformation-deploy-thanh-cong.png](duy-338057626643/hinh-44-cloudformation-deploy-thanh-cong.png) | Triển khai stack cspm-foundation |
| - | [duy-338057626643/hinh-45-sns-xac-nhan.png](duy-338057626643/hinh-45-sns-xac-nhan.png) | Xác nhận subscription email của cspm-alerts |
| 9 | [duy-338057626643/hinh-46-canh-bao-rule-alarm.png](duy-338057626643/hinh-46-canh-bao-rule-alarm.png) | MatchedEvents của rule và lịch sử alarm |
| 10 | [duy-338057626643/hinh-47-email-canh-bao-sns.png](duy-338057626643/hinh-47-email-canh-bao-sns.png) | Email cảnh báo từ SNS |
| - | [duy-338057626643/hinh-48-kiem-tra-tag-tai-khoan-chinh.png](duy-338057626643/hinh-48-kiem-tra-tag-tai-khoan-chinh.png) | Kiểm tra tag tài nguyên tài khoản chính |
| - | [khang-967702631932/k03_kiem_tra_tien_dieu_kien.png](khang-967702631932/k03_kiem_tra_tien_dieu_kien.png) | Kiểm tra tiền điều kiện, tài khoản phụ |
| 11 | [khang-967702631932/k04_kiem_tra_tag_tai_nguyen.png](khang-967702631932/k04_kiem_tra_tag_tai_nguyen.png) | Tài nguyên và tag Project, Owner tài khoản phụ |
| - | [khang-967702631932/k05_baseline_tuan2_minh_chung.png](khang-967702631932/k05_baseline_tuan2_minh_chung.png) | Quét lại baseline tài khoản phụ |
| 12 | [khang-967702631932/k06_baseline_tuan2_fail_theo_muc_do.png](khang-967702631932/k06_baseline_tuan2_fail_theo_muc_do.png) | FAIL theo mức độ lần quét lại |
| 13 | [khang-967702631932/k07_securityhub_summary_co_diem.png](khang-967702631932/k07_securityhub_summary_co_diem.png) | Security Hub CSPM tài khoản phụ đã có điểm |
| 6 | [duy-338057626643/hinh-54-so-sanh-cloudshell-ec2.png](duy-338057626643/hinh-54-so-sanh-cloudshell-ec2.png) | So sánh lần quét CloudShell và EC2 |
| - | [duy-338057626643/hinh-55-accessdenied-hai-ben.png](duy-338057626643/hinh-55-accessdenied-hai-ben.png) | AccessDenied và số check hai lần quét |
| 6 | [duy-338057626643/hinh-56-doi-chieu-prowler-securityhub.png](duy-338057626643/hinh-56-doi-chieu-prowler-securityhub.png) | Đối chiếu Prowler và Security Hub theo FSBP |
| 7 | [duy-338057626643/hinh-57-cis-5.0-prowler-va-securityhub.png](duy-338057626643/hinh-57-cis-5.0-prowler-va-securityhub.png) | Đối chiếu CIS 5.0 (Prowler và Security Hub) |
| 8 | [duy-338057626643/hinh-58-securityhub-cis-5.0.0-diem.png](duy-338057626643/hinh-58-securityhub-cis-5.0.0-diem.png) | Điểm Security Hub CSPM: CIS 5.0.0 42%, tổng 81% |
| - | [duy-338057626643/phu-guardduty-list-detectors.png](duy-338057626643/phu-guardduty-list-detectors.png) | `aws guardduty list-detectors` trả rỗng, minh chứng cho lỗi GuardDuty (không đánh số trong báo cáo) |

Bảng phân loại lỗi: `reports/week2/duy-338057626643/findings-duy.md` (Duy, 12 lỗi) và `reports/week2/khang-967702631932/findings-classification-khang.csv` (Khang, 12 lỗi).
