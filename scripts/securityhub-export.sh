#!/usr/bin/env bash
# Khang tuần 2-4: xuất các finding FAILED của chính Security Hub CSPM (không lấy finding Prowler gửi sang)
# ra reports/sh-findings.json, rồi đếm theo mức độ. Dùng file này cho compare.py.
export OWNER=${OWNER:-24110238}; source "$(dirname "$0")/common.sh"
mkdir -p reports
evidence
aws securityhub get-findings --region us-east-1 \
  --filters '{"ProductName":[{"Value":"Security Hub","Comparison":"EQUALS"}],"RecordState":[{"Value":"ACTIVE","Comparison":"EQUALS"}],"ComplianceStatus":[{"Value":"FAILED","Comparison":"EQUALS"}]}' \
  --output json > reports/sh-findings.json
python3 - <<'PY'
import json, collections
f = json.load(open("reports/sh-findings.json"))["Findings"]
print("Số finding FAILED của Security Hub:", len(f))
print("Theo mức độ:", dict(collections.Counter(x["Severity"]["Label"] for x in f)))
print("Số control khác nhau:", len({x.get("Compliance", {}).get("SecurityControlId") for x in f}))
PY
