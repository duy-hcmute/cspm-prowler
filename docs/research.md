# Nghiên cứu các dịch vụ AWS trong đồ án Cloud Security Posture Assessment

**Môn học:** Cloud Computing – HK1 2026–2027  
**Đề tài:** Cloud Security Posture Assessment with Prowler/ScoutSuite  
**Nhóm:** Security & Compliance  
**Sinh viên:** Bùi Sĩ Khang (24110238), Lê Quang Duy (24110181)  
**Giảng viên hướng dẫn:** Huỳnh Xuân Phụng  
**Region thực hành:** US East (N. Virginia) – `us-east-1`  
**Phạm vi tài liệu:** Bản tổng hợp cuối cùng của phần tìm hiểu, phục vụ Phase 1 của đồ án 4 tuần. Đây là file research duy nhất của nhóm; phần II của báo cáo tuần 1 được tóm tắt từ file này.  
**Tài khoản thực hành:** tài khoản chính 338057626643 (Lê Quang Duy), tài khoản phụ 967702631932 (Bùi Sĩ Khang)

---

## 1. Mục tiêu

Mục tiêu của đồ án là đánh giá tư thế bảo mật (Cloud Security Posture) của tài khoản AWS bằng công cụ mã nguồn mở Prowler, phân tích các phát hiện bảo mật (findings), thực hiện khắc phục những cấu hình có thể sửa trong phạm vi quyền được cấp và so sánh kết quả với AWS Security Hub CSPM.

Trong phạm vi nghiên cứu này, tài liệu tập trung vào bốn nhóm dịch vụ AWS có liên quan trực tiếp đến quy trình trên:

- **AWS Security Hub CSPM:** đánh giá cấu hình tài nguyên theo các tiêu chuẩn và security controls, đồng thời tập hợp findings.
- **AWS Config:** ghi nhận trạng thái và lịch sử cấu hình tài nguyên, cung cấp dữ liệu cần thiết cho nhiều kiểm tra của Security Hub CSPM.
- **Amazon CloudWatch:** theo dõi log, số liệu và trạng thái vận hành của các lần quét Prowler.
- **Amazon EventBridge:** tiếp nhận và lọc sự kiện, chẳng hạn sự kiện finding mới từ Security Hub, sau đó kích hoạt hành động hoặc gửi thông báo.

Amazon S3 được sử dụng để lưu báo cáo và dữ liệu cần thiết của đồ án. Amazon SNS có thể được kết hợp với EventBridge hoặc CloudWatch để gửi cảnh báo qua email. Nội dung nghiên cứu phân biệt các thành phần đã được kiểm chứng bằng ảnh minh chứng (AWS Config, stack CloudFormation `cspm-foundation` gồm SNS, EventBridge, CloudWatch alarm và dashboard) với những phần còn chờ kết quả thực tế (findings của Security Hub, metric do script gửi lên, kết quả quét Prowler).

## 2. Security Hub CSPM

### 2.1. Khái niệm và mục đích sử dụng

AWS Security Hub Cloud Security Posture Management (Security Hub CSPM) là tên hiện nay của dịch vụ Security Hub trước đây. Dịch vụ đánh giá tình trạng bảo mật của tài nguyên AWS theo các tiêu chuẩn và security controls, tạo findings khi tài nguyên chưa đáp ứng yêu cầu và tập trung kết quả về một nơi. Từ ngày 02/12/2025, AWS đưa vào hoạt động chính thức dịch vụ **AWS Security Hub** mới: lớp hợp nhất tổng hợp và tương quan tín hiệu từ GuardDuty, Inspector và Security Hub CSPM để ưu tiên rủi ro, có attack path và phản hồi tự động. Đề tài chỉ dùng Security Hub CSPM. [19]

Một finding thường chứa thông tin về tài khoản, tài nguyên, control liên quan, trạng thái tuân thủ, mức độ nghiêm trọng và khuyến nghị xử lý. Nhờ đó, người vận hành có thể xác định tài nguyên nào cần được xem xét và ưu tiên khắc phục.

### 2.2. AWS Foundational Security Best Practices (FSBP) và Security Controls

