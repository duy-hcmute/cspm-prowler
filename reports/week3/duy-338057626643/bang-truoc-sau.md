| Lỗi số | Việc sửa | Check | FAIL trước | FAIL sau | PASS sau |
| --- | --- | --- | --- | --- | --- |
| 1 | Gỡ cổng 22/3389 mở cho Internet | ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22<br>ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_3389<br>ec2_instance_port_ssh_exposed_to_internet<br>ec2_instance_port_rdp_exposed_to_internet | 4 | 0 | 8 |
| 3 | Bắt buộc IMDSv2 trên EC2 | ec2_instance_imdsv2_enabled | 1 | 0 | 2 |
| 4 | Bật mã hóa EBS mặc định | ec2_ebs_default_encryption | 1 | 0 | 1 |
| 15 | Mã hóa EBS volume | ec2_ebs_volume_encryption | 2 | 0 | 3 |
| 13 | Tạo CloudTrail đa Region | cloudtrail_multi_region_enabled<br>cloudtrail_log_file_validation_enabled | 1 | 0 | 2 |
| 7 | Bật versioning bucket (gồm bucket báo cáo) | s3_bucket_object_versioning | 3 | 0 | 4 |
| Tổng | | | 12 | 0 | |
