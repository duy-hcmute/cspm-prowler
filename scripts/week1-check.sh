#!/usr/bin/env bash
# Việc của Khang tuần 1 (#9, #10): ghi nhận VPC mặc định, LabRole, tag bucket,
# trạng thái AWS Config và Security Hub. Kết quả lưu vào evidence/tuan1/.
export OWNER=${OWNER:-24110238}; source "$(dirname "$0")/common.sh"
D=evidence/tuan1; mkdir -p $D
run() { echo; echo "\$ $*"; "$@" 2>&1; }
{
evidence
run aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[].[VpcId,CidrBlock]' --output table
run aws ec2 describe-subnets --filters Name=default-for-az,Values=true --query 'Subnets[].[SubnetId,AvailabilityZone,CidrBlock]' --output table
run aws iam get-role --role-name LabRole --query 'Role.[RoleName,Arn,CreateDate]' --output table
run aws iam list-attached-role-policies --role-name LabRole --output table
run aws iam get-instance-profile --instance-profile-name LabInstanceProfile --query 'InstanceProfile.[InstanceProfileName,Roles[0].RoleName]' --output text
run aws s3api get-bucket-tagging --bucket $B
run aws configservice describe-configuration-recorders
run aws configservice describe-configuration-recorder-status
run aws configservice describe-delivery-channels
run aws securityhub describe-hub
run aws securityhub get-enabled-standards --query 'StandardsSubscriptions[].[StandardsArn,StandardsStatus]' --output table
} | tee $D/week1-check.txt
echo "Đã lưu $D/week1-check.txt. Chụp màn hình phần trên (thấy Account, Region, giờ)."
