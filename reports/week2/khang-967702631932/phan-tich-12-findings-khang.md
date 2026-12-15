# Phân loại 12 findings -- Bùi Sĩ Khang

-   Thành viên: Bùi Sĩ Khang
-   MSSV: 24110238
-   AWS Account: `967702631932`
-   Region: `us-east-1`
-   Nguồn: `findings-classify-khang.csv` do Khang cung cấp; lọc đúng 12
    Check ID trong bảng phân công.
-   Phạm vi: phân tích và phân loại tuần 2. **Không thực hiện
    remediation trên AWS trong bước này.**

## 1. Tóm tắt

  Nhóm                                 Số findings
  ---------------------------------- -------------
  Sửa được                                       6
  Learner Lab chặn -- cần xác minh               2
  Chấp nhận rủi ro                               4
  **Tổng**                                  **12**

**Lưu ý:** CSV Prowler thể hiện FAIL, số tài nguyên và ARN ví dụ; không
chứng minh mọi thao tác sửa đều bị AccessDenied. Hai mục IAM được đánh
dấu "Learner Lab chặn -- cần xác minh", không được báo cáo là đã có
Explicit Deny nếu chưa có log.

## 2. Phân tích từng finding

### 9. `ec2_instance_account_imdsv2_enabled` --- High

-   **Dịch vụ:** ec2
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:** `arn:aws:ec2:us-east-1:967702631932:account`
-   **Tiêu đề:** IMDSv2 is required by default for EC2 instances at the
    account level
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** Prowler phát hiện account-level metadata defaults chưa
    bắt buộc IMDSv2. Đây là cấu hình bảo mật có API hỗ trợ; khả năng sửa
    thực tế phụ thuộc quyền ModifyInstanceMetadataDefaults của LabRole.
-   **Hướng xử lý:** Kiểm tra metadata defaults; nếu được cấp quyền, đặt
    HttpTokens=required và xác minh lại. Cấu hình này áp dụng mặc định
    cho EC2 mới, không tự động sửa metadata options của instance hiện
    hữu.
-   **Bằng chứng:** Prowler FAIL; chưa có log kiểm tra quyền sửa.

### 19. `iam_role_cross_service_confused_deputy_prevention` --- High

-   **Dịch vụ:** iam
-   **Số tài nguyên FAIL:** 10
-   **ARN ví dụ:**
    `arn:aws:iam::967702631932:role/c240753a6036346l19014852t1w967702631-LabEksNodeRole-mMU4on4s08Ob`
-   **Tiêu đề:** IAM service role prevents cross-service confused deputy
    attack
-   **Nhóm phân loại:** **Learner Lab chặn -- cần xác minh**
-   **Lý do:** Role có tên LabEksNodeRole, có dấu hiệu thuộc hạ tầng do
    môi trường Lab quản lý. Không tự ý sửa trust policy role nền tảng vì
    có thể ảnh hưởng dịch vụ Lab. CSV không cung cấp log AccessDenied
    cho thao tác cập nhật trust policy nên chưa thể khẳng định explicit
    deny.
-   **Hướng xử lý:** Xác minh chủ sở hữu role và quyền
    iam:UpdateAssumeRolePolicy. Nếu là role do nhóm tạo, giới hạn trust
    bằng aws:SourceAccount và aws:SourceArn; nếu là role hệ thống Lab,
    ghi nhận giới hạn quản trị và không sửa trực tiếp.
-   **Bằng chứng:** Prowler FAIL trên 10 tài nguyên; chưa có bằng chứng
    AccessDenied riêng.

### 20. `s3_account_level_public_access_blocks` --- High

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:** `arn:aws:s3:us-east-1:967702631932:account`
-   **Tiêu đề:** S3 account-level Block Public Access ignores public
    ACLs and restricts public buckets
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** Tài khoản chưa bật đầy đủ các cơ chế Block Public Access
    ở cấp tài khoản. Đây là baseline quan trọng để hạn chế vô tình công
    khai dữ liệu; cần rà soát trước các workload có nhu cầu public hợp
    lệ.
-   **Hướng xử lý:** Kiểm tra trạng thái hiện tại; nếu được phép và
    không có yêu cầu public hợp lệ, bật BlockPublicAcls,
    IgnorePublicAcls, BlockPublicPolicy và RestrictPublicBuckets; xác
    minh lại bằng GetPublicAccessBlock.
-   **Bằng chứng:** Prowler FAIL; chưa thử quyền PutPublicAccessBlock.

### 53. `iam_password_policy_uppercase` --- Medium

-   **Dịch vụ:** iam
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:** `arn:aws:iam:us-east-1:967702631932:password-policy`
-   **Tiêu đề:** IAM password policy requires at least one uppercase
    letter
-   **Nhóm phân loại:** **Learner Lab chặn -- cần xác minh**
-   **Lý do:** Đây là password policy cấp tài khoản, cần quyền
    iam:UpdateAccountPasswordPolicy. AWS Academy thường giới hạn một số
    thao tác quản trị IAM cấp tài khoản; cần căn cứ lỗi quyền thực tế
    trước khi kết luận bị chặn.
