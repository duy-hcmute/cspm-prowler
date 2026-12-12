# Tài nguyên có lỗi có chủ đích

Tạo bằng `scripts/create-test-resources.sh`; mọi tài nguyên gắn tag Project=CSPM-Prowler, Owner=<MSSV>.

## Tài khoản chính 338057626643 (11/12/2026)

| Tài nguyên | ID | Lỗi cố ý | Check Prowler kỳ vọng FAIL | Sửa ở lỗi số |
| --- | --- | --- | --- | --- |
| Security Group cspm-bad-sg | sg-0172c8c2faeea3f31 | Mở 22, 3389 cho 0.0.0.0/0 | ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22 / _3389 | 1 |
| EC2 cspm-target | i-03b741f2b286539ef | Cho phép IMDSv1 | ec2_instance_imdsv2_enabled | 3 |
| EBS cspm-test-unencrypted | vol-015187eeb77526882 | Không mã hóa | ec2_ebs_volume_encryption | 15 |
| S3 cspm-test-338057626643 | cspm-test-338057626643 | Không versioning, không ép HTTPS | s3_bucket_object_versioning, s3_bucket_secure_transport_policy | 7, 8 |

## Tài khoản phụ 967702631932 (10/12/2026)

| Tài nguyên | ID | Lỗi cố ý |
| --- | --- | --- |
| Security Group cspm-bad-sg | sg-01f318908466c6d67 | Mở 22, 3389 cho 0.0.0.0/0 |
| EC2 cspm-target (t3.micro) | i-0205677225c389895 | IMDSv2 Optional |
| EBS cspm-test-unencrypted | vol-0becb4e5230d3d24c | Không mã hóa |
| S3 cspm-test-967702631932 | cspm-test-967702631932 | Không versioning |
