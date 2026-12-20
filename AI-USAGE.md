# Khai báo sử dụng AI

| Tuần | Công cụ | Phần AI hỗ trợ | Phần nhóm tự làm và kiểm chứng |
| --- | --- | --- | --- |
| 1 | Claude (Anthropic), dùng bản chat miễn phí (Free) | Lập kế hoạch 4 tuần; gợi ý lệnh AWS CLI; viết bản đầu bộ script trong `scripts/` và template `iac/cspm-foundation.yaml`; vẽ bản đầu sơ đồ kiến trúc; tóm tắt tài liệu tìm hiểu; soạn bản nháp báo cáo và nội dung nộp trên website | Chạy mọi lệnh trên AWS Learner Lab thật; chụp ảnh minh chứng; đọc hiểu và sửa từng script trước khi chạy; đọc tài liệu gốc; họp nhóm; rà và chỉnh sửa sơ đồ, báo cáo |
| 1 | ChatGPT (OpenAI), bản miễn phí | Hỗ trợ hỏi đáp, tra cứu và giải thích khái niệm chung trong quá trình tìm hiểu | Tự đối chiếu với tài liệu gốc của AWS và Prowler trước khi dùng |
| 2 | Claude (Anthropic), bản chat miễn phí | Viết bản đầu script `tuan2.sh`; lập sơ đồ lộ trình tuần 2; gợi ý phân loại ban đầu cho danh sách lỗi; soạn khung báo cáo và README; ngày 12/12 Claude đẩy thử một số commit nháp (tác giả "Claude"), sau đó Duy xóa và tự đẩy lại bằng tài khoản của mình | Chạy mọi lệnh trên AWS Learner Lab thật trên tài khoản của mình; tự chụp ảnh; tự rà và quyết định từng dòng phân loại; tự commit bằng tài khoản riêng (duy-hcmute, TieuKhang06); kiểm tra số liệu và link |
| 2 | ChatGPT (OpenAI), bản miễn phí | Hỏi đáp, giải thích khái niệm chung | Tự đối chiếu với tài liệu gốc của AWS và Prowler |
| 3 | Claude (Anthropic), bản chat miễn phí | Lập lộ trình tuần 3; viết bản đầu `scripts/tuan3.sh` và sửa `scripts/remediate.sh` (thêm mục 17, tự tìm tài nguyên); gợi ý cách đưa findings Prowler vào Security Hub CSPM và dashboard CloudWatch; soạn khung báo cáo, worklog và nội dung dán website | Tự chạy remediate.sh, tuan3.sh, quét lại và gửi Security Hub trên tài khoản Learner Lab của mình; tự chụp ảnh FAIL trước/PASS sau và điểm console; tự quay video demo (Khang); đối chiếu số liệu, sửa script khi lỗi (grep lab, period dashboard); tự commit bằng tài khoản riêng |
| 3 | ChatGPT (OpenAI), bản miễn phí | Hỏi đáp, giải thích khái niệm chung (Security Hub CSPM, cách tính điểm, IMDSv2, S3 Block Public Access) | Tự đối chiếu với tài liệu gốc của AWS và Prowler |


Nhóm chỉ dùng hai công cụ AI dạng chat miễn phí là Claude và ChatGPT (không dùng gói trả phí, không dùng trợ lý tích hợp trong IDE). Các script và template do AI soạn bản đầu đều được nhóm chạy thử trên Learner Lab và sửa lại khi lỗi.

Cam kết: mọi tài nguyên đều được triển khai thật trên AWS Learner Lab; cả hai thành viên giải thích được từng dòng cấu hình và code.
