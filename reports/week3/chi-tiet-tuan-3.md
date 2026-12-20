# Chi tiết tuần 3 (bổ sung cho báo cáo tuần 3)

Báo cáo nộp trên website chỉ ghi kết quả chính. File này ghi phần chi tiết: thành phần mới, cách chạy script, ảnh FAIL/PASS từng lỗi, giải thích FAIL mới, xác minh lỗi "Learner Lab chặn" và các vấn đề gặp phải.

Kết quả từng người: [Duy (tài khoản chính 338057626643)](duy-338057626643/bang-truoc-sau.md) · [Khang (tài khoản phụ 967702631932)](khang-967702631932/ket-qua-tuan-3.md)

## 1. Thành phần thêm mới hoặc thay đổi

| Thành phần | Tên tài nguyên | Vai trò |
| --- | --- | --- |
| Security Hub CSPM | Tích hợp Prowler, insight "CSPM-Prowler: FAIL theo muc do" | Nhận findings FAIL của Prowler (`--security-hub --send-sh-only-fails`), nhóm theo mức độ; finding đã hết lỗi được Prowler tự lưu trữ ở lần gửi sau |
| CloudWatch | Dashboard CSPM-Prowler, metric CSPM/Prowler FailedFindings | Vẽ số FAIL theo mức độ của các lần quét trước và sau khi sửa |
| CloudTrail | cspm-trail (tài khoản chính) | Trail đa Region, kiểm tra toàn vẹn log, ghi vào cspm-archive-<account>/cloudtrail/ |
| EC2 / EBS | cspm-bad-sg, cspm-target, volume mã hóa mới | Gỡ cổng 22, 3389; IMDSv2 bắt buộc; mã hóa EBS mặc định; thay volume chưa mã hóa |
| S3 | Các bucket của hai tài khoản | Versioning, chỉ cho phép HTTPS, access logging, chặn public cấp tài khoản |
| VPC | Flow log (tài khoản phụ) | Ghi vào prowler-reports-<account>/flowlogs/ |

Không tạo bucket mới: log CloudTrail và S3 access log ghi vào cspm-archive-<account> (đã có versioning, mã hóa, chặn HTTP) để không phát sinh thêm FAIL S3. Tài nguyên mới đều gắn tag Project=CSPM-Prowler, Owner=<MSSV> ngay khi tạo; snapshot tạm được xóa sau khi tạo volume mới.

Tiền tố lưu trữ mới:

| Bucket / tiền tố | Nội dung |
| --- | --- |
| prowler-reports-<account>/tuan3/<MSSV>/scan-truoc/, scan-sau/ | Quét riêng các check trước và sau khi sửa |
| prowler-reports-<account>/tuan3/<MSSV>/sh-truoc/, sh-sau/ | Lần quét gửi findings lên Security Hub |
| prowler-reports-<account>/after-fix/<ec2\|cloudshell>/ | Quét lại toàn bộ sau khi sửa |
| prowler-reports-<account>/flowlogs/ | VPC Flow Logs |
| cspm-archive-<account>/cloudtrail/, s3-access-logs/ | Log CloudTrail và S3 server access log |

## 2. Cách chạy script

Lệnh sửa chạy trong CloudShell; các lần quét trên tài khoản chính chạy trên runner EC2 cspm-prowler-runner bằng LabRole rồi dừng máy. Mỗi bước in khối MINH CHỨNG (Account ID, Region, giờ Việt Nam), ghi log riêng, tách dòng AccessDenied và sao lưu lên S3.

```bash
bash scripts/tuan3.sh truoc          # quét riêng các check của mình, lưu truoc.csv
bash scripts/tuan3.sh xem truoc 1    # in kết quả lỗi 1 để chụp ảnh FAIL
bash scripts/tuan3.sh sua 1          # chạy remediate.sh 1
bash scripts/tuan3.sh sau            # quét lại, lưu sau.csv; xem sau 1 để chụp PASS
bash scripts/tuan3.sh bang           # bảng trước/sau từng lỗi
bash scripts/tuan3.sh sh truoc|sau   # gửi findings Prowler lên Security Hub, insight, metric
bash scripts/tuan3.sh full           # quét lại toàn bộ, so với baseline tuần 2
```

