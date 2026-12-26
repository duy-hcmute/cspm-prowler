#!/usr/bin/env bash
# Tuần 4 (25/12/2026 - 01/01/2027): quét cuối, CIS 5.0.0, điểm Security Hub CSPM, so sánh Prowler với
# Security Hub, kiểm thử tổng thể, tổng hợp chi phí, rồi DỌN tài nguyên (tự tìm theo tag/tên, hỏi từng bước).
# GIỮ bucket báo cáo prowler-reports-<acc> đến sau buổi phản biện 04/01/2027.
# Mỗi bước in khối MINH CHỨNG, ghi log + worklog vào reports/week4/<ten>-<acc>/, sao lưu s3://<bucket báo cáo>/tuan4/<MSSV>/.
#
# Đứng ở thư mục repo rồi chạy (Khang: export OWNER=24110238 trước):
#   bash scripts/tuan4.sh check     kiểm tra tiền điều kiện, liệt kê tài nguyên đang có
#   bash scripts/tuan4.sh quet      quét toàn bộ lần cuối (run-scan.sh final) + so với tuần 2 và tuần 3 + đẩy metric
#   bash scripts/tuan4.sh cis       thống kê CIS 5.0 của lần quét cuối (Prowler) + control CIS FAILED trên Security Hub
#   bash scripts/tuan4.sh diem      điểm Security Hub CSPM hiện tại (đếm control) -> chụp thêm console
#   bash scripts/tuan4.sh sosanh    securityhub-export.sh + compare.py: độ bao phủ Prowler và Security Hub
#   bash scripts/tuan4.sh kiemthu   kiểm thử tổng thể: lỗi đã sửa còn PASS không, cảnh báo/dashboard/bucket còn chạy không
#   bash scripts/tuan4.sh chiphi    thử Cost Explorer; Learner Lab chặn thì chụp ô ngân sách của lab
#   bash scripts/tuan4.sh keo       (CloudShell) kéo kết quả đã chạy trên runner từ S3 về reports/week4/
#   bash scripts/tuan4.sh ds truoc  liệt kê tài nguyên sẽ dọn -> chụp ảnh TRƯỚC (sau khi dọn: ds sau)
#   bash scripts/tuan4.sh don       dọn tài nguyên, hỏi "yes" từng bước (chỉ chạy trên CloudShell)
#   bash scripts/tuan4.sh tat       tắt Security Hub CSPM và dừng AWS Config (BƯỚC CUỐI, sau khi đã có đủ số liệu/ảnh)
#   bash scripts/tuan4.sh status | pack
# Thứ tự gợi ý: check -> quet -> cis -> diem -> sosanh -> kiemthu -> chiphi -> (Stop runner) -> keo -> ds truoc -> don -> ds sau -> tat
cd "$(dirname "$0")/.." || exit 1
source scripts/common.sh
case $OWNER in
  24110181) PERSON="Lê Quang Duy"; WANT=338057626643; TEN=duy; MINE="1 3 4 15 13 7"; P=d;;
  24110238) PERSON="Bùi Sĩ Khang"; WANT=967702631932; TEN=khang; MINE="14 6 7 8 17 9"; P=k;;
  *) PERSON=$OWNER; WANT=""; TEN=$OWNER; MINE=""; P=x;;