-   **Hướng xử lý:** Nếu có quyền, bật RequireUppercaseCharacters cùng
    chính sách độ dài, chữ thường, số và ký hiệu. Nếu API trả
    AccessDenied, lưu log và ghi nhận giới hạn Learner Lab.
-   **Bằng chứng:** CSV gợi ý Learner Lab chặn; chưa có log AccessDenied
    đính kèm.

### 55. `networkfirewall_in_all_vpc` --- Medium

-   **Dịch vụ:** networkfirewall
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:**
    `arn:aws:ec2:us-east-1:967702631932:vpc/vpc-01ca392697af5501b`
-   **Tiêu đề:** VPC has Network Firewall enabled
-   **Nhóm phân loại:** **Chấp nhận rủi ro**
-   **Lý do:** Đồ án hiện tập trung đánh giá CSPM và sử dụng VPC lab;
    chưa có yêu cầu triển khai firewall kiểm tra lưu lượng tập trung.
    AWS Network Firewall có chi phí endpoint và xử lý dữ liệu, không
    tương xứng phạm vi lab hiện tại.
-   **Hướng xử lý:** Ghi nhận ngoại lệ theo phạm vi. Duy trì Security
    Groups, NACL và VPC Flow Logs; xem xét Network Firewall khi có
    workload production và ngân sách được phê duyệt.
-   **Bằng chứng:** Prowler FAIL; chấp nhận theo phạm vi và chi phí.

### 58. `s3_bucket_object_versioning` --- Medium

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 3
-   **ARN ví dụ:** `arn:aws:s3:::config-bucket-967702631932`
-   **Tiêu đề:** S3 bucket has object versioning enabled
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** Ba bucket bị FAIL chưa bật Versioning. Versioning giúp
    giữ các phiên bản object, hỗ trợ khôi phục khi ghi đè hoặc xóa nhầm.
-   **Hướng xử lý:** Xác định đủ ba bucket từ danh sách tài nguyên đầy
    đủ; kiểm tra get-bucket-versioning; bật Status=Enabled; xác minh
    lại. Cân nhắc lifecycle để quản lý chi phí phiên bản cũ.
-   **Bằng chứng:** Prowler FAIL trên 3 tài nguyên; ARN trong CSV là ví
    dụ.

### 59. `s3_bucket_secure_transport_policy` --- Medium

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 3
-   **ARN ví dụ:** `arn:aws:s3:::config-bucket-967702631932`
-   **Tiêu đề:** S3 bucket policy denies requests over insecure
    transport
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** Ba bucket chưa có chính sách từ chối request không dùng
    HTTPS. Điều này làm giảm khả năng bảo vệ dữ liệu khi truyền.
-   **Hướng xử lý:** Đọc policy hiện tại, hợp nhất statement Deny khi
    aws:SecureTransport=false vào policy hiện có, áp dụng cho bucket và
    object ARN; kiểm tra truy cập HTTPS và không ghi đè policy khác.
-   **Bằng chứng:** Prowler FAIL trên 3 tài nguyên; ARN trong CSV là ví
    dụ.

### 60. `s3_bucket_server_access_logging_enabled` --- Medium

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 4
-   **ARN ví dụ:** `arn:aws:s3:::config-bucket-967702631932`
-   **Tiêu đề:** S3 bucket has server access logging enabled
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** Bốn bucket chưa bật Server Access Logging, làm giảm khả
    năng kiểm tra lịch sử truy cập bucket.
-   **Hướng xử lý:** Chọn bucket đích chuyên dụng cùng Region; cấu hình
    quyền delivery; bật logging cho từng bucket nguồn; xác minh bằng
    get-bucket-logging. Không tạo vòng lặp ghi log.
-   **Bằng chứng:** Prowler FAIL trên 4 tài nguyên; ARN trong CSV là ví
    dụ.

### 63. `vpc_flow_logs_enabled` --- Medium

-   **Dịch vụ:** vpc
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:**
    `arn:aws:ec2:us-east-1:967702631932:vpc/vpc-01ca392697af5501b`
-   **Tiêu đề:** VPC flow logs are enabled
-   **Nhóm phân loại:** **Sửa được**
-   **Lý do:** VPC vpc-01ca392697af5501b chưa bật Flow Logs. Thiếu
    telemetry làm khó điều tra lưu lượng được chấp nhận hoặc từ chối.
-   **Hướng xử lý:** Kiểm tra quyền CreateFlowLogs; cấu hình Flow Logs
    với TrafficType phù hợp và đích S3/CloudWatch; xác minh bằng
    describe-flow-logs. Ghi nhận chi phí lưu trữ/ingestion nếu dùng
    CloudWatch.
-   **Bằng chứng:** Prowler FAIL trên VPC vpc-01ca392697af5501b.