Lưu ý trong [remediate.sh](../../scripts/remediate.sh):

- Lỗi 8 gộp statement chặn HTTP vào bucket policy có sẵn, không ghi đè, để bucket của AWS Config vẫn nhận dữ liệu.
- Lỗi 15 tạo snapshot, tạo volume mã hóa rồi xóa volume cũ; với ổ gốc của cspm-target thì dừng máy, thay ổ, bật lại. Không hoàn tác được nên script yêu cầu gõ `yes`.
- Lỗi 17 ghi access log về cspm-archive-<account>; bucket nhận log không tự ghi log cho chính nó (tránh vòng lặp), nên còn 1 FAIL có lý do.
- Khi gửi findings lên Security Hub, script tạm tắt rule cspm-high-findings để không gửi hàng chục email, rồi bật lại.

## 3. Ảnh FAIL trước và PASS sau từng lỗi

| Lệnh | Lỗi | Người | FAIL trước → sau | Ảnh FAIL trước | Ảnh PASS sau |
| --- | --- | --- | --- | --- | --- |
| 1 | Gỡ cổng 22, 3389 mở cho Internet (2 Critical, 2 High) | Duy | 4 → 0 | [loi1_truoc](../../evidence/week3/duy-338057626643/d_t3_loi1_truoc.png) | [loi1_sau](../../evidence/week3/duy-338057626643/d_t3_loi1_sau.png) |
| 3 | IMDSv2 trên cspm-target | Duy | 1 → 0 | [loi3_truoc](../../evidence/week3/duy-338057626643/d_t3_loi3_truoc.png) | [loi3_sau](../../evidence/week3/duy-338057626643/d_t3_loi3_sau.png) |
| 4 | Mã hóa EBS mặc định | Duy | 1 → 0 | [loi4_truoc](../../evidence/week3/duy-338057626643/d_t3_loi4_truoc.png) | [loi4_sau](../../evidence/week3/duy-338057626643/d_t3_loi4_sau.png) |
| 15 | Thay 2 volume chưa mã hóa (gồm ổ gốc cspm-target) | Duy | 2 → 0 | [loi15_truoc](../../evidence/week3/duy-338057626643/d_t3_loi15_truoc.png) | [loi15_sau](../../evidence/week3/duy-338057626643/d_t3_loi15_sau.png) |
| 13 | CloudTrail đa Region | Duy | 1 → 0 | [loi13_truoc](../../evidence/week3/duy-338057626643/d_t3_loi13_truoc.png) | [loi13_sau](../../evidence/week3/duy-338057626643/d_t3_loi13_sau.png) |
| 7 | Versioning bucket báo cáo và 2 bucket khác | Duy | 3 → 0 | [loi7_truoc](../../evidence/week3/duy-338057626643/d_t3_loi7_truoc.png) | [loi7_sau](../../evidence/week3/duy-338057626643/d_t3_loi7_sau.png) |
| 14, 6, 7, 8, 17, 9 | IMDSv2 cấp tài khoản, chặn public S3, versioning, HTTPS, access logging, VPC Flow Logs | Khang | 13 → 1 | [ket-qua-tuan-3.md, mục 5](khang-967702631932/ket-qua-tuan-3.md) | [ket-qua-tuan-3.md, mục 5](khang-967702631932/ket-qua-tuan-3.md) |

