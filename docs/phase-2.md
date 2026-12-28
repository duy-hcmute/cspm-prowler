# Đề xuất Phase 2: quét theo lịch và theo dõi xu hướng

Người viết: Lê Quang Duy (24110181), góp ý: Bùi Sĩ Khang (24110238). Phần quét theo lịch, quét bù và cảnh báo đã chạy thử hai lần trên Learner Lab ngày 26/12/2026 (mục 4). Các phần còn lại là đề xuất.

## 1. Mục tiêu

Chuyển từ quét tay sang quét theo lịch, lưu lịch sử từng lần quét, vẽ xu hướng và báo email khi có FAIL mới.

## 2. Vì sao cần

Phase 1 có ba mốc quét toàn bộ trên tài khoản chính, đều do người chạy lệnh:

| Ngày (giờ VN) | FAIL | Critical / High / Medium / Low |
| --- | --- | --- |
| 12/12/2026 | 140 | 2 / 35 / 65 / 38 |
| 17/12/2026 | 129 | 0 / 27 / 64 / 38 |
| 26/12/2026 | 129 | 0 / 27 / 64 / 38 |

Các mốc cách nhau 5 và 9 ngày. Lỗi xuất hiện rồi hết giữa hai mốc thì Prowler không ghi lại được. Tổng số cũng chưa nói đủ: từ 12/12 đến 17/12 có 20 FAIL hết nhưng 9 FAIL mới xuất hiện, nên phải so từng lỗi.

## 3. Cách làm

| Phần | Dùng lại từ Phase 1 | Việc cần thêm |
| --- | --- | --- |
| Quét theo lịch (đã thử) | `launch-runner.sh`, `run-scan.sh` | `lich-quet.sh`: systemd timer trên runner, 08:00 mỗi ngày. Lỡ giờ vì máy tắt thì quét bù khi máy bật lại (`Persistent=true`, đã thử) |
| Lưu lịch sử (đã thử) | Bucket báo cáo có versioning | Mỗi lần quét nằm ở một thư mục S3 riêng, ví dụ `lich-20261226-090740/`, kèm một dòng trong `lich-su.csv` |
| Xu hướng (đề xuất) | `publish-metrics.sh`, dashboard `CSPM-Prowler` | Đổi chu kỳ biểu đồ từ 1 phút sang 1 ngày, thêm đường tổng FAIL |
| Cảnh báo (đã thử) | `summarize.py`, SNS `cspm-alerts` | So với lần quét trước, chỉ gửi email khi có FAIL mới |

Ngày 27/12/2026 nhóm đã dọn tài nguyên trên tài khoản chính, gồm runner, dashboard và SNS. Phase 2 dựng lại bằng `launch-runner.sh` và `iac/cspm-foundation.yaml`, sau đó xác nhận lại email SNS.

Chọn systemd timer vì Amazon Linux 2023 không cài sẵn cron [1] và cách này không cần thêm IAM role. EventBridge Scheduler có thể tự bật runner, nhưng cần một role mà dịch vụ này được phép dùng [2]. Learner Lab chặn tạo role, nên phải thử xem LabRole có dùng được không.

## 4. Kết quả thử ngày 26/12/2026

### Lần 1: phát hiện lỗi mới và gửi email

Nhóm tạo một ổ EBS trống 1 GB làm lỗi thử, rồi để timer tự chạy, không gõ lệnh quét.

| Giờ VN | Sự kiện |
| --- | --- |
| 09:00:45 | Tạo ổ thử `vol-09fbf06f1525f75d7` |
| 09:05:39 | Cài timer, hẹn thêm một lần chạy thử sau 2 phút |
| 09:07:39 | Timer tự kích hoạt lần quét |
| 09:09:09 | Quét xong, script ghi 87 giây, `Result=success` |
| 09:09 | Nhận email `[CSPM] 2 FAIL moi - lich-20261226-090740` |

FAIL tăng từ 129 lên 131. Hai FAIL mới đều trên ổ thử: `ec2_ebs_volume_protected_by_backup_plan` và `ec2_ebs_volume_snapshots_exists`. Email gửi được, nên LabRole có quyền gửi vào SNS `cspm-alerts`.

Từ lúc tạo lỗi đến lúc nhận email khoảng 8,5 phút, vì lần thử được hẹn chạy sớm. Với lịch mỗi ngày một lần, lỗi có thể chờ tối đa khoảng 24 giờ, và lâu hơn nếu lab không mở. Đây mới là một lần đo nên chưa phải số trung bình.

Ảnh: [cài timer](../evidence/week4/duy-338057626643/d_t4_lich_cai.png), [trạng thái](../evidence/week4/duy-338057626643/d_t4_lich_trangthai.png), [email](../evidence/week4/duy-338057626643/d_t4_lich_email.png).

