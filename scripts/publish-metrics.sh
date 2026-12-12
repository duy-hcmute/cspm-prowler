#!/usr/bin/env bash
# Tuần 3 và hướng Phase 2: đẩy số FAIL theo mức độ của một lần quét lên CloudWatch
# (namespace CSPM/Prowler) để vẽ dashboard xu hướng qua các lần quét.
# Cách dùng: ./publish-metrics.sh /tmp/out-baseline-ec2/baseline-ec2.csv
CSV=${1:?Cần đường dẫn file CSV của Prowler}
source "$(dirname "$0")/common.sh"
for SEV in critical high medium low; do
  N=$(python3 -c "import csv,sys;print(sum(1 for r in csv.DictReader(open(sys.argv[1],encoding='utf-8'),delimiter=';') if r['STATUS']=='FAIL' and r['SEVERITY'].lower()==sys.argv[2]))" "$CSV" $SEV)
  echo "$SEV: $N"
  aws cloudwatch put-metric-data --namespace CSPM/Prowler --metric-name FailedFindings \
    --dimensions Severity=$SEV --value $N --unit Count
done
echo "Xem: CloudWatch > Metrics > CSPM/Prowler"
