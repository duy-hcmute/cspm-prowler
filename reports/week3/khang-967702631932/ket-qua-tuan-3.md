# Đánh giá CSPM trên AWS · Tuần 3

**Bùi Sĩ Khang · 24110238** · AWS Academy Learner Lab · `967702631932` · `us-east-1` · 20/12/2026

Sáu kiểm tra được giao giảm từ **13 xuống 1 FAIL** trên 15 kết quả. Toàn tài khoản giảm từ **136 xuống 123 FAIL (9,56%)**. Security Hub đã nhận 123 finding và lưu trữ 13 finding cũ. Insight sau đồng bộ khớp với Prowler ở từng mức độ.

## 1. Sáu kiểm tra được giao

| Lỗi | Kiểm tra | FAIL trước | FAIL sau | PASS sau |
|---|---|---:|---:|---:|
| 14 | Mặc định yêu cầu IMDSv2 ở cấp tài khoản trong region | 1 | 0 | 1 |
| 6 | S3 Block Public Access cấp tài khoản | 1 | 0 | 1 |
| 7 | S3 Versioning | 3 | 0 | 4 |
| 8 | S3 từ chối HTTP | 3 | 0 | 4 |
| 17 | S3 Server Access Logging | 4 | 1 | 3 |
| 9 | VPC Flow Logs | 1 | 0 | 1 |
| **Tổng** | | **13** | **1** | **14** |

[Diễn biến tại mốc quay demo](demo-14-6.md) · [Nhật ký đến mốc demo](worklog-demo.csv)

- **Lỗi 17.** Ba bucket `config-bucket`, `cspm-test` và `prowler-reports` có hậu tố tài khoản gửi nhật ký về `cspm-archive-967702631932` theo từng thư mục trong `s3-access-logs/`. Bucket đích vẫn FAIL. Không cấu hình ghi log vào chính nó để tránh tạo thêm log lặp. Đã xác nhận cấu hình nguồn, chưa xác nhận tệp access log được giao.
- **Lỗi 9.** Lần đầu script báo xong nhưng EC2 trả về danh sách trống. Sau khi kiểm tra và thử lại, `fl-0eef744814739d09d` trên `vpc-01ca392697af5501b` có trạng thái ACTIVE, giao log SUCCESS. Đã thấy tệp .log.gz trong `flowlogs/` của bucket báo cáo. Chính sách DenyHTTP vẫn còn.
- **Phạm vi.** Mười hai FAIL biến mất trong sáu kiểm tra. Mục thứ 13 hết FAIL khi so sánh toàn tài khoản là `s3_bucket_lifecycle_enabled` của bucket báo cáo.

## 2. Đối chiếu Prowler và Security Hub CSPM

| Mức độ | Baseline tuần 2 | Sau sửa | Giảm | Insight sau đồng bộ |
|---|---:|---:|---:|---:|
| Critical | 1 | 1 | 0 | 1 |
| High | 35 | 33 | 2 | 33 |
| Medium | 63 | 53 | 10 | 53 |
| Low | 37 | 36 | 1 | 36 |
| **Tổng** | **136** | **123** | **13** | **123** |

| Lần quét | PASS | FAIL | MANUAL | Tổng |
|---|---:|---:|---:|---:|
| Baseline 15/12 | 236 | 136 | 30 | 402 |
| Trước nhập Security Hub 20/12 | 236 | 136 | 30 | 402 |
| Sau sửa 20/12 | 240 | 123 | 30 | 393 |

Số kết quả giảm 9, nên mức giảm FAIL không đồng nghĩa có thêm 13 PASS. Bản CSV sau sửa lúc 22:14:49 giờ Việt Nam khớp với bản quét nhập Security Hub lúc 22:16:23 ở cả 393 bản ghi theo check, tài nguyên, trạng thái và mức độ. Quy tắc EventBridge `cspm-high-findings` đã trở về ENABLED.

**Lưu ý CloudWatch.** Một tệp CSV được ghi nối hai lần quét, tạo điểm cộng dồn 2 Critical, 66 High, 107 Medium và 72 Low. Đã lưu bản gốc riêng, tách 393 kết quả mới nhất và cập nhật CSV trên S3. Khi đọc biểu đồ, loại điểm cộng dồn này. Số cuối đúng theo lần quét độc lập là 1, 33, 53, 36.

