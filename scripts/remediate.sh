#!/usr/bin/env bash
# Tuần 3: sửa lỗi. Mỗi số là một lỗi (cột "Số lỗi sửa (remediate.sh)" trong findings tuần 2).
# Cách dùng:  OWNER=<MSSV> bash scripts/remediate.sh 1 3 4
#   Duy   (24110181, acc 338057626643): 1 3 4 15 13 7
#   Khang (24110238, acc 967702631932): 14 6 7 8 17 9
# Thường gọi qua: bash scripts/tuan3.sh sua <số>  (có ghi log, ghi worklog, sao lưu S3).
# Mỗi lỗi in trạng thái TRƯỚC, chạy lệnh sửa, in trạng thái SAU -> chụp màn hình làm minh chứng.
# Cập nhật tuần 3 so với bản tuần 1:
#   - Tự tìm lại SG/EC2/volume/bucket thử theo tên nếu thiếu test-resources.env.
#   - Lỗi 7, 8 áp dụng cho mọi bucket ở us-east-1 (gồm bucket báo cáo); lỗi 8 GỘP statement vào
#     policy có sẵn, không ghi đè (bucket của AWS Config, CloudTrail vẫn nhận log bình thường).
#   - Lỗi 13 ghi trail vào bucket cspm-archive-<acc> có sẵn (không sinh bucket mới, tránh FAIL S3 mới).
#   - Lỗi 15 xử lý mọi volume chưa mã hóa, kể cả ổ gốc của cspm-target (dừng máy, thay ổ).
#   - Thêm lỗi 17: bật server access logging cho bucket, log về cspm-archive-<acc>.
source "$(dirname "$0")/common.sh"
ENVF="$(dirname "$0")/../test-resources.env"
source "$ENVF" 2>/dev/null   # VPC, SG, INSTANCE, VOLUME, TEST_BUCKET (do create-test-resources.sh tạo)
DEFAULT_VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
[ -n "$SG" ] || SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=cspm-bad-sg --query 'SecurityGroups[0].GroupId' --output text 2>/dev/null)
[ -n "$INSTANCE" ] || INSTANCE=$(aws ec2 describe-instances --filters Name=tag:Name,Values=cspm-target Name=instance-state-name,Values=pending,running,stopping,stopped --query 'Reservations[0].Instances[0].InstanceId' --output text 2>/dev/null)
[ -n "$TEST_BUCKET" ] || TEST_BUCKET=cspm-test-$ACC
ARCH=cspm-archive-$ACC   # bucket của stack cspm-foundation: đã có versioning, mã hóa, chặn HTTP

# Danh sách bucket ở us-east-1 (get-bucket-location trả None cho us-east-1)
buckets(){ for X in $(aws s3api list-buckets --query 'Buckets[].Name' --output text); do
  L=$(aws s3api get-bucket-location --bucket $X --query LocationConstraint --output text 2>/dev/null)
  [ "$L" = None ] || [ "$L" = us-east-1 ] && echo $X; done; }

# Gộp một statement vào bucket policy có sẵn (thay statement cùng Sid), không ghi đè statement khác.
add_stmt(){ # add_stmt <bucket> '<json statement có Sid>'
  local cur; cur=$(aws s3api get-bucket-policy --bucket $1 --query Policy --output text 2>/dev/null)
  python3 - "$cur" "$2" > /tmp/policy-$1.json <<'PY'
import json, sys
cur, st = sys.argv[1], json.loads(sys.argv[2])
p = json.loads(cur) if cur.strip().startswith("{") else {"Version": "2012-10-17", "Statement": []}
if isinstance(p["Statement"], dict): p["Statement"] = [p["Statement"]]
p["Statement"] = [s for s in p["Statement"] if s.get("Sid") != st["Sid"]] + [st]
print(json.dumps(p))
PY
  aws s3api put-bucket-policy --bucket $1 --policy file:///tmp/policy-$1.json
}

# Bucket nhận log (lỗi 13, 17): dùng cspm-archive-<acc>; nếu chưa có thì tạo cspm-logs-<acc> đủ chuẩn.
log_bucket(){
  if ! aws s3api head-bucket --bucket $ARCH 2>/dev/null; then
    ARCH=cspm-logs-$ACC; echo "Không thấy cspm-archive, dùng/tạo $ARCH"
    aws s3api head-bucket --bucket $ARCH 2>/dev/null || aws s3api create-bucket --bucket $ARCH --region us-east-1 >/dev/null
    aws s3api put-bucket-tagging --bucket $ARCH --tagging "$S3_TAGS"
    aws s3api put-bucket-versioning --bucket $ARCH --versioning-configuration Status=Enabled
    add_stmt $ARCH "{\"Sid\":\"DenyHTTP\",\"Effect\":\"Deny\",\"Principal\":\"*\",\"Action\":\"s3:*\",\"Resource\":[\"arn:aws:s3:::$ARCH\",\"arn:aws:s3:::$ARCH/*\"],\"Condition\":{\"Bool\":{\"aws:SecureTransport\":\"false\"}}}"
  fi
}