esac
W=reports/week4/$TEN-$ACC; mkdir -p $W/logs $W/done
WHERE=cloudshell; [ -z "$AWS_EXECUTION_ENV" ] && WHERE=ec2      # CloudShell có biến AWS_EXECUTION_ENV
STACK=cspm-foundation; ARCH=cspm-archive-$ACC; TB=cspm-test-$ACC
declare -A CHK=(
 [1]="ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22 ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_3389 ec2_instance_port_ssh_exposed_to_internet ec2_instance_port_rdp_exposed_to_internet"
 [3]="ec2_instance_imdsv2_enabled" [4]="ec2_ebs_default_encryption" [6]="s3_account_level_public_access_blocks"
 [7]="s3_bucket_object_versioning" [8]="s3_bucket_secure_transport_policy" [9]="vpc_flow_logs_enabled"
 [13]="cloudtrail_multi_region_enabled cloudtrail_log_file_validation_enabled" [14]="ec2_instance_account_imdsv2_enabled"
 [15]="ec2_ebs_volume_encryption" [17]="s3_bucket_server_access_logging_enabled"
)
declare -A NAME=(
 [1]="Gỡ cổng 22/3389 mở cho Internet" [3]="IMDSv2 trên EC2" [4]="Mã hóa EBS mặc định" [6]="Chặn public S3 cấp tài khoản"
 [7]="Versioning bucket" [8]="Ép HTTPS cho bucket" [9]="VPC Flow Logs" [13]="CloudTrail đa Region"
 [14]="IMDSv2 mặc định cấp tài khoản" [15]="Mã hóa EBS volume" [17]="S3 server access logging"
)
ok(){ echo "  [OK]     $*"; }; warn(){ echo "  [CHÚ Ý]  $*"; }
ask(){ local a; read -r -p "$* Gõ yes để làm, Enter để bỏ qua: " a; [ "$a" = yes ]; }
need_prowler(){ source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null || { echo "Chưa có Prowler. CloudShell: bash scripts/install-cloudshell.sh && source /tmp/prowler-path.sh"; return 1; }; }
s3csv(){ # s3csv <tiền tố trên S3>: in đường dẫn file .csv kết quả chính đầu tiên tìm thấy
  aws s3 ls s3://$B/$1/ --recursive 2>/dev/null | awk '{print $4}' | grep -E '\.csv$' | grep -v -E 'compliance/|accessdenied' | head -1; }

check(){
  A=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) || { warn "Không lấy được credentials: Start Lab rồi mở lại CloudShell."; return 1; }
  [ -z "$WANT" ] || [ "$A" = "$WANT" ] && ok "Account $A khớp OWNER=$OWNER ($PERSON)" || warn "Account $A không khớp OWNER=$OWNER. Sửa: export OWNER=..."
  echo "  Đang chạy trên: $WHERE"
  aws s3api head-bucket --bucket $B 2>/dev/null && ok "Bucket báo cáo $B (GIỮ, không xóa)" || warn "Không thấy bucket $B"
  aws securityhub describe-hub --query HubArn --output text >/dev/null 2>&1 && ok "Security Hub CSPM đang bật" || warn "Security Hub CSPM đang tắt: chưa lấy được điểm cuối!"
  S=$(aws configservice describe-configuration-recorder-status --query 'ConfigurationRecordersStatus[0].recording' --output text 2>/dev/null)
  [ "$S" = True ] && ok "AWS Config đang ghi" || warn "AWS Config: $S"
  echo "  Baseline tuần 2: $(s3csv baseline/ec2)$(s3csv baseline-tuan2/cloudshell) | After-fix tuần 3: $(s3csv after-fix)"
  [ "$WHERE" = cloudshell ] && { F=$(df -m ~ | awk 'NR==2{print $4}'); [ "$F" -gt 200 ] && ok "Home còn ${F} MB" || warn "Home chỉ còn ${F} MB"; }
  source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null && ok "Prowler $(prowler -v 2>/dev/null | tail -1)" || warn "Chưa có Prowler (chỉ cần cho bước quet, cis)"
  inventory
}

