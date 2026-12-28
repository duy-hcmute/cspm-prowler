# cspm-prowler: Cloud Security Posture Assessment với Prowler (AWS)

Đồ án môn Điện toán đám mây (Cloud Computing), HK1 2026–2027, Khoa CNTT, Trường ĐH Công nghệ Kỹ thuật TP.HCM.
Đề tài: **Cloud Security Posture Assessment with Prowler/ScoutSuite** (nhóm Security & Compliance). GVHD: thầy Huỳnh Xuân Phụng.

| Họ tên | MSSV | Vai trò |
| --- | --- | --- |
| Lê Quang Duy | 24110181 | Trưởng nhóm, tài khoản Learner Lab chính |
| Bùi Sĩ Khang ([TieuKhang06](https://github.com/TieuKhang06)) | 24110238 | Tài khoản Learner Lab phụ (kiểm thử độc lập) |

Môi trường: AWS Academy Learner Lab, region `us-east-1`, chỉ dùng quyền phiên lab và `LabRole`/`LabInstanceProfile` (không tạo IAM user/role). Công cụ: Prowler CLI 5.54.0 (CloudShell), AWS Security Hub CSPM, AWS Config, CloudFormation, EventBridge, SNS, CloudWatch.

![Sơ đồ kiến trúc](docs/architecture/architecture.png)

## Kết quả tuần 1 (04/12–11/12/2026)

- Tài khoản chính: quét baseline toàn bộ `us-east-1` bằng Prowler 5.54.0 → **373 kết quả: 216 PASS, 127 FAIL, 30 MANUAL**. FAIL theo mức độ: Critical 2, High 32, Medium 59, Low 34. Dịch vụ nhiều FAIL nhất: S3 28, IAM 22, CloudWatch 21, EC2 21, Lambda 15. 81 check khác nhau bị FAIL.
- Security Hub CSPM (tài khoản chính): điểm bảo mật **84%** (330 control Passed, 54 Failed).
- Tài khoản phụ: smoke test S3 (22 check, 35 kết quả: 16 PASS, 19 FAIL, 0 AccessDenied), AWS Config ghi liên tục, stack CloudFormation `cspm-foundation` CREATE_COMPLETE.
- Chi tiết: [evidence/week1/README.md](evidence/week1/README.md), nhật ký giờ làm: [docs/worklogs/week-01/worklog.md](docs/worklogs/week-01/worklog.md).

## Kết quả tuần 2 (11/12–18/12/2026)

Mỗi thành viên tự commit bằng tài khoản của mình (Lê Quang Duy: duy-hcmute, Bùi Sĩ Khang: TieuKhang06).

- Tài khoản chính (Duy): quét trên EC2 `cspm-prowler-runner` (Prowler 5.55.0, LabRole) → **451 kết quả, 140 FAIL**; 13 FAIL tăng so với CloudShell đều do tài nguyên mới. Bật CIS 5.0.0 trên Security Hub CSPM (**42%**) và Prowler `cis_5.0_aws` (32/39 yêu cầu FAIL). Đối chiếu FSBP: 14 control cả hai cùng FAIL. Luồng EventBridge → SNS → email đã kiểm chứng.
- Tài khoản phụ (Khang): quét lại → **402 kết quả, 136 FAIL**, 0 AccessDenied; Security Hub CSPM **82%**.
- Phân loại **24 lỗi** (mỗi người 12): 14 Sửa được, 4 Learner Lab chặn, 6 Chấp nhận rủi ro.
- Chi tiết: [reports/week2/README.md](reports/week2/README.md), ảnh: [evidence/week2/README.md](evidence/week2/README.md), nhật ký giờ làm: [docs/worklogs/week-02/worklog.md](docs/worklogs/week-02/worklog.md).

## Kết quả tuần 3 (18/12–25/12/2026)

- Tài khoản chính (Duy): sửa lỗi 1, 3, 4, 15, 13 (8 lỗi) và 7 (versioning bucket báo cáo) bằng `remediate.sh` → 12 FAIL về 0. Quét lại trên EC2 runner: **458 kết quả, 129 FAIL** (tuần 2: 140), Critical 2 → 0. Security Hub CSPM **83%** (tuần 2: 81%), CIS 5.0.0 45%.
- Tài khoản phụ (Khang): sửa lỗi 14, 6, 7, 8, 17, 9 → 13 FAIL còn 1. Quét lại: **393 kết quả, 123 FAIL** (tuần 2: 136), không có FAIL mới.
- Findings Prowler đã đưa vào Security Hub CSPM (`--security-hub --send-sh-only-fails`), có insight và dashboard CloudWatch `CSPM-Prowler`; video demo lỗi 14, 6.
- Chi tiết: [reports/week3/chi-tiet-tuan-3.md](reports/week3/chi-tiet-tuan-3.md), ảnh: [evidence/week3/README.md](evidence/week3/README.md), nhật ký giờ làm: [docs/worklogs/week-03/worklog.md](docs/worklogs/week-03/worklog.md).

## Kết quả tuần 4 (25/12/2026–01/01/2027)

- Tài khoản chính (Duy): quét cuối ngày 26/12 → **458 kết quả, 129 FAIL**, không có FAIL mới so với tuần 3; Security Hub CSPM **83%**, CIS 5.0.0 45%. Đối chiếu theo FSBP: 13 control cả hai cùng FAIL, 9 chỉ Prowler, 20 chỉ Security Hub.
- Tài khoản phụ (Khang): quét cuối ngày 25/12 → **393 kết quả, 123 FAIL**; Security Hub CSPM **83%** (tuần 3: 82%). Đối chiếu theo FSBP: 11, 11, 22.
- Thử nghiệm Phase 2 ngày 26/12: timer tự quét trên runner, gửi email khi có FAIL mới, quét bù khi máy bật lại ([docs/phase-2.md](docs/phase-2.md)).
- Tài khoản chính đã dọn ngày 27/12, giữ bucket báo cáo đến sau hội đồng. Chi phí 5,25 USD (01–27/12, chưa trừ credit).
- Tài khoản phụ đã dọn và tắt dịch vụ ngày 28/12, còn bucket báo cáo và bucket của AWS Config. Chi phí 3,08 USD (01–28/12, tạm tính, chưa trừ credit). Video demo và tổng hợp: [reports/week4/khang-967702631932/README.md](reports/week4/khang-967702631932/README.md).
- Báo cáo cuối: [reports/week4/bao-cao-cuoi.md](reports/week4/bao-cao-cuoi.md), nhật ký giờ làm: [docs/worklogs/week-04/worklog.md](docs/worklogs/week-04/worklog.md).

## Cấu trúc thư mục

```
cspm-prowler/
├── scripts/
│   ├── common.sh                 # Biến dùng chung (region, tag, bucket), khối MINH CHỨNG
│   ├── install-cloudshell.sh     # Cài Prowler 5.54.0 vào /tmp/prowler-venv
│   ├── smoke-test.sh             # Quét thử riêng S3, gom AccessDenied
│   ├── create-test-resources.sh  # Tạo tài nguyên lỗi có chủ đích
│   ├── run-scan.sh               # Quét us-east-1, xuất CSV/HTML/OCSF, đẩy lên S3
│   ├── summarize.py              # Thống kê FAIL theo mức độ/dịch vụ, ghi findings-classify.csv
│   ├── fix-tags.sh               # Gắn lại tag bucket theo quy ước
│   ├── week1-check.sh            # Ghi nhận VPC mặc định, LabRole, Config, Security Hub
│   ├── securityhub-export.sh     # Xuất finding FAILED của Security Hub CSPM
│   ├── compare.py                # Đối chiếu Prowler với Security Hub theo control FSBP
│   ├── launch-runner.sh, ec2-userdata.sh  # EC2 chạy Prowler (tuần 2)
│   ├── publish-metrics.sh        # Đẩy số FAIL lên CloudWatch (namespace CSPM/Prowler)
│   ├── remediate.sh              # Sửa lỗi theo số, in trạng thái trước/sau (tuần 3)
│   ├── tuan2.sh                  # Chạy các việc tuần 2 theo mạch
│   ├── tuan3.sh                  # Chạy các bước tuần 3: quét trước/sau, sửa, Security Hub, quét lại
│   ├── tuan4.sh                  # Các bước tuần 4: quét cuối, điểm, so sánh, kiểm thử, chi phí, dọn
│   ├── lich-quet.sh              # Thử nghiệm Phase 2: quét theo lịch, email khi có FAIL mới
│   └── cleanup.sh                # Bản dọn tài nguyên đầu tiên, tuần 4 dùng tuan4.sh don
├── iac/cspm-foundation.yaml      # CloudFormation: bucket lưu trữ, SNS, EventBridge, CloudWatch
├── docs/
│   ├── architecture/             # Sơ đồ kiến trúc (draw.io, PNG)
│   ├── phase-2.md                # Đề xuất Phase 2 và kết quả thử nghiệm
│   ├── research.md               # Tìm hiểu Security Hub CSPM, Config, CloudWatch, EventBridge, SNS
│   ├── guidelines/               # Quy ước đặt tên và gắn tag
│   ├── plans/week-01..week-04/   # Kế hoạch và phân công từng tuần
│   ├── worklogs/week-01..week-04/ # Nhật ký giờ làm từng tuần
│   └── test-resources.md         # Danh sách tài nguyên lỗi có chủ đích
├── evidence/week1/..week4/       # Ảnh minh chứng từng tuần, tách theo tài khoản
├── reports/week1/..week4/        # Kết quả quét, đối chiếu, bảng phân loại lỗi
└── AI-USAGE.md                   # Khai báo sử dụng AI
```

## Cách chạy (trong AWS CloudShell)

```bash
cd ~/cspm-prowler && export OWNER=<MSSV>
bash scripts/install-cloudshell.sh          # cài Prowler 5.54.0 vào /tmp/prowler-venv (mỗi phiên lab)
bash scripts/smoke-test.sh                  # quét thử riêng S3, gom AccessDenied
bash scripts/create-test-resources.sh       # SG mở 22/3389, EC2 cho IMDSv1, EBS không mã hóa, S3 không versioning
bash scripts/run-scan.sh baseline           # prowler aws -f us-east-1 -M csv html json-ocsf, đẩy lên S3
python3 scripts/summarize.py /tmp/out-baseline-cloudshell/baseline-cloudshell.csv
# tuần 3–4: remediate.sh <số lỗi> → run-scan.sh after-fix → compare.py → tuan4.sh don
```

Triển khai hạ tầng cảnh báo:

```bash
aws cloudformation deploy --stack-name cspm-foundation --template-file iac/cspm-foundation.yaml \
  --parameter-overrides Owner=<MSSV> AlertEmail=<email> --region us-east-1 --tags Project=CSPM-Prowler Owner=<MSSV>
```

## Tiến độ

| Tuần | Thời gian | Nội dung |
| --- | --- | --- |
| 1 | 04/12–11/12 | Kiến trúc, bucket báo cáo, cài Prowler, bật Security Hub CSPM và Config, quét baseline |
| 2 | 11/12–18/12 | EC2 runner, phân loại ≥ 20 lỗi, đối chiếu Prowler với Security Hub (CIS 5.0.0) |
| 3 | 18/12–25/12 | Sửa 14 lỗi bằng remediate.sh, đưa findings vào Security Hub CSPM, dashboard, quét lại (đã nộp 21/12) |
| 4 | 25/12–01/01 | Quét lại, so sánh trước/sau, chi phí, dọn dẹp, báo cáo cuối |

Khai báo dùng AI: [AI-USAGE.md](AI-USAGE.md).