AWS Foundational Security Best Practices (FSBP) là một security standard của AWS, tập hợp các khuyến nghị kiểm soát bảo mật cho những dịch vụ AWS phổ biến. Mỗi control tập trung vào một yêu cầu cụ thể, ví dụ kiểm tra cấu hình truy cập, mã hóa, ghi log hoặc thiết lập bảo vệ của tài nguyên.

Khi bật một standard, Security Hub CSPM kích hoạt các controls thuộc standard đó và bắt đầu thực hiện các security checks tương ứng. Kết quả kiểm tra được thể hiện qua findings. Một control có thể tạo ra nhiều findings nếu control đó đánh giá nhiều tài nguyên.

Trong đồ án, nhóm sử dụng FSBP và CIS AWS Foundations Benchmark để có cơ sở đánh giá cấu hình AWS theo các bộ tiêu chí đã được công bố. Cần ghi rõ phiên bản standard được bật tại tài khoản và Region thực nghiệm vì các phiên bản hoặc phạm vi control khác nhau có thể tạo ra kết quả khác nhau. [1][2]

### 2.3. Vai trò của Security Hub CSPM trong đồ án

Security Hub CSPM được dùng làm nguồn kết quả đánh giá độc lập để đối chiếu với Prowler. Prowler chạy từ CloudShell hoặc EC2 và xuất báo cáo riêng; Security Hub CSPM thực hiện các controls của AWS và cung cấp findings theo định dạng của dịch vụ.

Khi so sánh hai công cụ, nhóm cần đối chiếu theo:
- Tài khoản AWS và Region được quét.
- Tài nguyên được đánh giá.
- Control hoặc Check ID tương ứng.
- Thời điểm quét và phiên bản tiêu chuẩn.
- Trạng thái finding và mức độ nghiêm trọng.

Không nên chỉ so sánh tổng số PASS/FAIL, vì hai công cụ có thể khác nhau về phạm vi kiểm tra, cách đặt tên control, điều kiện đánh giá và thời điểm cập nhật kết quả. Một finding của Prowler cũng không tự động trở thành finding của Security Hub nếu chưa có bước tích hợp hoặc import phù hợp.

Trong kế hoạch triển khai của nhóm, script `securityhub-export.sh` được dùng để xuất findings của Security Hub phục vụ bước so sánh với báo cáo Prowler. Kết quả đối chiếu được tổng hợp thành `compare.csv`.

## 3. AWS Config

### 3.1. Ghi lại cấu hình tài nguyên

AWS Config là dịch vụ ghi nhận cấu hình của các tài nguyên AWS được chọn trong tài khoản và Region. Khi một tài nguyên được ghi nhận, AWS Config tạo Configuration Item mô tả trạng thái cấu hình của tài nguyên tại một thời điểm. Khi cấu hình thay đổi, dịch vụ có thể tạo Configuration Item mới để lưu lại trạng thái mới.

Các thành phần quan trọng gồm:

- **Configuration Recorder:** xác định tài nguyên hoặc loại tài nguyên được ghi nhận và chế độ ghi.
- **Configuration Item:** bản ghi cấu hình của một tài nguyên tại một thời điểm.
- **Configuration History:** tập hợp các Configuration Items thể hiện lịch sử thay đổi của tài nguyên.
- **Delivery Channel:** nơi AWS Config phân phối configuration history và configuration snapshot; trong triển khai thông thường có thể sử dụng Amazon S3.
- **Configuration Snapshot:** bản tổng hợp cấu hình của các tài nguyên đang được ghi nhận tại thời điểm tạo snapshot.
- **Config Rules:** quy tắc đánh giá tài nguyên có đáp ứng một điều kiện cấu hình hay không.

AWS Config hỗ trợ ghi nhận liên tục khi có thay đổi và ghi nhận định kỳ tùy cấu hình. Phạm vi tài nguyên được ghi cần phù hợp với các controls sẽ đánh giá, đồng thời phải được cân nhắc về chi phí. [3][4]

### 3.2. Vì sao cần AWS Config Recorder khi sử dụng Security Hub CSPM?

Nhiều security controls của Security Hub CSPM dựa trên dữ liệu cấu hình được AWS Config ghi nhận. Nếu loại tài nguyên mà một control cần kiểm tra không được ghi nhận, Security Hub có thể không có đủ dữ liệu để đánh giá chính xác control đó hoặc tạo finding như mong đợi.