quet(){ # quét toàn bộ lần cuối, đặt tên "final" để không ghi đè after-fix tuần 3 trên S3
  need_prowler || return 1
  bash scripts/run-scan.sh final || return 1
  local O=/tmp/out-final-$WHERE
  cp $O/final-$WHERE.csv $W/final.csv || return 1
  cp $O/compliance/*cis_5.0_aws*.csv $W/prowler-cis5-final.csv 2>/dev/null
  cp $O/accessdenied.txt $W/logs/final-accessdenied.txt 2>/dev/null
  local BL AF; BL=$(s3csv baseline/ec2); [ -n "$BL" ] || BL=$(s3csv baseline-tuan2/cloudshell); AF=$(s3csv after-fix)
  python3 scripts/summarize.py $W/final.csv | head -40; rm -f findings-classify.csv
  if [ -n "$BL" ]; then aws s3 cp s3://$B/$BL $W/baseline-tuan2.csv --only-show-errors
    echo; echo "== Tuần 2 (baseline) -> Tuần 4 (final)"; python3 scripts/summarize.py $W/baseline-tuan2.csv $W/final.csv | tee $W/so-sanh-tuan2-tuan4.txt
  else warn "Không thấy baseline tuần 2 trên S3"; fi
  if [ -n "$AF" ]; then aws s3 cp s3://$B/$AF $W/after-fix-tuan3.csv --only-show-errors
    echo; echo "== Tuần 3 (after-fix) -> Tuần 4 (final): có gì thay đổi sau tuần 3"; python3 scripts/summarize.py $W/after-fix-tuan3.csv $W/final.csv | tee $W/so-sanh-tuan3-tuan4.txt
  else warn "Không thấy after-fix tuần 3 trên S3"; fi
  bash scripts/publish-metrics.sh $W/final.csv
  echo "Chụp: ${P}_t4_quet_final.png (tổng quan) và ${P}_t4_so_sanh.png (bảng trước/sau). Dashboard CloudWatch CSPM-Prowler: ${P}_t4_dashboard.png"
}

cis(){
  local F=$W/prowler-cis5-final.csv
  if [ ! -s $F ]; then
    need_prowler || return 1
    echo "Chưa có file CIS từ lần quét cuối, quét riêng theo CIS 5.0 (10-30 phút)"
    prowler aws -f us-east-1 --compliance cis_5.0_aws -M csv html -o /tmp/out-cis5-final -F cis5-final-$WHERE --no-banner 2>&1 | tail -5
    aws s3 cp /tmp/out-cis5-final/ s3://$B/cis5-final/$WHERE/ --recursive --only-show-errors
    cp "$(ls /tmp/out-cis5-final/compliance/*cis_5.0_aws*.csv | head -1)" $F || return 1
  fi
  python3 - "$F" <<'PY' | tee $W/cis5-final.txt
import csv, sys, collections
rows = list(csv.DictReader(open(sys.argv[1], encoding="utf-8"), delimiter=";"))
k = next(c for c in rows[0] if c.upper().endswith("REQUIREMENTS_ID"))
req = collections.defaultdict(set)
for r in rows: req[r[k]].add(r["STATUS"])
st = {q: ("FAIL" if "FAIL" in s else "PASS" if "PASS" in s else "MANUAL") for q, s in req.items()}
c = collections.Counter(st.values())
print(f"Prowler CIS 5.0 (lần quét cuối): {len(st)} yêu cầu: PASS {c['PASS']}, FAIL {c['FAIL']}, MANUAL {c['MANUAL']}")
print("Yêu cầu FAIL:", ", ".join(sorted((q for q in st if st[q] == "FAIL"), key=lambda x: [int(p) if p.isdigit() else 0 for p in x.split(".")])))
PY
  echo; echo "== Security Hub CSPM, CIS 5.0.0: control đang FAILED"
  aws securityhub get-findings --filters '{"ComplianceAssociatedStandardsId":[{"Value":"standards/cis-aws-foundations-benchmark/v/5.0.0","Comparison":"EQUALS"}],"RecordState":[{"Value":"ACTIVE","Comparison":"EQUALS"}],"ComplianceStatus":[{"Value":"FAILED","Comparison":"EQUALS"}]}' \
    --query 'Findings[].[Compliance.SecurityControlId,Severity.Label]' --output text > $W/sh-cis5-failed-final.txt
  echo "Số finding FAILED: $(grep -c . $W/sh-cis5-failed-final.txt); số control khác nhau: $(cut -f1 $W/sh-cis5-failed-final.txt | sort -u | grep -c .)"
  echo "So với tuần 2/3: xem reports/week2 và reports/week3. Chụp: ${P}_t4_cis5.png và console Security standards > CIS 5.0.0 (${P}_t4_cis5_console.png)."
}

diem(){
  echo "== Điểm Security Hub CSPM (đếm theo control; % chính xác xem console Security standards)"
  aws securityhub get-enabled-standards --query 'StandardsSubscriptions[].[StandardsArn,StandardsStatus]' --output table
  for S in aws-foundational-security-best-practices/v/1.0.0 cis-aws-foundations-benchmark/v/5.0.0; do
    aws securityhub get-findings --filters "{\"ComplianceAssociatedStandardsId\":[{\"Value\":\"standards/$S\",\"Comparison\":\"EQUALS\"}],\"RecordState\":[{\"Value\":\"ACTIVE\",\"Comparison\":\"EQUALS\"}],\"ProductName\":[{\"Value\":\"Security Hub\",\"Comparison\":\"EQUALS\"}]}" \
      --query 'Findings[].[Compliance.SecurityControlId,Compliance.Status]' --output text > /tmp/sc.txt
    python3 - "$S" <<'PY'
import sys, collections
st = collections.defaultdict(set)
for l in open("/tmp/sc.txt"):
    p = l.split()
    if len(p) == 2: st[p[0]].add(p[1])
c = collections.Counter("FAILED" if "FAILED" in s else "PASSED" if "PASSED" in s else "OTHER" for s in st.values())
t = c["PASSED"] + c["FAILED"]
print(f"{sys.argv[1]}: control PASSED {c['PASSED']}, FAILED {c['FAILED']} -> khoảng {100*c['PASSED']//t if t else 0}%")
PY
  done
  echo "Config đánh giá lại lần cuối (rule cũ nhất):"
  aws configservice describe-config-rule-evaluation-status --query 'sort_by(ConfigRulesEvaluationStatus[?LastSuccessfulEvaluationTime],&LastSuccessfulEvaluationTime)[0].[ConfigRuleName,LastSuccessfulEvaluationTime]' --output text 2>/dev/null
  echo "Chụp: ${P}_t4_diem.png (lệnh này) + console Security Hub CSPM > Summary và Security standards (${P}_t4_diem_console.png)."
  echo "Mốc trước đó: Duy 81% -> 83%, CIS 42% -> 45% (17-20/12); Khang 82% (20/12)."
}

sosanh(){
  local F=$W/final.csv; [ -s $F ] || F=$(ls $W/*.csv 2>/dev/null | head -1)
  [ -s "$F" ] || { echo "Chưa có kết quả quét cuối ($W/final.csv). Chạy 'quet' hoặc 'keo' trước."; return 1; }
  bash scripts/securityhub-export.sh || return 1
  python3 scripts/compare.py $F reports/sh-findings.json | tee $W/so-sanh-prowler-securityhub.txt
  mv reports/sh-findings.json $W/sh-findings.json; mv reports/compare.csv $W/compare.csv
  echo "Kết quả: $W/compare.csv (mở bằng Excel). Chụp: ${P}_t4_sosanh.png"
}

kiemthu(){ # kiểm thử tổng thể: lỗi đã sửa còn PASS + các thành phần giám sát còn hoạt động
  local F=$W/final.csv
  { echo "# Kiểm thử tổng thể - $PERSON ($ACC) - $(TZ=Asia/Ho_Chi_Minh date '+%d/%m/%Y %H:%M')"; echo
    echo "## 1. Lỗi đã sửa ở tuần 3 (theo lần quét cuối)"; echo
    if [ -s $F ]; then
      python3 - $F "$(for n in $MINE; do echo "$n|${NAME[$n]}|${CHK[$n]}"; done)" <<'PY'
import csv, sys
rows = list(csv.DictReader(open(sys.argv[1], encoding="utf-8"), delimiter=";"))
print("| Lỗi | Việc sửa | FAIL | PASS | Kết luận |\n| --- | --- | --- | --- | --- |")
for line in sys.argv[2].splitlines():
    n, name, checks = line.split("|"); checks = checks.split()
    f = [r for r in rows if r["CHECK_ID"] in checks and r["STATUS"] == "FAIL"]
    p = sum(r["CHECK_ID"] in checks and r["STATUS"] == "PASS" for r in rows)
    ok = "Đạt" if not f else "Còn FAIL: " + "; ".join(r["RESOURCE_UID"].split(":")[-1] for r in f)
    print(f"| {n} | {name} | {len(f)} | {p} | {ok} |")
PY
    else echo "Chưa có $F (chạy 'quet' hoặc 'keo' trước)."; fi
    echo; echo "## 2. Thành phần giám sát"; echo; echo "| Thành phần | Trạng thái |"; echo "| --- | --- |"
    echo "| Stack $STACK | $(aws cloudformation describe-stacks --stack-name $STACK --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo 'không có') |"
    echo "| SNS cspm-alerts (subscription) | $(aws sns list-subscriptions-by-topic --topic-arn arn:aws:sns:us-east-1:$ACC:cspm-alerts --query 'Subscriptions[].SubscriptionArn' --output text 2>/dev/null | sed 's/arn:aws:sns:[^ \t]*/Confirmed/g' || echo 'không có') |"
    echo "| EventBridge rule cspm-high-findings | $(aws events describe-rule --name cspm-high-findings --query State --output text 2>/dev/null || echo 'không có') |"
    echo "| Dashboard CloudWatch CSPM-Prowler | $(aws cloudwatch get-dashboard --dashboard-name CSPM-Prowler --query DashboardName --output text 2>/dev/null || echo 'không có') |"
    echo "| Metric CSPM/Prowler | $(aws cloudwatch list-metrics --namespace CSPM/Prowler --query 'length(Metrics)' --output text 2>/dev/null) metric |"
    echo "| Security Hub CSPM | $(aws securityhub describe-hub --query SubscribedAt --output text 2>/dev/null | sed 's/^/bật từ /' || echo 'tắt') |"
    echo "| Tích hợp findings Prowler | $(aws securityhub list-enabled-products-for-import --output text 2>/dev/null | grep -q product-subscription/prowler/prowler && echo bật || echo chưa bật) |"
    echo "| AWS Config recorder | $(aws configservice describe-configuration-recorder-status --query 'ConfigurationRecordersStatus[0].recording' --output text 2>/dev/null) |"
    echo "| Bucket báo cáo $B: versioning | $(aws s3api get-bucket-versioning --bucket $B --query Status --output text 2>/dev/null) |"
    echo "| Mã hóa EBS mặc định | $(aws ec2 get-ebs-encryption-by-default --query EbsEncryptionByDefault --output text) |"
    echo "| IMDSv2 mặc định cấp tài khoản | $(aws ec2 get-instance-metadata-defaults --query AccountLevel.HttpTokens --output text 2>/dev/null) |"
    echo "| Chặn public S3 cấp tài khoản | $(aws s3control get-public-access-block --account-id $ACC --query 'PublicAccessBlockConfiguration.[BlockPublicAcls,IgnorePublicAcls,BlockPublicPolicy,RestrictPublicBuckets]' --output text 2>/dev/null) |"
    echo "| Runner cspm-prowler-runner | $(aws ec2 describe-instances --filters Name=tag:Name,Values=cspm-prowler-runner Name=instance-state-name,Values=pending,running,stopping,stopped --query 'Reservations[].Instances[].[InstanceId,State.Name,MetadataOptions.HttpTokens]' --output text | tr '\t\n' '  ') |"
    echo; echo "Kiểm thử cảnh báo email (tùy chọn, sẽ có 1 email): bash scripts/tuan2.sh 7 thu"
  } | tee $W/kiem-thu.md
  echo "Chụp: ${P}_t4_kiemthu.png"
}

