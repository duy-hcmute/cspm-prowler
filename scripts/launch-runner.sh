#!/usr/bin/env bash
# Tuần 2 (Duy #3): tạo EC2 chạy Prowler, đúng luật Learner Lab và đúng chuẩn bảo mật:
# t3.medium, LabInstanceProfile, IMDSv2 bắt buộc, ổ gốc 20 GB gp3 mã hóa, SG không mở cổng vào.
# Kết nối bằng Session Manager (EC2 > Connect > Session Manager).
set -e
source "$(dirname "$0")/common.sh"
evidence
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
AMI=$(aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 --query Parameter.Value --output text)
SG=$(aws ec2 create-security-group --group-name cspm-runner-sg --description "Prowler runner: no inbound" \
     --vpc-id $VPC --tag-specifications "ResourceType=security-group,Tags=[$EC2_TAGS]" --query GroupId --output text)
I=$(aws ec2 run-instances --image-id $AMI --instance-type t3.medium --security-group-ids $SG \
     --iam-instance-profile Name=LabInstanceProfile \
     --metadata-options HttpTokens=required,HttpEndpoint=enabled \
     --block-device-mappings 'DeviceName=/dev/xvda,Ebs={VolumeSize=20,VolumeType=gp3,Encrypted=true,DeleteOnTermination=true}' \
     --user-data file://$(dirname "$0")/ec2-userdata.sh \
     --tag-specifications "ResourceType=instance,Tags=[$EC2_TAGS,{Key=Name,Value=cspm-prowler-runner}]" \
                          "ResourceType=volume,Tags=[$EC2_TAGS]" \
     --query 'Instances[0].InstanceId' --output text)
echo "RUNNER=$I" >> $(dirname "$0")/../test-resources.env
echo "Đã tạo $I. Chờ khoảng 3 phút cho user data cài xong, rồi vào Session Manager:"
echo "  sudo su - ec2-user; source /tmp/prowler-path.sh; prowler -v"
echo "Dùng xong: aws ec2 stop-instances --instance-ids $I"
