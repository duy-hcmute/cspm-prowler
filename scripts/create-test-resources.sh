#!/usr/bin/env bash
# Tuần 2 (Duy #1): tạo tài nguyên "có lỗi có chủ đích" để có cái mà quét và sửa.
# ID tài nguyên lưu vào test-resources.env để remediate.sh và cleanup.sh dùng lại.
# Ghi nội dung file .env vào docs/test-resources.md.
set -e
source "$(dirname "$0")/common.sh"
ENV=$(dirname "$0")/../test-resources.env
evidence
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
AMI=$(aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 --query Parameter.Value --output text)

# 1) Security Group mở SSH 22 và RDP 3389 cho cả Internet
SG=$(aws ec2 create-security-group --group-name cspm-bad-sg --description "CSPM test: open 22/3389" \
     --vpc-id $VPC --tag-specifications "ResourceType=security-group,Tags=[$EC2_TAGS]" --query GroupId --output text)
aws ec2 authorize-security-group-ingress --group-id $SG --protocol tcp --port 22   --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id $SG --protocol tcp --port 3389 --cidr 0.0.0.0/0

# 2) EC2 t3.micro cho phép IMDSv1 (http-tokens=optional), gắn SG ở trên
I=$(aws ec2 run-instances --image-id $AMI --instance-type t3.micro --security-group-ids $SG \
     --metadata-options HttpTokens=optional,HttpEndpoint=enabled \
     --tag-specifications "ResourceType=instance,Tags=[$EC2_TAGS,{Key=Name,Value=cspm-target}]" \
                          "ResourceType=volume,Tags=[$EC2_TAGS]" \
     --query 'Instances[0].InstanceId' --output text)
AZ=$(aws ec2 describe-instances --instance-ids $I --query 'Reservations[0].Instances[0].Placement.AvailabilityZone' --output text)

# 3) EBS volume 1 GB không mã hóa (chỉ không mã hóa khi chưa bật EBS encryption by default)
V=$(aws ec2 create-volume --availability-zone $AZ --size 1 --volume-type gp3 --no-encrypted \
     --tag-specifications "ResourceType=volume,Tags=[$EC2_TAGS,{Key=Name,Value=cspm-test-unencrypted}]" \
     --query VolumeId --output text)

# 4) Bucket thử: không versioning, không logging, không ép HTTPS
TB=cspm-test-$ACC
aws s3api create-bucket --bucket $TB --region us-east-1
aws s3api put-bucket-tagging --bucket $TB --tagging "$S3_TAGS"

cat > $ENV <<EOT
VPC=$VPC
SG=$SG
INSTANCE=$I
VOLUME=$V
TEST_BUCKET=$TB
EOT
echo "Đã tạo:"; cat $ENV