chiphi(){
  local END; END=$(date -u +%F)
  echo "== Cost Explorer, theo dịch vụ, 01/12/2026 -> $END"
  if aws ce get-cost-and-usage --time-period Start=2026-12-01,End=$END --granularity MONTHLY --metrics UnblendedCost \
       --group-by Type=DIMENSION,Key=SERVICE --output json > $W/chi-phi-ce.json 2> $W/logs/chiphi-err.txt; then
    python3 - $W/chi-phi-ce.json <<'PY' | tee $W/chi-phi.md
import json, sys, collections
t = collections.Counter()
for p in json.load(open(sys.argv[1]))["ResultsByTime"]:
    for g in p["Groups"]: t[g["Keys"][0]] += float(g["Metrics"]["UnblendedCost"]["Amount"])
print("| Dịch vụ | Chi phí (USD) |\n| --- | --- |")
for k, v in t.most_common(): print(f"| {k} | {v:.2f} |")
print(f"| Tổng | {sum(t.values()):.2f} |")
PY
  else
    cat $W/logs/chiphi-err.txt
    echo "Learner Lab chặn Cost Explorer (lỗi ở trên là minh chứng). Lấy chi phí từ trang Learner Lab: ô 'Used \$... of \$...'"
    echo "-> chụp ${P}_t4_chiphi_lab.png, ghi số vào báo cáo kèm ngày giờ chụp."
  fi
  echo; echo "== Tài nguyên tốn phí còn chạy (để ước tính, đối chiếu khi dọn)"; inventory
}