Ảnh lệnh sửa của Duy: [1](../../evidence/week3/duy-338057626643/d_t3_loi1_lenh_sua.png), [3](../../evidence/week3/duy-338057626643/d_t3_loi3_lenh_sua.png), [4](../../evidence/week3/duy-338057626643/d_t3_loi4_lenh_sua.png), [15](../../evidence/week3/duy-338057626643/d_t3_loi15_lenh_sua.png), [13](../../evidence/week3/duy-338057626643/d_t3_loi13_lenh_sua.png), [7](../../evidence/week3/duy-338057626643/d_t3_loi7_lenh_sua.png). Ảnh khác: [check](../../evidence/week3/duy-338057626643/d_t3_check.png), [quét trước](../../evidence/week3/duy-338057626643/d_t3_quet_truoc.png), [quét sau](../../evidence/week3/duy-338057626643/d_t3_quet_sau.png), [Security Hub trước](../../evidence/week3/duy-338057626643/d_t3_sh_truoc.png), [Security Hub sau](../../evidence/week3/duy-338057626643/d_t3_sh_sau.png), [quét toàn bộ](../../evidence/week3/duy-338057626643/d_t3_full_tong_quan.png), [tuan3.sh diem](../../evidence/week3/duy-338057626643/d_t3_diem_securityhub.png), [runner đã dừng](../../evidence/week3/duy-338057626643/d_t3_runner_stop.png).

## 4. Giải thích kết quả quét lại

- Tài khoản chính: 20 cặp (check, tài nguyên) hết FAIL, gồm 12 FAIL của 8 lỗi và 8 FAIL đi kèm (cổng mở mọi port, trail ghi management event và Bedrock, lifecycle bucket báo cáo, backup và snapshot của volume cũ đã xóa).
- 9 FAIL mới trên tài khoản chính đều do tài nguyên vừa tạo khi sửa: cspm-trail có 5 FAIL (MFA delete bucket log, gửi log sang CloudWatch Logs, CloudTrail Insights, mã hóa KMS, access logging bucket log); 2 volume mã hóa mới có 4 FAIL (chưa thuộc backup plan, chưa có snapshot). Các mục này tốn phí, nhóm xếp Chấp nhận rủi ro; MFA delete chỉ bật được bằng root nên Learner Lab chặn.
- Tài khoản phụ: hết 13 FAIL (12 của 6 lỗi và lifecycle bucket báo cáo), không có FAIL mới. Còn 1 FAIL lỗi 17 ở cspm-archive-967702631932 (bucket nhận log).
- Security Hub CSPM cập nhật chậm hơn Prowler vì cần AWS Config đánh giá lại. Lần đo 21:31 ngày 17/12 CIS 5.0.0 chưa tăng; đo lại trên console 23:31 ngày 20/12 được 83% (CIS 45%, FSBP 89%).
- So sánh đầy đủ: [so-sanh-baseline-afterfix.txt](duy-338057626643/so-sanh-baseline-afterfix.txt).

## 5. Xác minh lỗi "Learner Lab chặn"

| Lỗi | Lệnh thử | Kết quả |
| --- | --- | --- |
| iam_password_policy_minimum_length_14, iam_password_policy_uppercase | aws iam update-account-password-policy | AccessDenied (17/12 21:16, tài khoản chính) |
| iam_support_role_created | aws iam create-role cspm-support-role | AccessDenied, không có role nào được tạo |
| Hai lỗi trên (tài khoản phụ) | IAM Policy Simulator | implicitDeny, khớp tài khoản chính |
| iam_role_cross_service_confused_deputy_prevention | Không thử (role nền tảng của Lab) | Giữ Learner Lab chặn |

Ảnh: [d_t3_lab_accessdenied.png](../../evidence/week3/duy-338057626643/d_t3_lab_accessdenied.png)

## 6. Vấn đề gặp phải

| Vấn đề | Nguyên nhân | Cách xử lý |
| --- | --- | --- |
| git pull trong CloudShell báo lỗi | ~/cspm-prowler cũ tải thủ công, không phải bản clone | Xóa, git clone lại |
| Widget số FAIL trên dashboard trống | Period 1 ngày, khung xem 3 giờ | Đổi period 1 phút, sửa trong iac/cspm-foundation.yaml |
| Bước lab in "Tạo được role" dù bị từ chối | grep khớp ARN trong thông báo AccessDenied | Sửa grep trong tuan3.sh chỉ khớp dòng bắt đầu bằng ARN |
| Insight ngay sau khi gửi lại vẫn số cũ | Security Hub cần vài phút để lưu trữ finding cũ | Chụp lại sau vài phút |
