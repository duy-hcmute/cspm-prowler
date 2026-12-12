#!/usr/bin/env bash
# Quét đầy đủ us-east-1 và đưa báo cáo lên S3.
# Cách dùng: ./run-scan.sh baseline   hoặc   ./run-scan.sh after-fix
# Thư mục trên S3: s3://$B/<tên>/<cloudshell|ec2>/
NAME=${1:?Cần tên lần quét, ví dụ baseline}
source "$(dirname "$0")/common.sh"
source /tmp/prowler-path.sh 2>/dev/null
WHERE=cloudshell; [ -z "$AWS_EXECUTION_ENV" ] && WHERE=ec2   # CloudShell có biến AWS_EXECUTION_ENV
OUT=/tmp/out-$NAME-$WHERE
evidence
cd /tmp
time prowler aws -f us-east-1 -M csv html json-ocsf -o $OUT -F $NAME-$WHERE --no-banner 2>&1 | tee $OUT.log
grep -iE 'AccessDenied|not authorized|UnauthorizedOperation' $OUT.log | sort -u > $OUT/accessdenied.txt
cp $OUT.log $OUT/
aws s3 cp $OUT/ s3://$B/$NAME/$WHERE/ --recursive
echo "Báo cáo HTML: s3://$B/$NAME/$WHERE/$NAME-$WHERE.html"
echo "Tóm tắt: python3 scripts/summarize.py $OUT/$NAME-$WHERE.csv"