**Điểm Console tại lúc kiểm tra.** Security Hub 82%, FSBP 88%, CIS v1.2.0 13%. Chưa ghi nhận tăng điểm. CIS v5.0.0 thuộc tài khoản chính của Duy. [Kết quả kiểm tra lại ngày 21/12](#6-điểm-security-hub-ngày-21122026).

## 3. Quyền Learner Lab

Không tìm thấy chính sách mật khẩu tùy chỉnh và role `cspm-support-role`. IAM Policy Simulator cho role voclabs trả về `implicitDeny` đối với `iam:UpdateAccountPasswordPolicy` và `iam:CreateRole`. Đây là kết quả mô phỏng. Chưa chạy hai lệnh thay đổi IAM nên không có bằng chứng AccessDenied khi ghi thật.

## 4. Nhật ký bổ sung ngày 20/12 (giờ Việt Nam)

| Giờ ghi nhận | Bước | Phút do script ghi |
|---|---|---:|
| 22:10 | sua-17 | 1 |
| 22:10 | sua-9 | 1 |
| 22:11 | scan-sau, VPC vẫn FAIL | 1 |
| 22:13 | full, trước khi xác minh lại VPC | 2 |
| 22:14 | scan-sau, VPC PASS | 1 |
| 22:16 | full | 2 |
| 22:18 | sh-sau | 2 |
| 22:18 | diem | 1 |

Thời lượng script đã làm tròn, không đại diện cho số giờ làm việc cá nhân. Gói dữ liệu gốc trên AWS là `tuan3/24110238/final.zip` trong bucket báo cáo. SHA-256 của ZIP đã kiểm tra bằng unzip là `6569faf19518c0f2c10fa43e2c5a592d0087958f83213fc79fc987a37cd73236`.

## 5. Minh chứng
- [Video demo mục 14 (IMDSv2) và 6 (S3 Block Public Access)](https://drive.google.com/file/d/1jNMSXx2oNGB1ASluG-FMC0TWqsOy9Wf1/view?usp=sharing)
### Trước khi sửa

**Điểm trước sửa**

![k_t3_summary_demo](https://github.com/user-attachments/assets/850d7631-1a32-4516-afe3-8a16687b7478)

**Các tiêu chuẩn bảo mật**

![k_t3_standards_demo](https://github.com/user-attachments/assets/422550a7-29d8-404a-9250-1b4c25b8e017)

**Insight ban đầu**

![k_t3_insight_136](https://github.com/user-attachments/assets/00e2a7ad-8009-441c-9430-7262a5500b4b)

**Dashboard và cảnh báo ban đầu**

![k_t3_dashboard_136](https://github.com/user-attachments/assets/9f305f69-1ca8-43f2-abdb-d724177a021f)

### Versioning và HTTPS

**7 và 8 trước sửa**

![k_t3_78_truoc](https://github.com/user-attachments/assets/1c2f189e-2e1b-4da6-af05-f5ab9da00df8)

**Bật Versioning**

![k_t3_loi7_lenh_sua](https://github.com/user-attachments/assets/ea0309ee-2752-407d-a0f8-cbd22c5c6cd9)

**Bắt buộc HTTPS**

![k_t3_loi8_lenh_sua](https://github.com/user-attachments/assets/04139c23-83c2-4ad8-9f6b-740bc0661207)

**Xác minh cấu hình AWS**

![k_t3_78_aws](https://github.com/user-attachments/assets/0e6f6771-8063-4714-b29b-cd7df9b60368)

**7 và 8 sau sửa**

![k_t3_78_sau](https://github.com/user-attachments/assets/52940a9e-e2f3-4260-b5bc-ddd0646eaa49)

### IMDSv2 và Block Public Access

**14 và 6 trước sửa**

![k_t3_14_6_truoc](https://github.com/user-attachments/assets/4c5bcc5d-bd1b-4e90-a3c7-f5859a3a2303)

**Cấu hình IMDSv2**

![k_t3_loi14_lenh_sua](https://github.com/user-attachments/assets/3e198e94-7783-4294-a909-ac974d10d8e6)

**Chặn truy cập công khai S3**

![k_t3_loi6_lenh_sua](https://github.com/user-attachments/assets/278e322b-71dd-4018-99df-dda7a16a0c87)

**14 và 6 sau sửa**

![k_t3_14_6_sau](https://github.com/user-attachments/assets/f51c8d31-6fa4-4ce1-8ed5-953828182511)

**Bảng tại thời điểm quay demo**

![k_t3_bang_14_6](https://github.com/user-attachments/assets/39b3a50d-1fb1-410d-b6ef-62b1277bffd2)

### S3 Access Logging và VPC Flow Logs

**17 và 9 trước sửa, đọc từ CSV gốc**

![k_t3_loi17_9_truoc](https://github.com/user-attachments/assets/3402faf0-2c15-4b85-b819-0bc285bbe68a)

**Đích nhận log S3**

![k_t3_loi17_lenh_sua](https://github.com/user-attachments/assets/67a9a6a6-3c9a-469d-a7eb-223c294affc0)

**Lệnh lần đầu, chưa có mã Flow Log**

![k_t3_loi9_lenh_sua](https://github.com/user-attachments/assets/2a8eccc2-5049-423f-90f7-a56fb641880e)

**Flow Logs ACTIVE sau khi thử lại**

![k_t3_loi9_active](https://github.com/user-attachments/assets/5f93629c-b955-4cff-8b57-42e15b9cf6f3)

**17 và 9 sau sửa**

![k_t3_loi17_9_sau](https://github.com/user-attachments/assets/af7ccba6-eb7c-48ea-a028-f722eed0bcd8)

**Bảng sáu mục sau cùng**

![k_t3_bang_cuoi](https://github.com/user-attachments/assets/6659c65e-ff1a-426d-9973-8de324a15239)

### Đối chiếu sau sửa

**Kết quả quét toàn tài khoản theo từng mốc**

![k_t3_full_cuoi](https://github.com/user-attachments/assets/93752783-4802-4df6-8b1d-24c6231b3ba1)

**Nhập và lưu trữ finding, trạng thái rule**

![k_t3_securityhub_final](https://github.com/user-attachments/assets/a47b5812-d9cf-47dd-a6ce-c87198bbec56)

**Insight sau khi đồng bộ**

![k_t3_insight_final](https://github.com/user-attachments/assets/b89c855d-5e6d-4144-959c-fa4486d0f4d8)

**Dashboard sau khi nhập finding, có điểm cộng dồn cần loại**

![k_t3_cloudwatch_final](https://github.com/user-attachments/assets/4682c214-9316-4afc-8798-564763cdeaf0)

**Điểm sau sửa tại lúc kiểm tra**

![k_t3_summary_final](https://github.com/user-attachments/assets/7c10b831-a491-41f8-9866-c4f07a6aca9e)

**Mô phỏng quyền IAM và danh sách hết FAIL**

![k_t3_iam_readonly](https://github.com/user-attachments/assets/50f795d7-f485-4684-b11a-cd65588c9bbe)

**Giao log VPC, tệp ZIP và trạng thái cảnh báo**

![k_t3_s3_cuoi](https://github.com/user-attachments/assets/26d090d8-bd11-430b-8c97-c9e4af660c36)

## 6. Điểm Security Hub ngày 21/12/2026

Trên tài khoản `967702631932` tại `us-east-1`, điểm hiển thị ngày 21/12 giữ nguyên so với tối 20/12.

| Chỉ số | 20/12 | 21/12 | Passed 21/12 | Failed 21/12 |
|---|---:|---:|---:|---:|
| Security Hub CSPM | 82% | 82% | 323 | 61 |
| AWS Foundational Security Best Practices v1.0.0 | 88% | 88% | 322 | 36 |
| CIS AWS Foundations Benchmark v1.2.0 | 13% | 13% | 5 | 30 |

Cả hai tiêu chuẩn hiển thị “Updated 19 hours ago”. Ngày 21/12 là ngày kiểm tra trên Console. Chưa xác nhận AWS đã tính lại điểm sau lần sửa cuối. Prowler ghi nhận giảm 13 finding FAIL, trong khi điểm Security Hub phản ánh kết quả đánh giá các control.

![k_t3_2112_Summary](https://github.com/user-attachments/assets/c77dd962-5315-49f1-bbfb-2b456ebdfb11)

![k_t3_2112_FSBP](https://github.com/user-attachments/assets/8853bd39-976d-410b-aa3f-e46f293a4224)

![k_t3_2112_CIS](https://github.com/user-attachments/assets/ff66a319-1759-4ac1-9835-dcd464ec7436)