fix() {
case $1 in
1) # ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22/_3389 + ec2_instance_port_ssh/rdp_exposed_to_internet
   echo "SG: $SG (cspm-bad-sg)"
   aws ec2 describe-security-groups --group-ids $SG --query 'SecurityGroups[0].IpPermissions[].[IpProtocol,FromPort,ToPort,IpRanges[0].CidrIp]' --output table
   aws ec2 revoke-security-group-ingress --group-id $SG --protocol tcp --port 22   --cidr 0.0.0.0/0
   aws ec2 revoke-security-group-ingress --group-id $SG --protocol tcp --port 3389 --cidr 0.0.0.0/0
   echo "-- SAU (không còn rule 22/3389 từ 0.0.0.0/0):"
   aws ec2 describe-security-groups --group-ids $SG --query 'SecurityGroups[0].IpPermissions[].[IpProtocol,FromPort,ToPort,IpRanges[0].CidrIp]' --output table ;;
2) # ec2_securitygroup_default_restrict_traffic: xóa mọi rule của SG "default" trong VPC mặc định
   DSG=$(aws ec2 describe-security-groups --filters Name=vpc-id,Values=$DEFAULT_VPC Name=group-name,Values=default --query 'SecurityGroups[0].GroupId' --output text)
   aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[].[SecurityGroupRuleId,IsEgress,CidrIpv4,ReferencedGroupInfo.GroupId]' --output table
   IN=$(aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[?IsEgress==`false`].SecurityGroupRuleId' --output text)
   OUT=$(aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --query 'SecurityGroupRules[?IsEgress==`true`].SecurityGroupRuleId' --output text)
   [ -n "$IN" ]  && aws ec2 revoke-security-group-ingress --group-id $DSG --security-group-rule-ids $IN
   [ -n "$OUT" ] && aws ec2 revoke-security-group-egress  --group-id $DSG --security-group-rule-ids $OUT
   aws ec2 describe-security-group-rules --filters Name=group-id,Values=$DSG --output table ;;
3) # ec2_instance_imdsv2_enabled: bắt buộc IMDSv2 trên mọi máy còn cho phép IMDSv1
   Q='Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`]|[0].Value,State.Name,MetadataOptions.HttpTokens]'
   aws ec2 describe-instances --filters Name=instance-state-name,Values=running,stopped --query "$Q" --output table
   for I in $(aws ec2 describe-instances --filters Name=instance-state-name,Values=running,stopped Name=metadata-options.http-tokens,Values=optional --query 'Reservations[].Instances[].InstanceId' --output text); do
     echo "-- Bắt buộc IMDSv2 cho $I"
     aws ec2 modify-instance-metadata-options --instance-id $I --http-tokens required --http-endpoint enabled --query '[InstanceId,InstanceMetadataOptions.HttpTokens]' --output text; done
   sleep 5; echo "-- SAU:"; aws ec2 describe-instances --filters Name=instance-state-name,Values=running,stopped --query "$Q" --output table ;;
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
7) # s3_bucket_object_versioning: bật versioning cho mọi bucket (gồm bucket báo cáo $B, yêu cầu của thầy)
   for X in $(buckets); do
     printf "%-45s trước: %-9s" $X "$(aws s3api get-bucket-versioning --bucket $X --query Status --output text)"
     aws s3api put-bucket-versioning --bucket $X --versioning-configuration Status=Enabled
     echo " sau: $(aws s3api get-bucket-versioning --bucket $X --query Status --output text)"; done
   # Giữ chi phí thấp: version cũ trong bucket báo cáo tự xóa sau 30 ngày
   aws s3api put-bucket-lifecycle-configuration --bucket $B --lifecycle-configuration '{"Rules":[{"ID":"expire-old-versions","Status":"Enabled","Filter":{},"NoncurrentVersionExpiration":{"NoncurrentDays":30}}]}' \
     && echo "Bucket $B: thêm lifecycle xóa version cũ sau 30 ngày." ;;