Theo tài liệu AWS, Security Hub CSPM dùng các service-linked rule của AWS Config để chạy security check cho phần lớn control; phải bật AWS Config và ghi tài nguyên thì Security Hub CSPM mới tạo được phần lớn control finding. AWS không tính phí các Config rule chỉ do security standard kích hoạt, nhưng vẫn tính Configuration Item, kể cả trong thời gian dùng thử. Vì vậy cần kiểm tra trạng thái recorder và phạm vi resource recording thay vì chỉ dựa vào việc đã bật Security Hub CSPM. [1][2][5]

Trong quá trình thực hành, tài khoản phụ của Bùi Sĩ Khang có các kết quả đã ghi nhận:

**Trạng thái hiện tại của AWS Config (theo ảnh minh chứng trên Console):**
- Recorder đang bật: *Recording is on*.
- Phạm vi ghi: ghi nhận tất cả loại tài nguyên (*record all resource types*).
- Tần suất ghi: *Continuous* (ghi liên tục khi cấu hình thay đổi).
- Delivery Channel phân phối dữ liệu đến bucket S3 `config-bucket-967702631932`.

**Kết quả kiểm tra bằng AWS CLI:**
- Configuration Recorder `default` trả về `recording=true` và `lastStatus=SUCCESS`.
- Delivery Channel `default` trỏ đến bucket `config-bucket-967702631932`.
- Lệnh tạo Configuration Snapshot trả về Snapshot ID `71745027-0f30-47f7-a887-ef20388304a4`; trạng thái phân phối snapshot là `SUCCESS`.

**Trạng thái Security Hub CSPM:**
- *Trước khi bật AWS Config Recorder*, hai Security Standards FSBP và CIS tại tài khoản phụ trả về `INCOMPLETE` với lý do `NO_AVAILABLE_CONFIGURATION_RECORDER`. Đây là kết quả cũ, phản ánh đúng việc lúc đó tài khoản chưa có recorder hoạt động.
- *Sau khi bật recorder* (22:51 ngày 10/12/2026), trang Summary cho thấy cả FSBP v1.0.0 và CIS v1.2.0 đều 0 Passed, 0 Failed, điểm 0% và thông báo điểm đang được tạo; trong trang chuẩn, 366 control FSBP và 42 control CIS v1.2.0 đều ở trạng thái No data.

Báo cáo ghi nhận như sau: AWS Config Recorder và Snapshot trên tài khoản phụ đã được xác minh hoạt động; lỗi `NO_AVAILABLE_CONFIGURATION_RECORDER` thuộc giai đoạn trước khi bật Config. Ở tài khoản phụ chưa có số liệu Passed/Failed, nên chưa dùng tài khoản này để đối chiếu.

**Tài khoản chính 338057626643 (Lê Quang Duy, ngày 11/12/2026):** trang Summary của Security Hub CSPM cho điểm 84%, gồm 330 control Passed và 54 control Failed. Đây là nguồn số liệu Security Hub dùng để đối chiếu với Prowler. Lưu ý 54 Failed là số control, khác với số FAIL của Prowler (tính theo từng tài nguyên).

## 4. CloudWatch và EventBridge

### 4.1. Amazon CloudWatch – theo dõi số liệu và log

Amazon CloudWatch là dịch vụ giám sát tài nguyên và ứng dụng AWS. Trong đồ án, CloudWatch có thể được dùng để theo dõi quá trình chạy Prowler và tổng hợp tình trạng bảo mật qua các lần quét.

Các thành phần có thể sử dụng gồm:

- **Metrics:** số liệu định lượng theo thời gian. Nhóm có thể gửi các số liệu như số lần quét thành công/thất bại, thời gian quét và số findings theo từng mức độ Critical, High, Medium, Low.
- **CloudWatch Logs:** lưu nhật ký chạy script, lỗi thực thi và thông tin xử lý báo cáo.
- **CloudWatch Alarms:** theo dõi metric hoặc kết quả tổng hợp và chuyển sang trạng thái cảnh báo khi vượt ngưỡng đã đặt.
- **CloudWatch Dashboards:** hiển thị các metric và alarm trên cùng một giao diện để theo dõi trạng thái hệ thống.

