#!/usr/bin/env bash
# Tuần 3: sửa lỗi. Mỗi số là một lỗi, cùng số thứ tự với bảng "lỗi dễ sửa" trong tài liệu.
# Cách dùng:  ./remediate.sh 1 3 4      (Duy: 1 2 3 4 5 13 15; Khang: 6 7 8 9 12 14 16)
# Mỗi lỗi in trạng thái TRƯỚC, chạy lệnh sửa, in trạng thái SAU -> chụp màn hình làm minh chứng.
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/../test-resources.env" 2>/dev/null   # VPC, SG, INSTANCE, VOLUME, TEST_BUCKET
DEFAULT_VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)

fix() {
case $1 in
1) # ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22 (+ port 3389)
   aws ec2 describe-security-groups --group-ids $SG --query 'SecurityGroups[0].IpPermissions'
   aws ec2 revoke-security-group-ingress --group-id $SG --protocol tcp --port 22   --cidr 0.0.0.0/0
   aws ec2 revoke-security-group-ingress --group-id $SG --protocol tcp --port 3389 --cidr 0.0.0.0/0
   aws ec2 describe-security-groups --group-ids $SG --query 'SecurityGroups[0].IpPermissions' ;;
2) # ec2_securitygroup_default_restrict_traffic: xóa mọi rule của SG "default" trong VPC mặc định
   DSG=$(aws ec2 describe-security-groups --filters Name=vpc-id,Values=$DEFAULT_VPC Name=group-name,Values=default --query 'SecurityGroups[0].GroupId' --output text)
   aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[].[SecurityGroupRuleId,IsEgress,CidrIpv4,ReferencedGroupInfo.GroupId]' --output table
   IN=$(aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[?IsEgress==`false`].SecurityGroupRuleId' --output text)
   OUT=$(aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[?IsEgress==`true`].SecurityGroupRuleId' --output text)
   [ -n "$IN" ]  && aws ec2 revoke-security-group-ingress --group-id $DSG --security-group-rule-ids $IN
   [ -n "$OUT" ] && aws ec2 revoke-security-group-egress  --group-id $DSG --security-group-rule-ids $OUT
   aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --output table ;;
3) # ec2_instance_imdsv2_enabled: bắt buộc IMDSv2 trên máy thử
   aws ec2 describe-instances --instance-ids $INSTANCE --query 'Reservations[0].Instances[0].MetadataOptions'
   aws ec2 modify-instance-metadata-options --instance-id $INSTANCE --http-tokens required --http-endpoint enabled
   sleep 5; aws ec2 describe-instances --instance-ids $INSTANCE --query 'Reservations[0].Instances[0].MetadataOptions' ;;
4) # ec2_ebs_default_encryption: mọi volume mới tạo sẽ được mã hóa
   aws ec2 get-ebs-encryption-by-default
   aws ec2 enable-ebs-encryption-by-default
   aws ec2 get-ebs-encryption-by-default ;;
5) # s3_bucket_level_public_access_block trên bucket thử
   aws s3api get-public-access-block --bucket $TEST_BUCKET
   aws s3api put-public-access-block --bucket $TEST_BUCKET --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
   aws s3api get-public-access-block --bucket $TEST_BUCKET ;;
6) # s3_account_level_public_access_blocks: chặn public S3 cho cả tài khoản
   aws s3control get-public-access-block --account-id $ACC
   aws s3control put-public-access-block --account-id $ACC --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
   aws s3control get-public-access-block --account-id $ACC ;;
7) # s3_bucket_object_versioning (tên đúng trong Prowler 5; không phải s3_bucket_versioning_enabled)
   for X in $TEST_BUCKET $B; do
     echo "-- $X"; aws s3api get-bucket-versioning --bucket $X
     aws s3api put-bucket-versioning --bucket $X --versioning-configuration Status=Enabled
     aws s3api get-bucket-versioning --bucket $X; done ;;
8) # s3_bucket_secure_transport_policy: từ chối mọi request không dùng HTTPS
   aws s3api get-bucket-policy --bucket $TEST_BUCKET 2>&1 | head -3
   aws s3api put-bucket-policy --bucket $TEST_BUCKET --policy "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"DenyHTTP\",\"Effect\":\"Deny\",\"Principal\":\"*\",\"Action\":\"s3:*\",\"Resource\":[\"arn:aws:s3:::$TEST_BUCKET\",\"arn:aws:s3:::$TEST_BUCKET/*\"],\"Condition\":{\"Bool\":{\"aws:SecureTransport\":\"false\"}}}]}"
   aws s3api get-bucket-policy --bucket $TEST_BUCKET --query Policy --output text ;;