### 76. `s3_bucket_cross_region_replication` --- Low

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 4
-   **ARN ví dụ:** `arn:aws:s3:::config-bucket-967702631932`
-   **Tiêu đề:** S3 bucket has cross-region replication configured to a
    bucket in a different region
-   **Nhóm phân loại:** **Chấp nhận rủi ro**
-   **Lý do:** Đồ án chưa đặt yêu cầu RPO/RTO hoặc DR đa Region. CRR cần
    bucket đích, Versioning hai đầu, IAM replication role và có thể phát
    sinh chi phí lưu trữ/truyền dữ liệu.
-   **Hướng xử lý:** Ghi nhận ngoại lệ. Duy trì Versioning, lifecycle và
    phương án backup phù hợp; chỉ triển khai CRR khi có yêu cầu DR, ngân
    sách và Region đích được phê duyệt.
-   **Bằng chứng:** Prowler FAIL trên 4 tài nguyên; chấp nhận theo phạm
    vi và chi phí.

### 79. `s3_bucket_object_lock` --- Low

-   **Dịch vụ:** s3
-   **Số tài nguyên FAIL:** 4
-   **ARN ví dụ:** `arn:aws:s3:::config-bucket-967702631932`
-   **Tiêu đề:** S3 bucket has Object Lock enabled
-   **Nhóm phân loại:** **Chấp nhận rủi ro**
-   **Lý do:** Chưa có yêu cầu WORM, legal hold hoặc thời hạn lưu trữ
    bất biến trong phạm vi đồ án. Object Lock có thể hạn chế xóa dữ liệu
    theo retention; cấu hình sai có thể gây khó khăn vận hành. CSV không
    chứng minh API bị AccessDenied.
-   **Hướng xử lý:** Ghi nhận ngoại lệ theo phạm vi hiện tại. Nếu phát
    sinh yêu cầu tuân thủ, thiết kế retention mode
    GOVERNANCE/COMPLIANCE, Versioning và quyền bypass trước khi bật.
-   **Bằng chứng:** Prowler FAIL trên 4 tài nguyên; không có bằng chứng
    AccessDenied cho PutObjectLockConfiguration.

### 82. `sagemaker_models_registry_in_use` --- Low

-   **Dịch vụ:** sagemaker
-   **Số tài nguyên FAIL:** 1
-   **ARN ví dụ:**
    `arn:aws:sagemaker:us-east-1:967702631932:model-registry/unknown`
-   **Tiêu đề:** Amazon SageMaker Model Registry should have at least
    one approved model package
-   **Nhóm phân loại:** **Chấp nhận rủi ro**
-   **Lý do:** Dự án CSPM-Prowler không triển khai mô hình Machine
    Learning hoặc quy trình phê duyệt model package. Tạo registry chỉ để
    làm PASS sẽ mở rộng phạm vi và có thể phát sinh tài nguyên không cần
    thiết.
-   **Hướng xử lý:** Ghi nhận Not Applicable/accepted risk theo phạm vi
    workload. Nếu dự án triển khai SageMaker trong tương lai, đăng ký
    model package và thiết lập approval workflow.
-   **Bằng chứng:** Prowler FAIL; dịch vụ không thuộc workload đồ án.

## 3. Các điểm cần xác minh trước tuần 3

1.  **IMDSv2 account-level:** `ModifyInstanceMetadataDefaults` áp dụng
    mặc định cho instance mới trong Region; không tự động sửa metadata
    options của instance đang chạy.
2.  **S3 Account Public Access Block:** đây là thay đổi cấp tài khoản,
    cần rà soát bucket có nhu cầu public hợp lệ trước khi bật.
3.  **LabEksNodeRole:** xác định role do Lab/Vocareum quản lý hay do
    nhóm tạo; không sửa trust policy role hạ tầng khi chưa được phép.
4.  **IAM password policy:** chỉ kết luận Learner Lab chặn khi có log
    AccessDenied cho `iam:UpdateAccountPasswordPolicy`.
5.  **Object Lock:** CSV không có bằng chứng AccessDenied cho
    `PutObjectLockConfiguration`; phân loại chấp nhận rủi ro theo phạm
    vi hiện tại, không quy kết bị Lab chặn.
6.  **S3 Server Access Logging:** cần bucket đích chuyên dụng, cùng
    Region và quyền delivery phù hợp.
7.  **VPC Flow Logs:** ARN VPC `vpc-01ca392697af5501b` thuộc Account
    `967702631932`.

## 4. Kết luận

Khang đã phân tích 12 findings được phân công trên tài khoản phụ
`967702631932`: 6 mục có hướng khắc phục khả thi, 2 mục IAM cần xác minh
giới hạn quyền Learner Lab, và 4 mục đề xuất chấp nhận rủi ro do ngoài
phạm vi workload hoặc chưa có yêu cầu DR/retention chuyên biệt.

Đây là đầu vào cho kế hoạch tuần 3. Chỉ thực hiện khắc phục sau khi nhóm
duyệt phạm vi, xác nhận quyền và có ảnh/log trước -- sau.