inventory(){
  echo "-- EC2:"; aws ec2 describe-instances --filters Name=instance-state-name,Values=pending,running,stopping,stopped \
     --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`]|[0].Value,InstanceType,State.Name,Tags[?Key==`Project`]|[0].Value]' --output table
  echo "-- EBS volume:"; aws ec2 describe-volumes --query 'Volumes[].[VolumeId,Size,State,Encrypted,Attachments[0].InstanceId,Tags[?Key==`Name`]|[0].Value,Tags[?Key==`Project`]|[0].Value]' --output table
  echo "-- Snapshot của tài khoản:"; aws ec2 describe-snapshots --owner-ids self --query 'Snapshots[].[SnapshotId,VolumeSize,StartTime,Tags[?Key==`Project`]|[0].Value]' --output table
  echo "-- Security Group cspm-*:"; aws ec2 describe-security-groups --filters 'Name=group-name,Values=cspm-*' --query 'SecurityGroups[].[GroupId,GroupName]' --output table
  echo "-- VPC Flow Logs:"; aws ec2 describe-flow-logs --query 'FlowLogs[].[FlowLogId,ResourceId,LogDestination]' --output table
  echo "-- CloudTrail:"; aws cloudtrail describe-trails --query 'trailList[].[Name,S3BucketName,IsMultiRegionTrail]' --output table
  echo "-- Bucket S3:"; aws s3api list-buckets --query 'Buckets[].Name' --output text | tr '\t' '\n' | sed 's/^/   /'
  echo "-- Stack: $(aws cloudformation describe-stacks --stack-name $STACK --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo 'không có')"
  echo "-- Access Analyzer: $(aws accessanalyzer list-analyzers --query 'analyzers[].name' --output text 2>/dev/null)"
  echo "-- Tài nguyên có tag Project=$PROJECT:"
  aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=$PROJECT --query 'ResourceTagMappingList[].ResourceARN' --output text | tr '\t' '\n' | sed 's/^/   /'
}

empty_bucket(){ # xóa mọi object và mọi phiên bản (bucket có versioning)
  local b=$1 n
  aws s3 rm s3://$b --recursive --only-show-errors >/dev/null 2>&1
  while :; do
    aws s3api list-object-versions --bucket $b --max-items 1000 --output json > /tmp/ver.json 2>/dev/null || return 1
    n=$(python3 - /tmp/ver.json /tmp/del.json <<'PY'
import json, sys
try: d = json.load(open(sys.argv[1]))
except Exception: d = {}
o = [{"Key": x["Key"], "VersionId": x["VersionId"]} for k in ("Versions", "DeleteMarkers") for x in (d.get(k) or [])][:1000]
json.dump({"Objects": o, "Quiet": True}, open(sys.argv[2], "w")); print(len(o))
PY
)
    [ "$n" = 0 ] && break
    aws s3api delete-objects --bucket $b --delete file:///tmp/del.json >/dev/null || return 1
    echo "   $b: đã xóa $n phiên bản"
  done
}
del_bucket(){ # del_bucket <bucket>: thử 3 lần (access log có thể về trễ sau khi đã làm rỗng)
  local i; for i in 1 2 3; do
    empty_bucket $1; aws s3api delete-bucket --bucket $1 2>/dev/null && { echo "   đã xóa bucket $1"; return 0; }
    echo "   $1 chưa rỗng (log về trễ), chờ 60 giây rồi thử lại ($i/3)"; sleep 60; done
  warn "Chưa xóa được $1. Chạy lại 'don' sau ít phút."; return 1
}

don(){
  [ "$WHERE" = cloudshell ] || { echo "Chạy 'don' trên CloudShell, không chạy trên runner (bước 1 sẽ xóa chính runner)."; return 1; }
  ls $W/final.csv >/dev/null 2>&1 || warn "Chưa thấy $W/final.csv: nhớ quét cuối và lấy số liệu TRƯỚC khi dọn."
  echo "GIỮ: bucket $B (đến sau phản biện 04/01/2027), cấu hình cấp tài khoản (mã hóa EBS mặc định, IMDSv2 mặc định, chặn public S3)."
  echo
  echo "== 1) EC2 thử và runner"
  local I; I=$(aws ec2 describe-instances --filters Name=tag:Project,Values=$PROJECT Name=instance-state-name,Values=pending,running,stopping,stopped \
       --query 'Reservations[].Instances[].InstanceId' --output text)
  [ -n "$I" ] && aws ec2 describe-instances --instance-ids $I --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`]|[0].Value,State.Name]' --output table
  if [ -n "$I" ] && ask "Terminate $I?"; then
    aws ec2 terminate-instances --instance-ids $I --query 'TerminatingInstances[].[InstanceId,CurrentState.Name]' --output text
    aws ec2 wait instance-terminated --instance-ids $I && ok "Đã terminate"; else echo "   bỏ qua / không có"; fi
  echo; echo "== 2) EBS volume còn lại của dự án (gồm volume mã hóa tạo ở tuần 3, ổ gốc thay thế không tự xóa)"
  local V; V=$(aws ec2 describe-volumes --filters Name=status,Values=available --output json | python3 -c '
import json, sys
for v in json.load(sys.stdin)["Volumes"]:
    t = {x["Key"]: x["Value"] for x in v.get("Tags") or []}
    if t.get("Project") == sys.argv[1] or t.get("Name", "").startswith("cspm-"): print(v["VolumeId"])' $PROJECT | xargs)
  [ -n "$V" ] && aws ec2 describe-volumes --volume-ids $V --query 'Volumes[].[VolumeId,Size,Encrypted,Tags[?Key==`Name`]|[0].Value]' --output table
  if [ -n "$V" ] && ask "Xóa các volume trên?"; then for x in $V; do aws ec2 delete-volume --volume-id $x && echo "   đã xóa $x"; done; else echo "   bỏ qua / không có"; fi
  local SN; SN=$(aws ec2 describe-snapshots --owner-ids self --filters Name=tag:Project,Values=$PROJECT --query 'Snapshots[].SnapshotId' --output text)
  if [ -n "$SN" ] && ask "Xóa snapshot dự án $SN?"; then for x in $SN; do aws ec2 delete-snapshot --snapshot-id $x && echo "   đã xóa $x"; done; fi
  echo; echo "== 3) Security Group cspm-* (cspm-bad-sg, cspm-runner-sg)"
  local G; G=$(aws ec2 describe-security-groups --filters 'Name=group-name,Values=cspm-*' --query 'SecurityGroups[].GroupId' --output text)
  if [ -n "$G" ] && ask "Xóa SG $G?"; then for x in $G; do aws ec2 delete-security-group --group-id $x && echo "   đã xóa $x"; done; else echo "   bỏ qua / không có"; fi
  echo; echo "== 4) VPC Flow Logs (lỗi 9, ghi vào bucket báo cáo)"
  local FL; FL=$(aws ec2 describe-flow-logs --query "FlowLogs[?contains(LogDestination||'','$B') || Tags[?Key=='Project'&&Value=='$PROJECT']].FlowLogId" --output text)
  if [ -n "$FL" ] && ask "Xóa flow log $FL? (log cũ vẫn nằm trong $B/flowlogs/)"; then aws ec2 delete-flow-logs --flow-log-ids $FL --output text; else echo "   bỏ qua / không có"; fi
  echo; echo "== 5) CloudTrail cspm-trail (lỗi 13; 5 FAIL mới tuần 3 thuộc trail này)"
  if aws cloudtrail get-trail-status --name cspm-trail >/dev/null 2>&1 && ask "Xóa trail cspm-trail?"; then
    aws cloudtrail stop-logging --name cspm-trail; aws cloudtrail delete-trail --name cspm-trail && ok "Đã xóa cspm-trail"; else echo "   bỏ qua / không có"; fi
  echo; echo "== 6) Bucket thử $TB"
  if aws s3api head-bucket --bucket $TB 2>/dev/null && ask "Xóa bucket $TB (cả mọi phiên bản)?"; then del_bucket $TB; else echo "   bỏ qua / không có"; fi
  echo; echo "== 7) Tắt S3 access logging của các bucket còn giữ (đang ghi về $ARCH, sắp xóa)"
  local X; for X in $(aws s3api list-buckets --query 'Buckets[].Name' --output text); do
    T=$(aws s3api get-bucket-logging --bucket $X --query LoggingEnabled.TargetBucket --output text 2>/dev/null)
    case "$T" in cspm-archive-*|cspm-logs-*) if ask "   $X đang ghi log về $T. Tắt?"; then aws s3api put-bucket-logging --bucket $X --bucket-logging-status '{}' && echo "   đã tắt"; fi;; esac
  done
  echo; echo "== 8) Stack $STACK (bucket $ARCH, SNS cspm-alerts, rule + alarm cspm-high-findings, dashboard CSPM-Prowler)"
  echo "   Chỉ xóa SAU KHI đã chụp dashboard và kiểm thử cảnh báo."
  if aws cloudformation describe-stacks --stack-name $STACK >/dev/null 2>&1 && ask "Xóa stack $STACK?"; then
    for X in $ARCH cspm-logs-$ACC; do aws s3api head-bucket --bucket $X 2>/dev/null && del_bucket $X; done
    aws cloudformation delete-stack --stack-name $STACK
    aws cloudformation wait stack-delete-complete --stack-name $STACK && ok "Đã xóa stack $STACK" || warn "Stack chưa xóa xong: xem CloudFormation > Events"
    aws cloudwatch delete-dashboards --dashboard-names CSPM-Prowler 2>/dev/null
  else echo "   bỏ qua / không có"; fi
  echo; echo "== 9) IAM Access Analyzer cspm-analyzer (nếu có)"
  if aws accessanalyzer get-analyzer --analyzer-name cspm-analyzer >/dev/null 2>&1 && ask "Xóa cspm-analyzer?"; then aws accessanalyzer delete-analyzer --analyzer-name cspm-analyzer && echo "   đã xóa"; else echo "   không có"; fi
  echo; echo "== Còn lại có tag Project=$PROJECT (chỉ nên còn bucket $B; Tag Editor có thể trễ vài phút)"
  aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=$PROJECT --query 'ResourceTagMappingList[].ResourceARN' --output text | tr '\t' '\n'
  echo "Metric CloudWatch CSPM/Prowler không xóa được bằng lệnh, tự hết hạn và không tính phí lưu trữ."
  echo "Tiếp theo: bash scripts/tuan4.sh ds sau (chụp ${P}_t4_don_sau.png) + Tag Editor lọc Project=$PROJECT (${P}_t4_tag_editor.png)."
  echo "Tắt Security Hub/Config là bước riêng: bash scripts/tuan4.sh tat"
}

