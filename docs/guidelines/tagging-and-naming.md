# Quy ước đặt tên và gắn tag (thống nhất 07/12/2026)

| Quy ước | Giá trị |
| --- | --- |
| Region | Chỉ `us-east-1`; Prowler luôn chạy với `-f us-east-1` |
| Tag bắt buộc | `Project=CSPM-Prowler`, `Owner=<MSSV người tạo>` (24110181 = Duy, 24110238 = Khang) |
| Bucket báo cáo | `prowler-reports-<AccountId>`, thư mục `smoke/`, `baseline/cloudshell/`, `baseline/ec2/`, `after-fix/` |
| Tài nguyên lỗi có chủ đích | Tiền tố `cspm-` (`cspm-bad-sg`, `cspm-target`, `cspm-test-unencrypted`, `cspm-test-<AccountId>`) |
| IAM | Không tạo IAM user/role/policy; dùng quyền phiên lab, `LabRole`, `LabInstanceProfile` |
| Chi phí | Stop EC2 sau mỗi buổi; tuần 4 chạy `scripts/cleanup.sh` |

Bucket báo cáo lúc tạo (07/12 09:12) được gắn `Project=Prowler-CSPM, Owner=LeQuangDuy`, lệch quy ước; đã gắn lại lúc 22:15 cùng ngày bằng `scripts/fix-tags.sh`.
