# Kết quả tuần 1 (04/12–11/12/2026)

Ảnh chụp màn hình thật trên AWS Console/CloudShell, đặt tên theo số Hình trong báo cáo tuần 1 (Hình 1 là sơ đồ kiến trúc ở `docs/architecture/`).

- `duy-338057626643/`: Hình 2–21 và 35–37, tài khoản chính (Lê Quang Duy).
- `khang-967702631932/`: Hình 22–34, tài khoản phụ (Bùi Sĩ Khang).

Dòng email đăng nhập phiên lab (`...@student.hcmute.edu.vn`) đã được che đen trước khi đưa lên repo công khai; Account ID, Region, giờ hệ thống giữ nguyên để đối chiếu.

## Tài khoản chính 338057626643 (Lê Quang Duy)

| Hạng mục | Kết quả |
| --- | --- |
| Bucket báo cáo | `prowler-reports-338057626643`, us-east-1, tag Project=CSPM-Prowler, Owner=24110181, SSE-S3, Block all public access On |
| Prowler | 5.54.0 cài bằng `scripts/install-cloudshell.sh` |
| Security Hub CSPM | Bật 07/12/2026; điểm 84% (330 control Passed, 54 Failed) |
| AWS Config | Bật 07/12/2026, recorder đang ghi |
| Tài nguyên lỗi có chủ đích (11/12) | SG `sg-0172c8c2faeea3f31` mở 22/3389; EC2 `i-03b741f2b286539ef` cho IMDSv1; EBS `vol-015187eeb77526882` không mã hóa; S3 `cspm-test-338057626643` không versioning, không ép HTTPS |

Quét baseline (`scripts/run-scan.sh baseline` + `scripts/summarize.py`), 11/12/2026:

| Chỉ số | Giá trị |
| --- | --- |
| Tổng kết quả | 373 |
| PASS / FAIL / MANUAL | 216 / 127 / 30 |
| FAIL theo mức độ | Critical 2, High 32, Medium 59, Low 34, Informational 0 |
| FAIL theo dịch vụ (top 10) | s3 28, iam 22, cloudwatch 21, ec2 21, awslambda 15, cloudtrail 5, vpc 5, sagemaker 3, guardduty 2, backup 1 |
| Số check khác nhau bị FAIL | 81 (ghi ra findings-classify.csv) |

Báo cáo gốc: `s3://prowler-reports-338057626643/baseline/cloudshell/` (HTML, CSV, OCSF JSON, compliance CSV).

Lưu ý: 54 Failed của Security Hub là số control, 127 FAIL của Prowler là số kết quả theo tài nguyên, nên không so trực tiếp.

## Tài khoản phụ 967702631932 (Bùi Sĩ Khang), 10/12/2026

- Smoke test S3 (`scripts/smoke-test.sh`): 22 check, 35 kết quả, 16 PASS / 19 FAIL (High 1, Medium 10, Low 8), 0 AccessDenied.
- AWS Config: recording on, Continuous, ghi mọi loại tài nguyên.
- Security Hub CSPM: FSBP v1.0.0 (366 control) và CIS v1.2.0 (42 control) đã bật, đang ở trạng thái No data.
- Tài nguyên lỗi: SG `cspm-bad-sg` mở 22/3389, EC2 `cspm-target` IMDSv2 Optional, EBS `cspm-test-unencrypted` không mã hóa, S3 `cspm-test-967702631932` không versioning.
- Quét baseline CloudShell: file CSV/HTML/OCSF đưa lên `s3://prowler-reports-967702631932/baseline/cloudshell/`.
- Stack `cspm-foundation` (`iac/cspm-foundation.yaml`): CREATE_COMPLETE lúc 23:51 ngày 10/12/2026.

## Sự cố đã xử lý

| Lỗi | Cách xử lý |
| --- | --- |
| CloudShell lỗi credentials container-role (HTTP 500) | Đóng, mở lại phiên và chạy lại lệnh |
| CloudShell "Timed out while opening the session" | Thử lại |
| Bảng điều khiển Config không tải được CloudWatch | Kiểm tra trạng thái Config bằng AWS CLI |
| Tag bucket lệch quy ước | Gắn lại bằng `scripts/fix-tags.sh` (put-bucket-tagging) |
| Security Hub INCOMPLETE (NO_AVAILABLE_CONFIGURATION_RECORDER) ở tài khoản phụ | Bật Config recorder ghi mọi tài nguyên, Continuous |
| Object Lock của bucket báo AccessDenied | Giới hạn quyền Learner Lab, ghi nhận để phân biệt với FAIL |