tat(){
  echo "Sau bước này KHÔNG còn chụp lại được điểm Security Hub CSPM / CIS. Đã có ${P}_t4_diem_console.png chưa?"
  if aws securityhub describe-hub >/dev/null 2>&1 && ask "Tắt Security Hub CSPM?"; then aws securityhub disable-security-hub && ok "Đã tắt Security Hub CSPM"; fi
  local R; for R in $(aws configservice describe-configuration-recorders --query 'ConfigurationRecorders[].name' --output text); do
    ask "Dừng AWS Config recorder $R?" && aws configservice stop-configuration-recorder --configuration-recorder-name $R && ok "Đã dừng $R"; done
  echo "Bucket config-bucket-$ACC (nếu có) do Config tạo, giữ lại cùng bucket báo cáo hoặc xóa trên console."
}

run(){ # run <tên> <hàm> [đối số]: log + worklog + sao lưu S3
  local key=$1 log=$W/logs/$1.txt s m rc; shift; s=$(date +%s)
  echo ">>> $key"; ( evidence; "$@" ) 2>&1 | tee $log; rc=${PIPESTATUS[0]}
  grep -E 'AccessDenied|not authorized to perform|UnauthorizedOperation' $log | sort -u > $W/logs/$key-accessdenied.txt
  [ -s $W/logs/$key-accessdenied.txt ] && warn "Có dòng bị LabRole từ chối: $W/logs/$key-accessdenied.txt (ghi vào báo cáo)" || rm -f $W/logs/$key-accessdenied.txt
  m=$(( ($(date +%s)-s+59)/60 ))
  if [ $rc -eq 0 ]; then
    TZ=Asia/Ho_Chi_Minh date '+%d/%m/%Y %H:%M' > $W/done/$key
    [ -f $W/worklog.csv ] || echo "Ngày giờ,Thành viên,Bước,Phút chạy,Nơi chạy,Log" > $W/worklog.csv
    echo "$(cat $W/done/$key),$PERSON,$key,$m,$WHERE,$log" >> $W/worklog.csv
    echo ">>> XONG $key sau $m phút."
  else echo ">>> $key CHƯA XONG (mã lỗi $rc)."; fi
  aws s3 cp $W s3://$B/tuan4/$OWNER/$WHERE/ --recursive --only-show-errors
  return $rc
}

