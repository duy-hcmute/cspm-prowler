# Kết quả chi tiết tuần 2 (tài khoản chính 338057626643)

Số liệu thô: thư mục `duy-338057626643/` (compare.csv, findings-classify.csv, prowler-cis5.csv, sh-findings.json, nhật ký trong logs/). Ảnh: `evidence/week2/`.

##  Kết quả trên tài khoản chính 338057626643 (Lê Quang Duy)

| Hạng mục kế hoạch | Kết quả | Minh chứng |
| --- | --- | --- |
| Quét baseline trên EC2 `cspm-prowler-runner` | Prowler 5.55.0: 451 kết quả, 281 PASS, 140 FAIL (Critical 2, High 35, Medium 65, Low 38), 82 check khác nhau bị FAIL | Hình 46, 60 |
| So sánh CloudShell (5.54.0) và EC2 (5.55.0) | CloudShell 373 kết quả, 127 FAIL; EC2 451 kết quả, 140 FAIL. 13 FAIL tăng thêm đều thuộc tài nguyên nhóm tạo sau lần quét CloudShell (stack cspm-foundation, bucket lưu trữ, SNS, runner); không có FAIL nào biến mất. 3 check chỉ có ở bản 5.55.0 | Hình 60, 61 |
| Đối chiếu Prowler với Security Hub theo FSBP | 14 control cả hai cùng FAIL, 12 chỉ Prowler, 44 chỉ Security Hub; Security Hub có 69 finding FAILED (Critical 4, High 12, Medium 33, Low 20) | Hình 63 |
| Bật CIS 5.0.0 trên Security Hub CSPM | Bật 03:43 ngày 12/12, trạng thái READY lúc 04:05 | Hình 39 |
| Đối chiếu theo CIS 5.0 | Prowler: 39 yêu cầu, 5 PASS, 32 FAIL, 2 MANUAL. Security Hub lúc 12:43: 19 finding FAILED thuộc 17 control (lúc 04:06 mới 8 finding, 6 control vì còn đang đánh giá). Điểm CIS 5.0.0: 42% (16 Passed, 17 Failed) | Hình 64, 65 |
| Điểm Security Hub CSPM (làm mốc cho tuần 3) | Tổng 81% (325 Passed, 66 Failed); FSBP 88%; CIS 1.2.0 13% | Hình 65 |
| Kiểm chứng luồng cảnh báo EventBridge, SNS, email, CloudWatch alarm | Gửi finding HIGH thử, email đến trong vài giây; alarm chuyển OK sang ALARM; đã đặt finding thử về RESOLVED | Hình 52, 53 |
| Kiểm tra tag tài nguyên | 15 tài nguyên có Project=CSPM-Prowler, tất cả có Owner=24110181, không cái nào thiếu | Hình 54 |
| Phân loại lỗi | 12 dòng của Duy trong findings.xlsx (Sửa được / Learner Lab chặn / Chấp nhận rủi ro) | findings.xlsx |

Nhận xét: hai lỗi Critical là cổng RDP và SSH của máy thử mở ra Internet, đúng các lỗi cố ý tạo ở tuần 1. Điểm Security Hub hiện tại được giữ làm mốc "trước", sau khi sửa ở tuần 3 sẽ so sánh. Quét xong nhóm đã dừng (Stop, không Terminate) máy runner để tiết kiệm credit.

##  Khó khăn và cách xử lý

| Vấn đề | Cách xử lý |
| --- | --- |
| Stack cspm-foundation lỗi hai lần do tham số AlertEmail để giá trị mẫu | Dùng đúng email nhận cảnh báo của sinh viên, deploy lại thành công |
| CIS 5.0.0 mới bật nên Security Hub chưa đánh giá xong | Đo hai lần (04:06 và 12:43), ghi rõ giờ đo; số control FAILED tăng từ 6 lên 17 |
| Prowler trong CloudShell mất mỗi phiên mới | Cài lại bằng `scripts/install-cloudshell.sh` trước khi chạy |
| Mục GuardDuty: không rõ do Learner Lab chặn hay do tính phí | Chạy `aws guardduty list-detectors` trả về rỗng (gọi được, không bị chặn) nên xếp vào "Chấp nhận rủi ro", không ghi là Learner Lab chặn |

