#!/usr/bin/env bash
# Tuần 4: dọn tài nguyên thử. GIỮ bucket báo cáo $B đến sau buổi hội đồng 12/01.
# Chạy từng phần, đọc kỹ trước khi xác nhận.
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/../test-resources.env"
evidence
read -p "Xóa EC2 thử, runner, volume, SG, bucket thử, trail? (gõ yes) " OK; [ "$OK" = yes ] || exit 1
aws ec2 terminate-instances --instance-ids $INSTANCE $RUNNER
aws ec2 wait instance-terminated --instance-ids $INSTANCE $RUNNER
aws ec2 delete-volume --volume-id $VOLUME
for G in cspm-bad-sg cspm-runner-sg; do
  aws ec2 delete-security-group --group-name $G; done
aws s3 rb s3://$TEST_BUCKET --force   # bucket có versioning: xóa cả version cũ trong console nếu báo lỗi
aws cloudtrail delete-trail --name cspm-trail 2>/dev/null
aws s3 rb s3://cspm-trail-$ACC --force 2>/dev/null
FL=$(aws ec2 describe-flow-logs --filter Name=resource-id,Values=$VPC --query 'FlowLogs[].FlowLogId' --output text)
[ -n "$FL" ] && aws ec2 delete-flow-logs --flow-log-ids $FL
read -p "Tắt Security Hub CSPM và Config recorder? Chỉ làm sau khi đã lấy số liệu (gõ yes) " OK
if [ "$OK" = yes ]; then
  aws securityhub disable-security-hub
  for R in $(aws configservice describe-configuration-recorders --query 'ConfigurationRecorders[].name' --output text); do
    aws configservice stop-configuration-recorder --configuration-recorder-name $R; done
fi
echo "Kiểm tra còn sót: Resource Groups & Tag Editor, lọc tag Project=$PROJECT, chụp ảnh."
aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=$PROJECT --query 'ResourceTagMappingList[].ResourceARN'
