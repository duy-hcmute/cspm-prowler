# BÁO CÁO TUẦN 4 VÀ BÁO CÁO CUỐI (25/12/2026 – 01/01/2027)

**Đề tài:** Cloud Security Posture Assessment with Prowler/ScoutSuite (Group: Security & Compliance)  
**GVHD:** TS. Huỳnh Xuân Phụng  
**Môi trường:** AWS Academy Learner Lab, Region us-east-1 (N. Virginia), chỉ dùng quyền phiên lab và LabRole/LabInstanceProfile

## 1. Thông tin thành viên

| STT | Họ và tên | MSSV | Tài khoản GitHub | Vai trò tuần 4 |
| --- | --- | --- | --- | --- |
| 1 | Lê Quang Duy (trưởng nhóm) | 24110181 | [duy-hcmute](https://github.com/duy-hcmute) | Tài khoản chính 338057626643: quét cuối, kiểm thử, chi phí, thử nghiệm Phase 2, dọn tài nguyên, báo cáo cuối |
| 2 | Bùi Sĩ Khang | 24110238 | [TieuKhang06](https://github.com/TieuKhang06) | Tài khoản phụ 967702631932: quét cuối, kiểm thử, so sánh Prowler với Security Hub, đo lại điểm, video demo |

## 2. Trả lời yêu cầu tuần 4 của thầy

| Yêu cầu | Kết quả | Minh chứng |
| --- | --- | --- |
| Kiểm thử tổng thể | Chính: 6/6 mục đã sửa vẫn đạt, các thành phần giám sát hoạt động. Phụ: 5/6 mục đạt, còn 1 FAIL lỗi 17 có lý do | [Duy](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/duy-338057626643/kiem-thu.md), [Khang](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/khang-967702631932/kiem-thu.md) |
| Tổng hợp chi phí | Chính: 5,25 USD, 01–27/12 giờ UTC, chưa trừ credit. Phụ: 3,08 USD, 01–28/12 giờ UTC, số tạm tính | [Chi phí sau khi dọn](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/duy-338057626643/logs/chi-phi-sau-don.txt), [Phụ](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/tat-va-chi-phi-28-12.md) |
| Dọn tài nguyên, giữ bucket báo cáo đến sau hội đồng | Chính: dọn xong 27/12, chỉ còn bucket báo cáo và bucket của AWS Config. Phụ: kiểm kê 14 tài nguyên ngày 26/12 ([trước khi dọn](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/diem-26-12.md)), dọn 28/12, còn bucket báo cáo và bucket của AWS Config ([sau khi dọn](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/chi-phi-va-don-28-12.md)) | [Sau khi dọn](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/duy-338057626643/d_t4_don_sau.png), [log](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/duy-338057626643/logs/don.txt), [tag còn lại](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/duy-338057626643/d_t4_tag_sau_don.png) |
| Báo cáo cuối | File này | [bao-cao-cuoi.md](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/bao-cao-cuoi.md) |
| Video demo ≤ 10 phút | Video 10 cảnh, 9 phút 35 giây | [Video demo](https://drive.google.com/file/d/1kB3VV0Jid2XH3Xxlbl16J8rjiJjcjCEd/view?usp=sharing) |
| Đề xuất Phase 2 | Quét theo lịch và theo dõi xu hướng, đã chạy thử thật ngày 26/12 | [phase-2.md](https://github.com/duy-hcmute/cspm-prowler/blob/main/docs/phase-2.md) |
| Chụp lại điểm tài khoản phụ sau khi Config đánh giá lại | 82% → 83% (326 Passed, 58 Failed), đo 25/12, giữ nguyên khi đo lại 26/12. Chưa xác nhận được mọi rule của Config đã đánh giá lại | [diem-26-12.md](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/diem-26-12.md) |
| Lý do giữ 1 FAIL lỗi 17 | Bucket nhận log không tự ghi log chính nó, xếp Chấp nhận rủi ro | Mục 4.4 |
| Lý do Chấp nhận rủi ro 9 FAIL mới | Đủ 9 FAIL có lý do | Mục 4.4 |
| Commit trong khung 25/12 – 01/01 | Các commit tuần 4 đến 28/12 đều trong khung | Mục 3 |

## 3. Link repository GitHub và commit

Repository (công khai): https://github.com/duy-hcmute/cspm-prowler (nhánh main). Ảnh minh chứng: [evidence/week4](https://github.com/duy-hcmute/cspm-prowler/tree/main/evidence/week4).

| STT | Hạng mục | Người đẩy | Commit |
| --- | --- | --- | --- |
| 1 | Quét cuối, so sánh FSBP, kiểm thử tài khoản phụ | Khang, 25/12 | [c371bc0](https://github.com/duy-hcmute/cspm-prowler/commit/c371bc0), [a44c741](https://github.com/duy-hcmute/cspm-prowler/commit/a44c741), [33e8f4f](https://github.com/duy-hcmute/cspm-prowler/commit/33e8f4f) |
| 2 | Sửa compare.py và tuan4.sh | Duy, 26/12 | [9607d55](https://github.com/duy-hcmute/cspm-prowler/commit/9607d55) |
| 3 | Kết quả và ảnh quét cuối tài khoản chính | Duy, 26/12 | [993b1cf](https://github.com/duy-hcmute/cspm-prowler/commit/993b1cf), [8715448](https://github.com/duy-hcmute/cspm-prowler/commit/8715448) |
| 4 | Lý do Chấp nhận rủi ro 9 FAIL mới | Duy, 26/12 | [052d099](https://github.com/duy-hcmute/cspm-prowler/commit/052d099) |
| 5 | Thử nghiệm quét theo lịch | Duy, 26/12 | [a5ead18](https://github.com/duy-hcmute/cspm-prowler/commit/a5ead18), [ac96e4a](https://github.com/duy-hcmute/cspm-prowler/commit/ac96e4a), [c09d096](https://github.com/duy-hcmute/cspm-prowler/commit/c09d096) |
| 6 | Điểm lần 2, kiểm kê, lý do lỗi 17 tài khoản phụ | Khang, 26/12 | [bea44a9](https://github.com/duy-hcmute/cspm-prowler/commit/bea44a9) |
| 7 | Dọn tài nguyên tài khoản chính | Duy, 27/12 | [2d4ddad](https://github.com/duy-hcmute/cspm-prowler/commit/2d4ddad), [b8f89cc](https://github.com/duy-hcmute/cspm-prowler/commit/b8f89cc) |
| 8 | Chi phí cuối, tắt Security Hub CSPM và Config | Duy, 28/12 | [b0d8214](https://github.com/duy-hcmute/cspm-prowler/commit/b0d8214), [d88d191](https://github.com/duy-hcmute/cspm-prowler/commit/d88d191) |
| 9 | Kế hoạch, Phase 2, worklog, khai báo AI, báo cáo cuối | Duy, 28/12; worklog của Khang: Khang, 28/12 | [c823787](https://github.com/duy-hcmute/cspm-prowler/commit/c823787), [19ca27d](https://github.com/duy-hcmute/cspm-prowler/commit/19ca27d), [4c885bd](https://github.com/duy-hcmute/cspm-prowler/commit/4c885bd), [f3dedb6](https://github.com/duy-hcmute/cspm-prowler/commit/f3dedb6), [f9c2f96](https://github.com/duy-hcmute/cspm-prowler/commit/f9c2f96), [d188af7](https://github.com/duy-hcmute/cspm-prowler/commit/d188af7), [lịch sử worklog](https://github.com/duy-hcmute/cspm-prowler/commits/main/docs/worklogs/week-04/worklog.md), [lịch sử báo cáo](https://github.com/duy-hcmute/cspm-prowler/commits/main/reports/week4/bao-cao-cuoi.md) |
| 10 | Video, chi phí, dọn tài khoản phụ | Khang, 28/12 | [0f80aa1](https://github.com/duy-hcmute/cspm-prowler/commit/0f80aa1), [997f283](https://github.com/duy-hcmute/cspm-prowler/commit/997f283), [0edd255](https://github.com/duy-hcmute/cspm-prowler/commit/0edd255), [f95f993](https://github.com/duy-hcmute/cspm-prowler/commit/f95f993), [21d7975](https://github.com/duy-hcmute/cspm-prowler/commit/21d7975) |

## 4. Kết quả thực hiện

### 4.1. Tổng kết theo yêu cầu đề tài

| Yêu cầu đề tài | Kết quả |
| --- | --- |
| Chạy Prowler trên CloudShell/EC2 | Cả hai: CloudShell (5.54.0) và EC2 runner (5.55.0, LabRole) |
| Báo cáo HTML lưu trên S3 | Bucket `prowler-reports-<Account ID>`, có versioning |
| Phân loại ≥ 20 lỗi | 24 lỗi: 14 Sửa được, 4 Learner Lab chặn, 6 Chấp nhận rủi ro ([chi tiết](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week2/README.md)) |
| Khắc phục ≥ 10 lỗi | 14 lỗi đã sửa, có ảnh FAIL trước và PASS sau; riêng lỗi 17 còn 1 bucket FAIL ([chi tiết](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week3/chi-tiet-tuan-3.md)) |
| So sánh với Security Hub | Mục 4.3 |
| Ghi nhận lỗi do giới hạn Learner Lab | Mục 4.4 |

![Sơ đồ kiến trúc](https://raw.githubusercontent.com/duy-hcmute/cspm-prowler/main/docs/architecture/architecture.png)

### 4.2. Kết quả quét và điểm bảo mật

Số đo cuối lấy trước khi dọn tài nguyên.

| Chỉ số | Chính tuần 2 | Chính tuần 3 | Chính 26/12 | Phụ tuần 2 | Phụ tuần 3 | Phụ 25/12 |
| --- | --- | --- | --- | --- | --- | --- |
| PASS / FAIL / MANUAL | 281 / 140 / 30 | 299 / 129 / 30 | 299 / 129 / 30 | 236 / 136 / 30 | 240 / 123 / 30 | 240 / 123 / 30 |
| FAIL Critical / High / Medium / Low | 2 / 35 / 65 / 38 | 0 / 27 / 64 / 38 | 0 / 27 / 64 / 38 | 1 / 35 / 63 / 37 | 1 / 33 / 53 / 36 | 1 / 33 / 53 / 36 |
| Security Hub CSPM | 81% | 83% | 83% | 82% | 82% | 83% |
| FSBP | 88% | 89% | 89% | 88% | 88% | 89% |

- Tài khoản chính không có FAIL mới và không có FAIL nào hết so với tuần 3 ([so sánh](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/duy-338057626643/so-sanh-tuan3-tuan4.txt)).
- CIS 5.0.0 trên tài khoản chính: Security Hub 42% (tuần 2) → 45%. Prowler: 5 → 11 yêu cầu PASS, 32 → 29 FAIL. Tổng số yêu cầu tăng từ 39 lên 42 vì 3 yêu cầu 3.2, 3.4, 3.5 chỉ được kiểm tra khi có CloudTrail trail.
- Điểm lấy trên console ([tài khoản chính](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/duy-338057626643/d_t4_diem_console.png)). Điểm tài khoản chính do Security Hub tính khoảng 20 giờ trước lúc chụp (08:05 ngày 26/12).

### 4.3. So sánh Prowler với Security Hub CSPM

Tính theo control FSBP đang FAIL:

| Tài khoản | Cả hai | Chỉ Prowler | Chỉ Security Hub | Check Prowler FAIL ngoài FSBP |
| --- | --- | --- | --- | --- |
| Chính (26/12) | 13 | 9 | 20 | 47 |
| Phụ (25/12) | 11 | 11 | 22 | 49 |

- Hai công cụ bổ sung cho nhau: trên tài khoản chính, Security Hub báo thêm nhóm Inspector, Macie, SSM; Prowler báo thêm nhiều check ngoài FSBP. "Chỉ một bên" chưa có nghĩa bên kia bỏ sót, vì điều kiện và thời điểm đánh giá có thể khác nhau.
- **Đính chính tuần 2:** số 14 / 12 / 44 đã báo cáo có lẫn finding CIS bên Security Hub. Tính lại đúng phạm vi FSBP là 13 / 13 / 21. Khang phát hiện lỗi này ngày 25/12, script đã sửa ngày 26/12.
- Số 11 / 11 / 22 do Khang lọc riêng theo FSBP. File [compare.csv của tài khoản phụ](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/khang-967702631932/compare.csv) là bản gốc trước khi sửa script, nên vẫn ghi 13 / 9 / 45.

### 4.4. Các lỗi được giữ lại và lý do

**Lỗi 17, 1 FAIL ở `cspm-archive-967702631932`:** đây là bucket nhận access log của ba bucket khác. Ghi log về chính nó có thể sinh log liên tục; thêm một bucket nhận log nữa thì bucket cuối cùng lại FAIL. Bucket đã có versioning, mã hóa AES256 và chặn HTTP, nhưng các biện pháp này không thay thế được nhật ký truy cập. Nhóm chấp nhận rủi ro trong phạm vi Learner Lab.

**9 FAIL mới ở tài khoản chính**, đều do tài nguyên tạo ra khi sửa lỗi tuần 3 ([bản đầy đủ](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/duy-338057626643/chap-nhan-rui-ro.md)):

| Tài nguyên | FAIL | Lý do Chấp nhận rủi ro |
| --- | --- | --- |
| cspm-trail | MFA delete cho bucket log | Chỉ bật được bằng root, Learner Lab không cho dùng root |
| cspm-trail | Gửi log sang CloudWatch Logs | Cần IAM role, lab chặn tạo role; thêm phí lưu log |
| cspm-trail | CloudTrail Insights | Tính phí theo số sự kiện |
| cspm-trail | Mã hóa bằng KMS | Khóa KMS riêng tính phí theo tháng; log đã mã hóa SSE-S3 |
| cspm-trail | Access logging cho bucket log | Cùng nguyên nhân với lỗi 17 |
| 2 volume mã hóa mới | AWS Backup (2 FAIL) | Tốn phí; volume chỉ chứa dữ liệu thử |
| 2 volume mã hóa mới | Chưa có snapshot (2 FAIL) | Tốn phí lưu trữ; volume chỉ chứa dữ liệu thử |

Trail và hai volume này đã được xóa ngày 27/12.

**Lỗi do giới hạn Learner Lab:** `UpdateAccountPasswordPolicy` và `CreateRole` đều trả AccessDenied khi chạy thật ở tuần 3 ([log](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week3/duy-338057626643/logs/lab-accessdenied.txt)).

### 4.5. Thử nghiệm Phase 2: quét theo lịch

Chạy thật trên runner ngày 26/12, chi tiết ở [phase-2.md](https://github.com/duy-hcmute/cspm-prowler/blob/main/docs/phase-2.md):

- **Phát hiện lỗi mới:** tạo một volume thử, timer tự quét trong 87 giây, FAIL tăng 129 → 131 và email báo 2 FAIL mới. Từ lúc tạo lỗi đến lúc nhận email khoảng 8,5 phút vì lần thử được hẹn sớm; với lịch mỗi ngày, tối đa khoảng 24 giờ.
- **Quét bù:** máy tắt đúng giờ hẹn 09:29, bật lại lúc 09:32:22 thì timer chạy sau 2 giây. Không có FAIL mới nên không gửi email.
- **Chưa kiểm chứng:** End Lab/Start Lab thật, EventBridge Scheduler với LabRole, chạy ổn định nhiều ngày.

### 4.6. Chi phí và tối ưu

Tài khoản chính, 01–27/12/2026 giờ UTC, Cost Explorer, chưa trừ credit ([ảnh](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/duy-338057626643/d_t4_chiphi_sau_don.png)):

| Dịch vụ | USD |
| --- | --- |
| CloudWatch | 1,45 |
| AWS Config | 1,24 |
| EC2 - Other | 1,19 |
| EC2 Compute | 1,04 |
| VPC | 0,23 |
| S3 | 0,06 |
| Dịch vụ khác và làm tròn | 0,04 |
| **Tổng** | **5,25** |

Tổng bằng khoảng 10,5% ngân sách 50 USD của lab. Tài khoản phụ: 3,08 USD, 01–28/12 giờ UTC, cùng cách tính nhưng dài hơn một ngày, số tạm tính vì ngày 28/12 chưa kết thúc khi đo ([minh chứng](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/khang-967702631932/tat-va-chi-phi-28-12.md)).

Cách giữ chi phí thấp: dừng runner sau khi quét, xóa version cũ sau 30 ngày bằng lifecycle, dọn tài nguyên và dừng Config khi đủ số liệu.

### 4.7. Dọn tài nguyên

Tài khoản chính:

- **27/12:** xóa 2 máy EC2, 2 Security Group, bucket thử, bucket lưu trữ và stack `cspm-foundation` bằng `tuan4.sh don`. Script bỏ qua volume và trail, nhóm phát hiện khi liệt kê lại nên xóa 3 volume và `cspm-trail` bằng lệnh tay lúc 23:08.
- **28/12:** tắt Security Hub CSPM và dừng AWS Config ([ảnh](https://github.com/duy-hcmute/cspm-prowler/blob/main/evidence/week4/duy-338057626643/d_t4_tat.png)).
- **Còn giữ:** `prowler-reports-338057626643` đến sau hội đồng 12/01/2027, và `config-bucket-338057626643` của AWS Config.

Tài khoản phụ: dọn ngày 28/12 (EC2, EBS, Security Group, Flow Logs, bucket thử, bucket nhận log, stack `cspm-foundation`), còn `prowler-reports-967702631932` và `config-bucket-967702631932`. Tối 28/12 tắt Security Hub CSPM và dừng AWS Config ([log dọn](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/khang-967702631932/logs/don.txt), [log tắt](https://github.com/duy-hcmute/cspm-prowler/blob/main/reports/week4/khang-967702631932/logs/tat.txt)).

### 4.8. Vấn đề gặp phải

| Vấn đề | Cách xử lý |
| --- | --- |
| So sánh FSBP lẫn finding của chuẩn CIS | Lọc theo `AssociatedStandards` trong `compare.py`, tính lại số tuần 2 |
| `kiemthu` báo nhầm chưa bật tích hợp Prowler | Sửa chuỗi tìm thành `product-subscription/prowler/prowler` |
| Dọn lần 1 (26/12) không xóa được gì vì phiên lab đã hết | Giữ log lần 1, mở lại lab và dọn lại ngày 27/12 |
| Console Tag Editor bị lab chặn | Liệt kê tag bằng lệnh `resourcegroupstaggingapi` |

## 5. Số giờ từng thành viên

| Họ và tên | MSSV | Công việc chính | Giờ |
| --- | --- | --- | --- |
| Lê Quang Duy | 24110181 | Chuẩn bị, tìm hiểu (2 giờ 30 phút); quét cuối, kiểm thử, chi phí, thử nghiệm Phase 2, dọn tài nguyên (5 giờ 15 phút); sửa Phase 2, viết báo cáo, đẩy GitHub, nộp (4 giờ) | 11 giờ 45 phút |
| Bùi Sĩ Khang | 24110238 | Quét cuối, so sánh, kiểm thử, đo lại điểm, video demo | 8 giờ 10 phút |

Chi tiết: [worklog tuần 4](https://github.com/duy-hcmute/cspm-prowler/blob/main/docs/worklogs/week-04/worklog.md).

## 6. Khai báo sử dụng AI

- **Công cụ:** Duy dùng Claude (Anthropic) và ChatGPT (OpenAI), đều bản miễn phí. Khang dùng ChatGPT.
- **AI hỗ trợ Duy:** bản đầu của kế hoạch tuần, checklist và `tuan4.sh`; viết bản sửa `compare.py`, `tuan4.sh`; viết `lich-quet.sh`; soạn đề xuất Phase 2, lý do Chấp nhận rủi ro, worklog và báo cáo này; hướng dẫn từng bước chạy và dọn; ChatGPT hỏi đáp, giải thích khái niệm chung.
- **AI hỗ trợ Khang:** xây dựng lộ trình và khung cho từng nhiệm vụ, tạo các đoạn mã CloudShell, sườn kịch bản và cách phân cảnh video demo.
- **Nhóm tự làm:** Duy chạy mọi lệnh trên AWS Learner Lab thật của tài khoản chính, tự chụp ảnh, tự xác nhận từng bước dọn, tự đẩy file lên GitHub. Khang kiểm tra kết quả sau khi chạy đoạn mã, thu thập minh chứng và xây dựng video demo.

Chi tiết: [AI-USAGE.md](https://github.com/duy-hcmute/cspm-prowler/blob/main/AI-USAGE.md).

## 7. Kế hoạch tiếp theo

- **04/01/2027:** báo cáo phản biện, chuẩn bị slide và câu trả lời.
- **12/01/2027:** báo cáo hội đồng, sau đó xóa bucket báo cáo của hai tài khoản.
- **Phase 2:** quét theo lịch và theo dõi xu hướng. **Phase 3:** tự sửa lỗi sau khi có người duyệt. **Nghiên cứu:** so độ bao phủ các công cụ CSPM.