Các metric riêng của đồ án không tự xuất hiện chỉ vì đã cài Prowler. Script tích hợp phải đọc kết quả CSV/JSON, tính toán số liệu và gửi chúng lên CloudWatch. Trong đồ án, `publish-metrics.sh` thực hiện phần gửi số liệu findings của Prowler lên namespace `CSPM/Prowler`. Stack CloudFormation `cspm-foundation` (trạng thái `CREATE_COMPLETE`) đã tạo:

- Alarm `cspm-high-findings`: theo dõi metric `MatchedEvents` (namespace `AWS/Events`) của EventBridge Rule `cspm-high-findings`; chuyển sang trạng thái ALARM khi có từ 1 sự kiện khớp trở lên trong 5 phút và gửi thông báo đến SNS Topic `cspm-alerts`.
- Dashboard `CSPM-Prowler`: gồm biểu đồ số FAIL của Prowler theo mức độ, biểu đồ số sự kiện HIGH/CRITICAL khớp rule và ô trạng thái alarm.

Lưu ý: alarm trong template theo dõi sự kiện của EventBridge, không theo dõi trực tiếp metric `CSPM/Prowler`. Biểu đồ số FAIL trên dashboard chỉ có dữ liệu sau khi `publish-metrics.sh` được chạy với báo cáo Prowler thật. [6][7]

### 4.2. Amazon EventBridge – tiếp nhận sự kiện và kích hoạt hành động

Amazon EventBridge là dịch vụ định tuyến sự kiện. EventBridge nhận sự kiện từ dịch vụ AWS hoặc ứng dụng, so khớp sự kiện với event pattern của Rule và chuyển sự kiện phù hợp đến target đã cấu hình.

Một trường hợp phù hợp với đồ án là theo dõi finding mới từ Security Hub CSPM. Security Hub gửi các sự kiện findings đến EventBridge với event source `aws.securityhub`. Nhóm có thể tạo Rule lọc theo loại sự kiện và thuộc tính của finding, chẳng hạn chỉ xử lý finding có mức độ HIGH hoặc CRITICAL. [8][9][10]

Luồng xử lý đã được triển khai qua stack `cspm-foundation`:

1. Security Hub CSPM tạo mới hoặc cập nhật finding.
2. EventBridge nhận sự kiện từ Security Hub.
3. Rule `cspm-high-findings` (trạng thái `ENABLED`) lọc sự kiện `Security Hub Findings - Imported` có severity HIGH hoặc CRITICAL, compliance `FAILED`, workflow `NEW` và record state `ACTIVE`.
4. Nếu sự kiện phù hợp, EventBridge chuyển đến target là SNS Topic `cspm-alerts` (topic policy cho phép `events.amazonaws.com` publish).
5. Amazon SNS Topic `cspm-alerts` gửi thông báo email đến người đăng ký.

Amazon SNS là dịch vụ thông báo theo mô hình publish/subscribe. Một topic có thể phân phối thông điệp đến các subscriber như email, HTTPS, SQS hoặc Lambda. Đối với email, người nhận cần xác nhận subscription trước khi nhận thông báo. [11][12]

Các thành phần SNS, EventBridge và CloudWatch không còn ở mức thiết kế: chúng đã được triển khai bằng template `iac/cspm-foundation.yaml` qua stack CloudFormation `cspm-foundation`, và ảnh minh chứng cho thấy stack ở trạng thái `CREATE_COMPLETE`. Theo template, stack tạo các tài nguyên sau:

| Tài nguyên | Loại | Ghi chú |
|---|---|---|
| `cspm-archive-<AccountId>` | S3 Bucket + Bucket Policy | Chặn public access, bật versioning, mã hóa AES256, xóa version cũ sau 30 ngày, từ chối truy cập không qua HTTPS. |
| `cspm-alerts` | SNS Topic + Topic Policy | Subscription email; topic policy cho phép EventBridge publish. |
| `cspm-high-findings` | EventBridge Rule | Lọc finding HIGH/CRITICAL, FAILED, NEW, ACTIVE từ Security Hub CSPM; target là `cspm-alerts`. |
| `cspm-high-findings` | CloudWatch Alarm | Theo dõi `MatchedEvents` của rule; gửi cảnh báo đến `cspm-alerts`. |
| `CSPM-Prowler` | CloudWatch Dashboard | Biểu đồ FAIL theo mức độ, sự kiện khớp rule và trạng thái alarm. |