8) # s3_bucket_secure_transport_policy: từ chối mọi request không dùng HTTPS (gộp vào policy có sẵn)
   for X in $(buckets); do
     echo "-- $X"
     aws s3api get-bucket-policy --bucket $X --query Policy --output text 2>/dev/null | grep -q '"aws:SecureTransport":"false"' && { echo "   đã có DenyHTTP"; continue; }
     add_stmt $X "{\"Sid\":\"DenyHTTP\",\"Effect\":\"Deny\",\"Principal\":\"*\",\"Action\":\"s3:*\",\"Resource\":[\"arn:aws:s3:::$X\",\"arn:aws:s3:::$X/*\"],\"Condition\":{\"Bool\":{\"aws:SecureTransport\":\"false\"}}}" \
       && echo "   đã thêm DenyHTTP (giữ nguyên $(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))["Statement"])-1)' /tmp/policy-$X.json) statement cũ)"
   done ;;
9) # vpc_flow_logs_enabled: ghi flow log của mọi VPC vào bucket báo cáo (không cần IAM role)
   for V in $(aws ec2 describe-vpcs --query 'Vpcs[].VpcId' --output text); do
     N=$(aws ec2 describe-flow-logs --filter Name=resource-id,Values=$V --query 'length(FlowLogs)')
     echo "-- $V: đang có $N flow log"
     [ "$N" = 0 ] && aws ec2 create-flow-logs --resource-type VPC --resource-ids $V --traffic-type ALL \
       --log-destination-type s3 --log-destination arn:aws:s3:::$B/flowlogs/ \
       --tag-specifications "ResourceType=vpc-flow-log,Tags=[$EC2_TAGS]" --query 'FlowLogIds' --output text; done
   aws ec2 describe-flow-logs --query 'FlowLogs[].[FlowLogId,ResourceId,FlowLogStatus,LogDestination]' --output table ;;
12) # accessanalyzer_enabled
   aws accessanalyzer list-analyzers
   aws accessanalyzer create-analyzer --analyzer-name cspm-analyzer --type ACCOUNT --tags Project=$PROJECT,Owner=$OWNER
   aws accessanalyzer list-analyzers --query 'analyzers[].[name,status]' --output table ;;
13) # cloudtrail_multi_region_enabled + cloudtrail_log_file_validation_enabled
   aws cloudtrail describe-trails --query 'trailList[].[Name,IsMultiRegionTrail,LogFileValidationEnabled,S3BucketName]' --output table
   log_bucket
   add_stmt $ARCH "{\"Sid\":\"CloudTrailAclCheck\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"cloudtrail.amazonaws.com\"},\"Action\":\"s3:GetBucketAcl\",\"Resource\":\"arn:aws:s3:::$ARCH\"}"
   add_stmt $ARCH "{\"Sid\":\"CloudTrailWrite\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"cloudtrail.amazonaws.com\"},\"Action\":\"s3:PutObject\",\"Resource\":\"arn:aws:s3:::$ARCH/cloudtrail/AWSLogs/$ACC/*\",\"Condition\":{\"StringEquals\":{\"s3:x-amz-acl\":\"bucket-owner-full-control\"}}}"
   aws cloudtrail describe-trails --trail-name-list cspm-trail --query 'trailList[0].Name' --output text 2>/dev/null | grep -q cspm-trail || \
   aws cloudtrail create-trail --name cspm-trail --s3-bucket-name $ARCH --s3-key-prefix cloudtrail --is-multi-region-trail --enable-log-file-validation \
       --tags-list Key=Project,Value=$PROJECT Key=Owner,Value=$OWNER --query '[Name,IsMultiRegionTrail,LogFileValidationEnabled]' --output text
   aws cloudtrail start-logging --name cspm-trail
   sleep 5; aws cloudtrail get-trail-status --name cspm-trail --query '[IsLogging,LatestDeliveryError]' --output text
   aws cloudtrail describe-trails --query 'trailList[].[Name,IsMultiRegionTrail,LogFileValidationEnabled,S3BucketName]' --output table ;;
14) # ec2_instance_account_imdsv2_enabled: mặc định IMDSv2 cho mọi EC2 mới trong region
   aws ec2 get-instance-metadata-defaults
   aws ec2 modify-instance-metadata-defaults --http-tokens required
   aws ec2 get-instance-metadata-defaults ;;
