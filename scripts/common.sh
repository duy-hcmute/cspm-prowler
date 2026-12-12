#!/usr/bin/env bash
# Biến dùng chung cho mọi script. Gọi bằng: source scripts/common.sh
# Đổi OWNER thành MSSV của người đang chạy (24110181 = Duy, 24110238 = Khang).
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
export PROJECT=CSPM-Prowler
export OWNER=${OWNER:-24110181}
export ACC=$(aws sts get-caller-identity --query Account --output text)
export B=prowler-reports-$ACC          # bucket chứa báo cáo (đã tạo 07/12)
# Tag dạng dùng cho EC2 (--tag-specifications) và S3 (put-bucket-tagging)
export EC2_TAGS="{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER}"
export S3_TAGS="TagSet=[{Key=Project,Value=$PROJECT},{Key=Owner,Value=$OWNER}]"

# In Account ID, Region, giờ ngay trước lệnh chính để chụp ảnh minh chứng.
evidence() {
  echo "================ MINH CHỨNG ================"
  aws sts get-caller-identity --query '[Account,Arn]' --output text
  echo "Region: $AWS_REGION"
  echo "Giờ:    $(TZ=Asia/Ho_Chi_Minh date '+%d/%m/%Y %H:%M:%S') (giờ VN)"
  echo "============================================"
}