Template không tạo IAM User/Role, phù hợp với giới hạn của Learner Lab. Việc stack tạo thành công chỉ chứng minh tài nguyên đã tồn tại; chưa có ảnh minh chứng cho việc subscription email đã được xác nhận, rule đã bắt được sự kiện thật hay alarm đã chuyển trạng thái. Do Security Hub hiện chưa có findings (0 Passed / 0 Failed), luồng cảnh báo end-to-end cần được kiểm chứng thêm ở các tuần sau.

## 5. Chi phí

AWS áp dụng mô hình tính phí theo mức sử dụng. Chi phí thực tế phụ thuộc Region, số lượng tài nguyên, tần suất đánh giá, dung lượng dữ liệu, số lần gọi API và thời gian tài nguyên chạy. Bảng dưới đây nêu các yếu tố tính phí cần quan tâm trong đồ án; giá công khai có thể thay đổi và phải được kiểm tra lại trên trang giá AWS hoặc AWS Pricing Calculator trước khi sử dụng.

| Dịch vụ | Yếu tố tính phí chính | Tác động trong đồ án |
|---|---|---|
| Security Hub CSPM | Số security checks theo tài khoản/Region; finding ingestion events; automation rule evaluations | Số control và tài nguyên được đánh giá ảnh hưởng đến số security checks. Trang giá AWS có trial và free tier theo từng loại hoạt động. |
| AWS Config | Số Configuration Items được ghi; số Config Rule evaluations; số conformance pack evaluations | Ghi liên tục và ghi nhiều loại tài nguyên có thể làm tăng Configuration Items. |
| CloudWatch | Logs ingestion, lưu trữ và truy vấn; custom metrics; alarms; dashboards; API requests | Log càng nhiều và lưu càng lâu thì chi phí có thể tăng. Custom metrics và alarm cần được tạo có chọn lọc. |
| EventBridge | Số lượng và kích thước sự kiện; loại event bus; event delivery; Scheduler invocations; archive/replay nếu sử dụng | Nên chỉ lọc sự kiện cần thiết, tránh tạo luồng sự kiện hoặc archive không phục vụ mục tiêu demo. |
| SNS | Số API requests và số notification deliveries theo loại endpoint | Email, HTTP/S và SMS có cách tính phí khác nhau; SMS phụ thuộc quốc gia nhận. |
| Amazon S3 | Dung lượng lưu trữ theo thời gian; số request; retrieval và data transfer nếu phát sinh | CSV, HTML, JSON, log và archive cần được lưu đúng thời hạn, tránh giữ bản thử nghiệm không cần thiết. |
| Amazon EC2 / EBS | Thời gian instance ở trạng thái chạy; loại instance; dung lượng EBS; snapshot và các hoạt động liên quan | EC2 runner chỉ nên chạy khi quét hoặc kiểm thử; dừng instance sau phiên thực hành và kiểm tra volume/snapshot còn tồn tại. |

Một số mức giá tham khảo trên trang giá AWS tại thời điểm nghiên cứu:

- **Security Hub CSPM (kiểm tra tháng 12/2026):** 0,001 USD/check cho 100.000 check đầu và 0,0008 USD/check cho 400.000 check tiếp theo; 10.000 finding ingestion event/tháng miễn phí (ingestion của chính security check không tính phí); 1 triệu lượt đánh giá automation rule/tháng miễn phí; 30 ngày dùng thử cho mỗi tài khoản, mỗi region.
- **AWS Config tại US East (N. Virginia) (kiểm tra tháng 12/2026):** 0,003 USD mỗi continuous configuration item, 0,012 USD mỗi periodic configuration item; 0,001 USD mỗi lượt đánh giá Config rule và 0,001 USD mỗi lượt đánh giá conformance pack cho 100.000 lượt đầu.
- **CloudWatch:** chi phí phụ thuộc Logs, Metrics, Alarms, Dashboards và API. Free tier được áp dụng theo hạng mục và điều kiện tài khoản; không nên giả định mọi loại log hoặc custom metric đều miễn phí.
- **EventBridge:** AWS management events trên default event bus có cơ chế miễn phí theo trang giá; EventBridge Scheduler có free tier 14 triệu invocations/tháng, phần vượt mức được tính phí theo bậc.
- **SNS:** Standard topic được tính theo API requests và deliveries. Giá tham khảo trên FAQ AWS gồm 0,50 USD/1 triệu requests, 0,06 USD/100.000 HTTP deliveries và 2 USD/100.000 email deliveries; free tier có giới hạn riêng theo từng loại.

Các con số trên chỉ là ví dụ tham khảo từ trang giá công khai, không phải dự báo hóa đơn của Learner Lab. Cần kiểm tra lại Region, điều kiện free tier/trial, loại endpoint và lượng sử dụng trước khi tính chi phí chính thức. [13][14][15][16][17]

Do AWS Academy Learner Lab có ngân sách giới hạn, nhóm cần:
- Chỉ sử dụng Region được cho phép trong đề bài; triển khai hiện tại tập trung ở `us-east-1`.
- Dừng EC2 sau mỗi buổi thực hành.
- Kiểm tra và xóa tài nguyên thử nghiệm sau khi đã lưu minh chứng và được nhóm xác nhận.
- Không tạo log group, custom metric, alarm, EventBridge rule hoặc SNS topic không cần thiết.
- Kiểm tra bucket, object, EBS volume và snapshot còn tồn tại.
- Ghi lại mức sử dụng và chi phí hiển thị trong Learner Lab ở cuối đợt.

## 6. Giới hạn của AWS Learner Lab

AWS Learner Lab là môi trường thực hành có quyền và ngân sách giới hạn, không tương đương một tài khoản AWS quản trị đầy đủ. Đề bài yêu cầu sử dụng quyền và role/profile được cấp sẵn, không tạo IAM User hoặc IAM Role tùy chỉnh.

Các giới hạn cần lưu ý:

- **IAM và quyền quản trị:** sử dụng phiên đăng nhập Learner Lab và `LabRole`/`LabInstanceProfile` có sẵn. Một số thao tác quản trị IAM, thay đổi trust policy, tạo role hoặc thao tác yêu cầu quyền quản trị cao có thể bị từ chối.
- **Root User:** sinh viên không có thông tin đăng nhập Root User của tài khoản lab. Vì vậy, các thao tác chỉ Root User mới thực hiện được không nằm trong khả năng của phiên `voclabs`.
- **Prowler checks:** Prowler gọi AWS API để đọc cấu hình. Nếu role không có quyền đọc một dịch vụ hoặc tài nguyên, một số check có thể trả lỗi quyền (ví dụ AccessDenied), không có dữ liệu đánh giá hoặc không chạy được. Cần phân biệt lỗi quyền với kết quả FAIL do cấu hình thực tế chưa đạt.
- **Giới hạn tài nguyên:** chỉ dùng Region `us-east-1` hoặc `us-west-2`; EC2 trong phạm vi loại instance từ nano đến large; tối đa 9 instance và 32 vCPU chạy đồng thời trong một Region; tổng EBS không quá 100 GB và sử dụng gp2/gp3 theo yêu cầu môn học.
- **Ngân sách và vòng đời phiên:** Learner Lab có ngân sách giới hạn và phiên khoảng 4 giờ. CloudShell chỉ giữ thư mục home (tối đa 1 GB mỗi region, xóa sau 120 ngày không dùng); phiên tự đóng sau 20–30 phút không thao tác hoặc khoảng 12 giờ. Prowler được cài vào `/tmp/prowler-venv` nên phải cài lại ở mỗi phiên bằng `install-cloudshell.sh`; báo cáo quan trọng được lưu lên S3. [20]
- **Phiên bản Prowler:** nhóm dùng Prowler 5.54.0 (bản mới nhất ngày 07/12/2026). Bản 5.55.0 được phát hành trên PyPI ngày 11/12/2026; nhóm giữ 5.54.0 trong tuần 1 để kết quả thống nhất. [21]
- **Tag và dọn dẹp:** tài nguyên phải có tag `Project` và `Owner`. Sau mỗi buổi thực hành cần dừng hoặc xóa tài nguyên không còn sử dụng theo kế hoạch, nhưng chỉ thực hiện cleanup sau khi đã thu thập đủ minh chứng và có sự thống nhất của nhóm.

