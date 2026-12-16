# Kết quả chi tiết tuần 2 (11/12 đến 18/12/2026)

Số Hình theo báo cáo tuần 2 (Hình 1 đến 13); bấm vào để xem ảnh. Ảnh không đánh số trong báo cáo ghi là "ảnh". Toàn bộ ảnh: `evidence/week2/`. Mỗi thành viên tự commit phần của mình bằng tài khoản GitHub riêng (duy-hcmute, TieuKhang06).

## Tài khoản chính 338057626643 (Lê Quang Duy)

Số liệu thô: thư mục `duy-338057626643/` (compare.csv, findings-classify.csv, prowler-cis5.csv, sh-findings.json, sh-cis5-failed.txt, nhật ký trong logs/).

| Hạng mục kế hoạch | Kết quả | Minh chứng |
| --- | --- | --- |
| Kiểm tra tiền điều kiện | `tuan2.sh check` đạt trên tài khoản chính | [Hình 2](../../evidence/week2/duy-338057626643/hinh-38-kiem-tra-tien-dieu-kien.png) |
| Quét baseline trên EC2 `cspm-prowler-runner` | Prowler 5.55.0: 451 kết quả, 281 PASS, 140 FAIL (Critical 2, High 35, Medium 65, Low 38), 82 check khác nhau bị FAIL; quét xong dừng máy (Stop) | [ảnh](../../evidence/week2/duy-338057626643/hinh-40-tao-ec2-runner.png), [Hình 4](../../evidence/week2/duy-338057626643/hinh-41-runner-quet-baseline-xong.png), [Hình 5](../../evidence/week2/duy-338057626643/hinh-42-ec2-runner-stopped.png) |
| Tải baseline, tạo danh sách phân loại | findings-classify.csv lấy từ lần quét EC2 | [ảnh](../../evidence/week2/duy-338057626643/hinh-43-tai-baseline-findings-classify.png) |
| So sánh CloudShell (5.54.0) và EC2 (5.55.0) | CloudShell 373 kết quả, 127 FAIL; EC2 451 kết quả, 140 FAIL. 13 FAIL tăng thêm đều thuộc tài nguyên nhóm tạo sau lần quét CloudShell (stack cspm-foundation, bucket lưu trữ, SNS, runner); không có FAIL nào biến mất; AccessDenied 0 | [Hình 6](../../evidence/week2/duy-338057626643/hinh-54-so-sanh-cloudshell-ec2.png), [ảnh](../../evidence/week2/duy-338057626643/hinh-55-accessdenied-hai-ben.png) |
| Đối chiếu Prowler với Security Hub theo FSBP | 14 control cả hai cùng FAIL, 12 chỉ Prowler, 44 chỉ Security Hub; Security Hub có 69 finding FAILED (Critical 4, High 12, Medium 33, Low 20) | [Hình 6](../../evidence/week2/duy-338057626643/hinh-56-doi-chieu-prowler-securityhub.png) |
| Bật CIS 5.0.0 trên Security Hub CSPM | Bật 03:43 ngày 12/12, READY lúc 04:05 | [Hình 3](../../evidence/week2/duy-338057626643/hinh-39-bat-cis-5.0.0.png) |
| Đối chiếu theo CIS 5.0 | Prowler: 39 yêu cầu, 5 PASS, 32 FAIL, 2 MANUAL. Security Hub lúc 12:43: 19 finding FAILED thuộc 17 control (lúc 04:06 mới 8 finding, 6 control vì đang đánh giá). Điểm CIS 5.0.0: 42% (16 Passed, 17 Failed) | [Hình 7](../../evidence/week2/duy-338057626643/hinh-57-cis-5.0-prowler-va-securityhub.png), [Hình 8](../../evidence/week2/duy-338057626643/hinh-58-securityhub-cis-5.0.0-diem.png) |
| Điểm Security Hub CSPM (mốc "trước" cho tuần 3) | Tổng 81% (325 Passed, 66 Failed); FSBP 88%; CIS 1.2.0 13% | [Hình 8](../../evidence/week2/duy-338057626643/hinh-58-securityhub-cis-5.0.0-diem.png) |
| Luồng cảnh báo EventBridge, SNS, email, CloudWatch alarm | Stack cspm-foundation, xác nhận SNS; gửi finding HIGH thử, email đến sau vài giây; alarm chuyển OK sang ALARM; finding thử đã đặt về RESOLVED | [ảnh](../../evidence/week2/duy-338057626643/hinh-44-cloudformation-deploy-thanh-cong.png), [ảnh](../../evidence/week2/duy-338057626643/hinh-45-sns-xac-nhan.png), [Hình 9](../../evidence/week2/duy-338057626643/hinh-46-canh-bao-rule-alarm.png), [Hình 10](../../evidence/week2/duy-338057626643/hinh-47-email-canh-bao-sns.png) |
| Kiểm tra tag tài nguyên | 15 tài nguyên có Project=CSPM-Prowler, tất cả có Owner=24110181 | [ảnh](../../evidence/week2/duy-338057626643/hinh-48-kiem-tra-tag-tai-khoan-chinh.png) |
| Phân loại lỗi | 12 lỗi: 8 Sửa được, 2 Learner Lab chặn, 2 Chấp nhận rủi ro | [findings-duy.md](duy-338057626643/findings-duy.md) (bản Excel: [findings-duy.xlsx](duy-338057626643/findings-duy.xlsx)) |