15) # ec2_ebs_volume_encryption: thay mọi volume chưa mã hóa bằng bản mã hóa (snapshot -> volume mã hóa)
   Q='Volumes[].[VolumeId,State,Encrypted,Attachments[0].InstanceId,Attachments[0].Device,Tags[?Key==`Name`]|[0].Value]'
   aws ec2 describe-volumes --filters Name=encrypted,Values=false --query "$Q" --output table
   LIST=$(aws ec2 describe-volumes --filters Name=encrypted,Values=false --query 'Volumes[].VolumeId' --output text)
   [ -n "$LIST" ] || { echo "Không còn volume chưa mã hóa."; return 0; }
   echo "Các volume trên sẽ được thay bằng bản mã hóa rồi XÓA bản cũ (không hoàn tác). Máy gắn volume sẽ bị dừng vài phút."
   read -p "Gõ yes để tiếp tục: " OK; [ "$OK" = yes ] || return 1
   for V in $LIST; do
     read AZ IID DEV < <(aws ec2 describe-volumes --volume-ids $V --query 'Volumes[0].[AvailabilityZone,Attachments[0].InstanceId,Attachments[0].Device]' --output text)
     echo "== $V ($AZ) gắn vào: $IID $DEV"
     if [ "$IID" != None ]; then
       WAS=$(aws ec2 describe-instances --instance-ids $IID --query 'Reservations[0].Instances[0].State.Name' --output text)
       aws ec2 stop-instances --instance-ids $IID >/dev/null; aws ec2 wait instance-stopped --instance-ids $IID; echo "   đã dừng $IID"
     fi
     S1=$(aws ec2 create-snapshot --volume-id $V --description "cspm: ma hoa $V" --tag-specifications "ResourceType=snapshot,Tags=[$EC2_TAGS]" --query SnapshotId --output text)
     aws ec2 wait snapshot-completed --snapshot-ids $S1; echo "   snapshot $S1 xong"
     NV=$(aws ec2 create-volume --snapshot-id $S1 --availability-zone $AZ --volume-type gp3 --encrypted \
          --tag-specifications "ResourceType=volume,Tags=[$EC2_TAGS,{Key=Name,Value=cspm-encrypted-from-$V}]" --query VolumeId --output text)
     aws ec2 wait volume-available --volume-ids $NV; echo "   volume mã hóa mới $NV"
     if [ "$IID" != None ]; then
       aws ec2 detach-volume --volume-id $V >/dev/null; aws ec2 wait volume-available --volume-ids $V
       aws ec2 attach-volume --volume-id $NV --instance-id $IID --device $DEV >/dev/null; aws ec2 wait volume-in-use --volume-ids $NV
       echo "   đã thay ổ $DEV của $IID bằng $NV"
       [ "$WAS" = running ] && aws ec2 start-instances --instance-ids $IID >/dev/null && echo "   đã bật lại $IID"
     fi
     aws ec2 delete-volume --volume-id $V && echo "   đã xóa volume cũ $V"
     aws ec2 delete-snapshot --snapshot-id $S1
     [ "$V" = "$VOLUME" ] && [ -f "$ENVF" ] && sed -i "s/^VOLUME=.*/VOLUME=$NV/" "$ENVF"
   done
   echo "-- SAU: volume chưa mã hóa còn lại:"; aws ec2 describe-volumes --filters Name=encrypted,Values=false --query "$Q" --output table
   aws ec2 describe-volumes --filters Name=tag:Project,Values=$PROJECT --query 'Volumes[].[VolumeId,Encrypted,State]' --output table ;;
16) # ec2_ebs_snapshot_account_block_public_access: chặn chia sẻ public snapshot EBS
   aws ec2 get-snapshot-block-public-access-state
   aws ec2 enable-snapshot-block-public-access --state block-all-sharing
   aws ec2 get-snapshot-block-public-access-state ;;
17) # s3_bucket_server_access_logging_enabled: mọi bucket ghi access log về bucket log.
   # Bucket log không tự ghi log cho chính nó (AWS khuyên tránh vòng lặp) -> bucket này còn 1 FAIL, ghi lý do trong báo cáo.
   log_bucket
   add_stmt $ARCH "{\"Sid\":\"S3ServerAccessLogs\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"logging.s3.amazonaws.com\"},\"Action\":\"s3:PutObject\",\"Resource\":\"arn:aws:s3:::$ARCH/s3-access-logs/*\",\"Condition\":{\"StringEquals\":{\"aws:SourceAccount\":\"$ACC\"}}}"
   for X in $(buckets); do
     [ "$X" = "$ARCH" ] && { echo "-- $X: bucket nhận log, bỏ qua"; continue; }
     printf -- "-- %-45s trước: %s\n" $X "$(aws s3api get-bucket-logging --bucket $X --query LoggingEnabled.TargetBucket --output text)"
     aws s3api put-bucket-logging --bucket $X --bucket-logging-status "{\"LoggingEnabled\":{\"TargetBucket\":\"$ARCH\",\"TargetPrefix\":\"s3-access-logs/$X/\"}}"
     printf "   sau: %s\n" "$(aws s3api get-bucket-logging --bucket $X --query 'LoggingEnabled.[TargetBucket,TargetPrefix]' --output text)"; done ;;
*) echo "Không có lỗi số $1 (10 và 11 đã PASS vì Security Hub, Config bật từ 07/12)";;
esac
}

for n in "$@"; do
  echo; echo "########## Lỗi số $n ##########"; evidence; fix $n
done
