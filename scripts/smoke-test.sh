#!/usr/bin/env bash
# Chạy thử Prowler với riêng dịch vụ S3 (vài phút), đưa kết quả lên S3,
# và gom các lỗi AccessDenied làm bằng chứng "giới hạn Learner Lab".
source "$(dirname "$0")/common.sh"
source /tmp/prowler-path.sh 2>/dev/null
STAMP=$(date +%Y%m%d-%H%M)
OUT=/tmp/out-smoke-$STAMP
evidence
cd /tmp
prowler aws -f us-east-1 -s s3 -M csv html -o $OUT -F smoke-$STAMP --no-banner 2>&1 | tee $OUT.log
grep -iE 'AccessDenied|not authorized|UnauthorizedOperation' $OUT.log | sort -u > $OUT-accessdenied.txt
echo "Số dòng AccessDenied: $(wc -l < $OUT-accessdenied.txt)  (xem $OUT-accessdenied.txt)"
aws s3 cp $OUT/ s3://$B/smoke/$STAMP/ --recursive
aws s3 cp $OUT.log s3://$B/smoke/$STAMP/
aws s3 ls s3://$B/smoke/$STAMP/ --recursive