Trong Smoke Test S3 trên tài khoản phụ của Bùi Sĩ Khang, Prowler hoàn thành 22 checks, tạo 35 kết quả gồm 16 PASS và 19 FAIL; file AccessDenied ghi nhận 0 dòng. Trên tài khoản chính, smoke test S3 ngày 07/12 cũng cho 16 PASS và 19 FAIL, không có AccessDenied; lần quét baseline toàn bộ us-east-1 ngày 11/12 cho 373 kết quả (216 PASS, 127 FAIL, 30 MANUAL; FAIL gồm Critical 2, High 32, Medium 59, Low 34). Chưa ghi nhận lỗi AccessDenied ở các lần quét này, nhưng điều đó không chứng minh mọi dịch vụ đều có đủ quyền. Các check cần quyền cao hơn hoặc liên quan Root User vẫn phải đánh giá theo giới hạn Learner Lab.

## 7. Tài liệu tham khảo

### 7.1. Tài liệu kỹ thuật AWS

[1] AWS Security Hub User Guide – Enabling and configuring AWS Config for Security Hub CSPM.  
https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-setup-prereqs.html

[2] AWS Security Hub User Guide – Enabling a security standard.  
https://docs.aws.amazon.com/securityhub/latest/userguide/enable-standards.html

[3] AWS Security Hub User Guide – Required AWS Config resources for control findings.  
https://docs.aws.amazon.com/securityhub/latest/userguide/controls-config-resources.html

[4] AWS Config Developer Guide – AWS Config terminology and concepts.  
https://docs.aws.amazon.com/config/latest/developerguide/config-concepts.html

[5] AWS Config Developer Guide – Working with the Delivery Channel.  
https://docs.aws.amazon.com/config/latest/developerguide/manage-delivery-channel.html

[6] Amazon CloudWatch User Guide – What is Amazon CloudWatch?  
https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/WhatIsCloudWatch.html

[7] Amazon CloudWatch User Guide – Using Amazon CloudWatch alarms.  
https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Alarms.html

[8] Amazon EventBridge User Guide – Rules in Amazon EventBridge.  
https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-rules.html

[9] Amazon EventBridge User Guide – Event patterns.  
https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-event-patterns.html

[10] AWS Security Hub User Guide – Configuring an EventBridge rule for Security Hub CSPM findings.  
https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-cwe-all-findings.html

[11] Amazon SNS Developer Guide – What is Amazon SNS?  
https://docs.aws.amazon.com/sns/latest/dg/welcome.html

[12] Amazon SNS Developer Guide – Creating a subscription to an Amazon SNS topic.  
https://docs.aws.amazon.com/sns/latest/dg/sns-create-subscribe-endpoint-to-topic.html

### 7.2. Trang giá AWS được sử dụng để đối chiếu

[13] AWS Security Hub CSPM Pricing.  
https://aws.amazon.com/security-hub/cspm/pricing/

[14] AWS Config Pricing.  
https://aws.amazon.com/config/pricing/

[15] Amazon CloudWatch Pricing.  
https://aws.amazon.com/cloudwatch/pricing/

[16] Amazon EventBridge Pricing.  
https://aws.amazon.com/eventbridge/pricing/

[17] Amazon SNS Pricing.  
https://aws.amazon.com/sns/pricing/

[18] AWS Pricing Calculator.  
https://calculator.aws/


[19] AWS What's New – AWS Security Hub is now generally available with near real-time risk analytics (02/12/2025).  
https://aws.amazon.com/about-aws/whats-new/2025/12/security-hub-near-real-time-risk-analytics

[20] AWS CloudShell User Guide – Service quotas and restrictions for AWS CloudShell.  
https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html

[21] Python Package Index – prowler.  
https://pypi.org/project/prowler/