## Tài khoản phụ 967702631932 (Bùi Sĩ Khang)

Số liệu thô: `khang-967702631932/tuan2-24110238.zip` (CSV baseline, compliance, nhật ký, worklog).

| Hạng mục kế hoạch | Kết quả | Minh chứng |
| --- | --- | --- |
| Kiểm tra tiền điều kiện | `tuan2.sh check` đạt trên tài khoản phụ | [ảnh](../../evidence/week2/khang-967702631932/k03_kiem_tra_tien_dieu_kien.png) |
| Kiểm tra tag tài nguyên | 13 tài nguyên đủ tag, Owner=24110238 | [Hình 11](../../evidence/week2/khang-967702631932/k04_kiem_tra_tag_tai_nguyen.png) |
| Quét lại baseline (baseline-tuan2) | Prowler 5.54.0, 20:39 ngày 15/12: 402 kết quả, 236 PASS, 136 FAIL (Critical 1, High 35, Medium 63, Low 37), 30 MANUAL, 82 check; AccessDenied 0 | [ảnh](../../evidence/week2/khang-967702631932/k05_baseline_tuan2_minh_chung.png), [Hình 12](../../evidence/week2/khang-967702631932/k06_baseline_tuan2_fail_theo_muc_do.png) |
| Security Hub CSPM có điểm | Tổng 82% (323 Passed, 61 Failed); FSBP 88%; CIS 1.2.0 13% | [Hình 13](../../evidence/week2/khang-967702631932/k07_securityhub_summary_co_diem.png) |
| Phân loại lỗi | 12 lỗi: 6 Sửa được, 2 Learner Lab chặn (cần xác minh), 4 Chấp nhận rủi ro | [findings-classification-khang.csv](khang-967702631932/findings-classification-khang.csv), [phân tích](khang-967702631932/phan-tich-12-findings-khang.md) |

Nhận xét: hai lỗi Critical trên tài khoản chính là cổng RDP và SSH của máy thử mở ra Internet, đúng các lỗi cố ý tạo ở tuần 1. Cả nhóm phân loại 24 lỗi (mỗi người 12). Điểm Security Hub hiện tại được giữ làm mốc "trước"; sau khi sửa ở tuần 3 sẽ quét lại và so sánh.

## Khó khăn và cách xử lý

| Vấn đề | Cách xử lý |
| --- | --- |
| Stack cspm-foundation lỗi hai lần do tham số AlertEmail để giá trị mẫu | Dùng đúng email nhận cảnh báo của sinh viên, deploy lại thành công |
| CIS 5.0.0 mới bật nên Security Hub chưa đánh giá xong | Đo hai lần (04:06 và 12:43), ghi rõ giờ đo; số control FAILED tăng từ 6 lên 17 |
| Prowler trong CloudShell mất mỗi phiên mới | Cài lại bằng `scripts/install-cloudshell.sh` trước khi chạy |
| Lỗi GuardDuty: không rõ do Learner Lab chặn hay do tính phí | `aws guardduty list-detectors` trả về rỗng (gọi được, không bị chặn) nên xếp vào "Chấp nhận rủi ro" |