keo(){ # kéo kết quả chạy trên runner (ec2) về CloudShell, gộp worklog
  aws s3 cp s3://$B/tuan4/$OWNER/ec2/ $W/ --recursive --only-show-errors --exclude worklog.csv --exclude 'done/*' || return 1
  aws s3 cp s3://$B/tuan4/$OWNER/ec2/worklog.csv /tmp/wl-ec2.csv --only-show-errors 2>/dev/null && {
    [ -f $W/worklog.csv ] || head -1 /tmp/wl-ec2.csv > $W/worklog.csv
    tail -n +2 /tmp/wl-ec2.csv | while IFS= read -r l; do grep -qxF "$l" $W/worklog.csv || echo "$l" >> $W/worklog.csv; done; }
  aws s3 cp s3://$B/tuan4/$OWNER/ec2/done/ $W/done/ --recursive --only-show-errors
  ls -la $W
}

case "$1" in
  check|quet|cis|diem|sosanh|kiemthu|chiphi|don|tat) run $1 $1;;
  ds)     k=${2:-truoc}; run ds-$k inventory; echo ">>> Chụp ảnh: ${P}_t4_don_${k}.png";;
  keo)    keo;;
  status) for k in check quet cis diem sosanh kiemthu chiphi ds-truoc don ds-sau tat; do printf "%-10s %s\n" $k "$(cat $W/done/$k 2>/dev/null || echo '-')"; done;;
  pack)   Z=~/tuan4-$OWNER.zip; rm -f $Z; (command -v zip >/dev/null && zip -qr $Z $W) || { Z=~/tuan4-$OWNER.tar.gz; tar czf $Z $W; }
          echo "Đã nén: $Z. CloudShell: Actions > Download file, đường dẫn ${Z/$HOME/\/home\/cloudshell-user}";;
  *) sed -n 2,22p "$0";;
esac