### Lần 2: quét bù khi máy tắt đúng giờ hẹn

Nhóm dời giờ hẹn sang 09:29:00, tắt runner trước giờ đó rồi bật lại sau giờ đó.

| Giờ VN | Sự kiện |
| --- | --- |
| Khoảng 09:21 | Ra lệnh tắt runner, xác nhận đã tắt lúc 09:23:14 |
| 09:29:00 | Giờ hẹn, máy đang tắt nên không quét được |
| 09:32:22 | Máy khởi động lại |
| 09:32:24 | Timer tự kích hoạt quét bù, 2 giây sau khi máy khởi động |
| 09:34:01 | Quét xong, script ghi 91 giây, `Result=success` |

Kết quả vẫn là 131 FAIL, không có FAIL mới so với lần 1, nên không gửi email, đúng như thiết kế.

Lần này tắt và bật máy bằng lệnh EC2 stop/start để giả lập lab hết phiên, chưa thử bằng End Lab/Start Lab thật.

Ảnh: [dời giờ hẹn](../evidence/week4/d_t4_lich_doi_gio.png), [kết quả quét bù](../evidence/week4/d_t4_lich_quet_bu.png).

## 5. Giới hạn Learner Lab và điều cần kiểm chứng

- Chỉ dùng us-east-1/us-west-2, LabRole/LabInstanceProfile, ngân sách 50 USD.
- EC2 dừng khi hết phiên lab, nên lịch chỉ chạy khi lab đang mở. Lần quét bị lỡ được chạy bù khi máy bật lại. Lịch thật sự liên tục cần tài khoản AWS ngoài lab.
- **Chưa kiểm chứng:** quét bù qua End Lab/Start Lab thật; LabRole dùng được với EventBridge Scheduler; lịch chạy ổn định qua nhiều ngày.

## 6. Cách đo

| Chỉ số | Cách lấy | Mốc hiện có |
| --- | --- | --- |
| Số FAIL theo mức độ | Metric `CSPM/Prowler` mỗi lần quét | 129 ở lần quét cuối Phase 1 (26/12/2026) |
| Tỷ lệ ngày có quét | Số ngày có lần quét / số ngày có mở lab | Chưa đủ ngày để tính |
| Thời gian phát hiện | Tạo một lỗi thử, đo từ lúc tạo đến lúc nhận email | Khoảng 8,5 phút trong lần thử 26/12, lịch mỗi ngày tối đa khoảng 24 giờ |
| Thời gian mỗi lần quét | Cột Giây trong `lich-su.csv` | 87 và 91 giây trong hai lần thử 26/12, gồm quét, tải lên S3 và so sánh |
| Chi phí | Cost Explorer, bỏ credit, so trước và sau khi có lịch | 5,25 USD trên tài khoản chính, 01–27/12/2026 |

Trong 5,25 USD, ba khoản lớn nhất là CloudWatch 1,45, AWS Config 1,24 và EC2 - Other 1,19 USD. Để giữ chi phí thấp, Phase 2 nên thêm hai việc: runner tự dừng sau khi quét và lifecycle xóa báo cáo cũ.

## 7. Hướng tiếp theo

**Phase 3, tự sửa lỗi có người duyệt:** với các lỗi `remediate.sh` đã xử lý được, hệ thống gửi đề nghị sửa, người phụ trách duyệt thì mới chạy, sau đó quét lại để xác nhận.

**Nghiên cứu, so độ bao phủ các công cụ CSPM:** câu hỏi là Prowler và Security Hub CSPM bỏ sót những control nào của nhau. Số liệu ban đầu, tính theo control FSBP có FAIL:

| Tài khoản | Cả hai | Chỉ Prowler | Chỉ Security Hub |
| --- | --- | --- | --- |
| Chính (26/12/2026) | 13 | 9 | 20 |
| Phụ (25/12/2026) | 11 | 11 | 22 |

"Chỉ một bên" chưa có nghĩa bên kia bỏ sót, vì hai công cụ có thể khác điều kiện và thời điểm đánh giá. Bước tiếp theo là xem từng control lệch, rồi thêm ScoutSuite để so ba công cụ trên cùng bộ lỗi thử.

## Nguồn

Số liệu: `reports/week4/duy-338057626643/`, `reports/week4/khang-967702631932/` và lịch sử quét của `lich-quet.sh`.

1. [Amazon Linux 2023: systemd timer thay cron](https://docs.aws.amazon.com/linux/al2023/ug/cron.html)
2. [Thiết lập EventBridge Scheduler](https://docs.aws.amazon.com/scheduler/latest/UserGuide/setting-up.html)