9) # vpc_flow_logs_enabled: ghi flow log của VPC mặc định vào bucket báo cáo (không cần IAM role)
   aws ec2 describe-flow-logs --filter Name=resource-id,Values=$DEFAULT_VPC
   aws ec2 create-flow-logs --resource-type VPC --resource-ids $DEFAULT_VPC --traffic-type ALL \
     --log-destination-type s3 --log-destination arn:aws:s3:::$B/flowlogs/ \
     --tag-specifications "ResourceType=vpc-flow-log,Tags=[$EC2_TAGS]"
   aws ec2 describe-flow-logs --filter Name=resource-id,Values=$DEFAULT_VPC --query 'FlowLogs[].[FlowLogId,FlowLogStatus,LogDestination]' --output table ;;
12) # accessanalyzer_enabled
   aws accessanalyzer list-analyzers
   aws accessanalyzer create-analyzer --analyzer-name cspm-analyzer --type ACCOUNT --tags Project=$PROJECT,Owner=$OWNER
   aws accessanalyzer list-analyzers --query 'analyzers[].[name,status]' --output table ;;
13) # cloudtrail_multi_region_enabled + cloudtrail_log_file_validation_enabled
   TB2=cspm-trail-$ACC
   aws cloudtrail describe-trails
   aws s3api create-bucket --bucket $TB2 --region us-east-1
   aws s3api put-bucket-tagging --bucket $TB2 --tagging "$S3_TAGS"
   aws s3api put-bucket-policy --bucket $TB2 --policy "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"AclCheck\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"cloudtrail.amazonaws.com\"},\"Action\":\"s3:GetBucketAcl\",\"Resource\":\"arn:aws:s3:::$TB2\"},{\"Sid\":\"Write\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"cloudtrail.amazonaws.com\"},\"Action\":\"s3:PutObject\",\"Resource\":\"arn:aws:s3:::$TB2/AWSLogs/$ACC/*\",\"Condition\":{\"StringEquals\":{\"s3:x-amz-acl\":\"bucket-owner-full-control\"}}}]}"
   aws cloudtrail create-trail --name cspm-trail --s3-bucket-name $TB2 --is-multi-region-trail --enable-log-file-validation --tags-list Key=Project,Value=$PROJECT Key=Owner,Value=$OWNER
   aws cloudtrail start-logging --name cspm-trail
   aws cloudtrail get-trail-status --name cspm-trail --query '[IsLogging,LatestDeliveryTime]' ;;
14) # ec2_instance_account_imdsv2_enabled: mặc định IMDSv2 cho mọi EC2 mới trong region
   aws ec2 get-instance-metadata-defaults
   aws ec2 modify-instance-metadata-defaults --http-tokens required
   aws ec2 get-instance-metadata-defaults ;;
15) # ec2_ebs_volume_encryption: thay volume không mã hóa bằng bản mã hóa (snapshot -> copy mã hóa -> volume mới)
   AZ=$(aws ec2 describe-volumes --volume-ids $VOLUME --query 'Volumes[0].AvailabilityZone' --output text)
   aws ec2 describe-volumes --volume-ids $VOLUME --query 'Volumes[0].[VolumeId,Encrypted]'
   S1=$(aws ec2 create-snapshot --volume-id $VOLUME --tag-specifications "ResourceType=snapshot,Tags=[$EC2_TAGS]" --query SnapshotId --output text)
   aws ec2 wait snapshot-completed --snapshot-ids $S1
   NV=$(aws ec2 create-volume --snapshot-id $S1 --availability-zone $AZ --volume-type gp3 --encrypted \
        --tag-specifications "ResourceType=volume,Tags=[$EC2_TAGS,{Key=Name,Value=cspm-test-encrypted}]" --query VolumeId --output text)
   aws ec2 wait volume-available --volume-ids $NV
   aws ec2 delete-volume --volume-id $VOLUME
   aws ec2 delete-snapshot --snapshot-id $S1
   sed -i "s/^VOLUME=.*/VOLUME=$NV/" "$(dirname "$0")/../test-resources.env"
   aws ec2 describe-volumes --volume-ids $NV --query 'Volumes[0].[VolumeId,Encrypted]' ;;
16) # ec2_ebs_snapshot_account_block_public_access: chặn chia sẻ public snapshot EBS
   aws ec2 get-snapshot-block-public-access-state
   aws ec2 enable-snapshot-block-public-access --state block-all-sharing
   aws ec2 get-snapshot-block-public-access-state ;;
*) echo "Không có lỗi số $1 (10 và 11 đã PASS vì Security Hub, Config bật từ 07/12)";;
esac
}

for n in "$@"; do
  echo; echo "########## Lỗi số $n ##########"; evidence; fix $n
done
