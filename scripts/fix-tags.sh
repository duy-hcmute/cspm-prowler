#!/usr/bin/env bash
# Thống nhất tag của bucket báo cáo theo quy ước nhóm.
# Lúc tạo (07/12) bucket được gắn Project=Prowler-CSPM, Owner=LeQuangDuy,
# khác quy ước Project=CSPM-Prowler, Owner=<MSSV>. Lệnh này ghi đè toàn bộ tag.
source "$(dirname "$0")/common.sh"
evidence
echo "Tag cũ:"; aws s3api get-bucket-tagging --bucket $B
aws s3api put-bucket-tagging --bucket $B --tagging "$S3_TAGS"
echo "Tag mới:"; aws s3api get-bucket-tagging --bucket $B
