#!/usr/bin/env bash
# Tuần 3: sửa lỗi có minh chứng FAIL trước / PASS sau, đưa findings Prowler vào Security Hub CSPM,
# dashboard, quét lại toàn bộ để chứng minh điểm tăng. Mỗi bước in khối MINH CHỨNG, ghi log, ghi worklog,
# sao lưu lên s3://<bucket báo cáo>/tuan3/<MSSV>/.
#
# Đứng ở thư mục repo rồi chạy (Khang: export OWNER=24110238 trước):
#   bash scripts/tuan3.sh check          kiểm tra tiền điều kiện, tìm lại tài nguyên thử
#   bash scripts/tuan3.sh truoc          quét riêng các check của mình -> FAIL trước (10-15 phút)
#   bash scripts/tuan3.sh xem truoc <n>  in kết quả của lỗi số n -> chụp ảnh FAIL
#   bash scripts/tuan3.sh sh truoc       đưa findings Prowler vào Security Hub, tạo insight, đẩy metric CloudWatch
#   bash scripts/tuan3.sh sua <n>        chạy remediate.sh <n> (Duy: 1 3 4 15 13 7; Khang: 14 6 7 8 17 9)
#   bash scripts/tuan3.sh sau            quét lại riêng các check sau khi sửa
#   bash scripts/tuan3.sh xem sau <n>    in kết quả của lỗi số n -> chụp ảnh PASS
#   bash scripts/tuan3.sh bang           bảng trước/sau từng lỗi (FAIL -> PASS), dùng cho báo cáo
#   bash scripts/tuan3.sh lab            thử 2 lỗi IAM "Learner Lab chặn" để có log thật
#   bash scripts/tuan3.sh full           quét lại toàn bộ (after-fix), so với baseline, đẩy metric
#   bash scripts/tuan3.sh sh sau         đưa findings sau khi sửa vào Security Hub (finding đã hết lỗi tự lưu trữ)
#   bash scripts/tuan3.sh diem           điểm Security Hub CSPM hiện tại (chạy lại sau 12-24 giờ)
#   bash scripts/tuan3.sh status | pack
cd "$(dirname "$0")/.." || exit 1
source scripts/common.sh
W=reports/tuan3; mkdir -p $W/logs $W/done
case $OWNER in
  24110181) PERSON="Lê Quang Duy"; WANT=338057626643; MINE="1 3 4 15 13 7"; P=d;;
  24110238) PERSON="Bùi Sĩ Khang"; WANT=967702631932; MINE="14 6 7 8 17 9"; P=k;;
  *) PERSON=$OWNER; WANT=""; MINE="";;
esac
declare -A CHK=(
 [1]="ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22 ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_3389 ec2_instance_port_ssh_exposed_to_internet ec2_instance_port_rdp_exposed_to_internet"
 [2]="ec2_securitygroup_default_restrict_traffic"
 [3]="ec2_instance_imdsv2_enabled"
 [4]="ec2_ebs_default_encryption"
 [5]="s3_bucket_level_public_access_block"
 [6]="s3_account_level_public_access_blocks"
 [7]="s3_bucket_object_versioning"
 [8]="s3_bucket_secure_transport_policy"
 [9]="vpc_flow_logs_enabled"
 [12]="accessanalyzer_enabled"
 [13]="cloudtrail_multi_region_enabled cloudtrail_log_file_validation_enabled"
 [14]="ec2_instance_account_imdsv2_enabled"
 [15]="ec2_ebs_volume_encryption"
 [16]="ec2_ebs_snapshot_account_block_public_access"
 [17]="s3_bucket_server_access_logging_enabled"
)
declare -A NAME=(
 [1]="Gỡ cổng 22/3389 mở cho Internet" [2]="Khóa SG default" [3]="Bắt buộc IMDSv2 trên EC2" [4]="Bật mã hóa EBS mặc định"
 [5]="Public access block bucket thử" [6]="Chặn public S3 cấp tài khoản" [7]="Bật versioning bucket (gồm bucket báo cáo)"
 [8]="Ép HTTPS cho bucket" [9]="Bật VPC Flow Logs" [12]="Bật IAM Access Analyzer" [13]="Tạo CloudTrail đa Region"
 [14]="IMDSv2 mặc định cấp tài khoản" [15]="Mã hóa EBS volume" [16]="Chặn public snapshot EBS" [17]="Bật S3 server access logging"
)
ok(){ echo "  [OK]     $*"; }; warn(){ echo "  [CHÚ Ý]  $*"; }
need_prowler(){ source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null || { echo "Chưa có Prowler trong phiên này. Chạy: bash scripts/install-cloudshell.sh && source /tmp/prowler-path.sh"; return 1; }; }
mine(){ echo "${*:-$MINE}"; }

check(){
  A=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) || { warn "Không lấy được credentials: bấm Start Lab rồi mở lại CloudShell."; return 1; }
  [ -z "$WANT" ] || [ "$A" = "$WANT" ] && ok "Account $A khớp OWNER=$OWNER ($PERSON)" || warn "Account $A không khớp OWNER=$OWNER. Sửa: export OWNER=..."
  echo "  Lỗi của bạn: $MINE"
  aws s3api head-bucket --bucket $B 2>/dev/null && ok "Bucket báo cáo $B có" || warn "Không thấy bucket $B"
  aws s3api head-bucket --bucket cspm-archive-$ACC 2>/dev/null && ok "Bucket cspm-archive-$ACC có (nhận log trail, access log)" || warn "Không thấy cspm-archive-$ACC: lỗi 13, 17 sẽ tạo cspm-logs-$ACC"
  aws securityhub describe-hub --query HubArn --output text >/dev/null 2>&1 && ok "Security Hub CSPM đang bật" || warn "Security Hub CSPM chưa bật"
  aws securityhub list-enabled-products-for-import --query 'ProductSubscriptions' --output text | grep -q prowler && ok "Đã bật nhận findings Prowler" || warn "Chưa bật nhận findings Prowler (bước 'sh truoc' sẽ bật)"
  S=$(aws configservice describe-configuration-recorder-status --query 'ConfigurationRecordersStatus[0].recording' --output text 2>/dev/null)
  [ "$S" = True ] && ok "AWS Config đang ghi" || warn "AWS Config: $S (Security Hub cần Config để chấm điểm lại)"
  SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=cspm-bad-sg --query 'SecurityGroups[0].GroupId' --output text 2>/dev/null)
  I=$(aws ec2 describe-instances --filters Name=tag:Name,Values=cspm-target Name=instance-state-name,Values=running,stopped --query 'Reservations[0].Instances[0].[InstanceId,State.Name]' --output text 2>/dev/null)
  R=$(aws ec2 describe-instances --filters Name=tag:Name,Values=cspm-prowler-runner Name=instance-state-name,Values=running,stopped --query 'Reservations[0].Instances[0].[InstanceId,State.Name]' --output text 2>/dev/null)
  echo "  Tài nguyên thử: cspm-bad-sg=$SG | cspm-target=$I | runner=$R"
  echo "  Volume chưa mã hóa: $(aws ec2 describe-volumes --filters Name=encrypted,Values=false --query 'Volumes[].VolumeId' --output text)"
  [ -f test-resources.env ] && ok "Có test-resources.env" || warn "Không có test-resources.env: remediate.sh tự tìm theo tên (cspm-bad-sg, cspm-target)"
  source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null && ok "Prowler $(prowler -v 2>/dev/null | tail -1)" || warn "Chưa có Prowler: bash scripts/install-cloudshell.sh && source /tmp/prowler-path.sh"
  F=$(df -m ~ | awk 'NR==2{print $4}'); [ "$F" -gt 200 ] && ok "Home còn ${F} MB" || warn "Home chỉ còn ${F} MB"
}

scan(){ # scan truoc|sau: quét riêng các check của các lỗi của mình
  need_prowler || return 1
  local L="" n; for n in $MINE; do L="$L ${CHK[$n]}"; done
  echo "Quét riêng $(echo $L | wc -w) check của lỗi: $MINE"
  rm -rf /tmp/out-t3-$1
  prowler aws -f us-east-1 --checks $L -M csv html -o /tmp/out-t3-$1 -F tuan3-$1-$OWNER --no-banner 2>&1 | tail -25
  cp /tmp/out-t3-$1/tuan3-$1-$OWNER.csv $W/$1.csv || return 1
  aws s3 cp /tmp/out-t3-$1/ s3://$B/tuan3/$OWNER/scan-$1/ --recursive --only-show-errors
  echo "Báo cáo HTML: s3://$B/tuan3/$OWNER/scan-$1/tuan3-$1-$OWNER.html"
  for n in $MINE; do show $1 $n | tail -1; done
}

show(){ # show truoc|sau <n>: in kết quả của một lỗi
  [ -s $W/$1.csv ] || { echo "Chưa có $W/$1.csv. Chạy: bash scripts/tuan3.sh $1"; return 1; }
  python3 - $W/$1.csv "$2" "${NAME[$2]}" "$1" ${CHK[$2]} <<'PY'
import csv, sys
path, n, name, when, checks = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]
rows = [r for r in csv.DictReader(open(path, encoding="utf-8"), delimiter=";") if r["CHECK_ID"] in checks]
print(f"Lỗi số {n}: {name}  ({'TRƯỚC khi sửa' if when == 'truoc' else 'SAU khi sửa'})")
for r in rows:
    res = r["RESOURCE_UID"].split(":")[-1].split("/")[-1] or r["RESOURCE_UID"]
    print(f"  {r['STATUS']:5} {r['SEVERITY']:8} {r['CHECK_ID'][:58]:58} {res[:40]}")
c = {s: sum(r["STATUS"] == s for r in rows) for s in ("FAIL", "PASS")}
print(f"=> Lỗi {n}: {c['FAIL']} FAIL, {c['PASS']} PASS")
PY
}

table(){ # bảng trước/sau cho báo cáo
  [ -s $W/truoc.csv ] && [ -s $W/sau.csv ] || { echo "Cần chạy cả 'truoc' và 'sau' trước."; return 1; }
  python3 - $W/truoc.csv $W/sau.csv "$MINE" "$(for n in $MINE; do echo "$n|${NAME[$n]}|${CHK[$n]}"; done)" <<'PY' | tee $W/bang-truoc-sau.md
import csv, sys
def load(p): return list(csv.DictReader(open(p, encoding="utf-8"), delimiter=";"))
b, a = load(sys.argv[1]), load(sys.argv[2])
print("| Lỗi số | Việc sửa | Check | FAIL trước | FAIL sau | PASS sau |\n| --- | --- | --- | --- | --- | --- |")
tb = ta = 0
for line in sys.argv[4].splitlines():
    n, name, checks = line.split("|"); checks = checks.split()
    fb = sum(r["STATUS"] == "FAIL" for r in b if r["CHECK_ID"] in checks)
    fa = sum(r["STATUS"] == "FAIL" for r in a if r["CHECK_ID"] in checks)
    pa = sum(r["STATUS"] == "PASS" for r in a if r["CHECK_ID"] in checks)
    tb += fb; ta += fa
    print(f"| {n} | {name} | {'<br>'.join(checks)} | {fb} | {fa} | {pa} |")
print(f"| Tổng | | | {tb} | {ta} | |")
still = [(r["CHECK_ID"], r["RESOURCE_UID"]) for r in a if r["STATUS"] == "FAIL"]
if still:
    print("\nCòn FAIL sau khi sửa (ghi lý do trong báo cáo):")
    for c, u in still: print(f"- {c}: {u}")
PY
}

sh_import(){ # sh truoc|sau: findings Prowler -> Security Hub CSPM, insight, metric CloudWatch
  need_prowler || return 1
  local PA=arn:aws:securityhub:us-east-1::product/prowler/prowler
  aws securityhub list-enabled-products-for-import --output text | grep -q product/prowler/prowler || {
    echo "== Bật tích hợp Prowler trong Security Hub CSPM"
    aws securityhub enable-import-findings-for-product --product-arn $PA; }
  aws securityhub list-enabled-products-for-import --output text | grep prowler
  # Rule cspm-high-findings sẽ gửi 1 email cho MỖI finding HIGH/CRITICAL mới -> tạm tắt khi nhập hàng loạt
  aws events disable-rule --name cspm-high-findings 2>/dev/null && echo "Tạm tắt rule cspm-high-findings để không nhận hàng chục email."
  echo "== Quét và gửi finding FAIL lên Security Hub (Prowler tự lưu trữ finding cũ không còn lỗi) – 10-30 phút"
  rm -rf /tmp/out-sh-$1
  prowler aws -f us-east-1 --security-hub --send-sh-only-fails -M csv -o /tmp/out-sh-$1 -F sh-$1-$OWNER --no-banner 2>&1 | grep -iE 'security hub|sent|archiv|error|denied' | tail -15
  aws events enable-rule --name cspm-high-findings 2>/dev/null && echo "Đã bật lại rule cspm-high-findings."
  cp /tmp/out-sh-$1/sh-$1-$OWNER.csv $W/full-$1.csv 2>/dev/null
  aws s3 cp /tmp/out-sh-$1/ s3://$B/tuan3/$OWNER/sh-$1/ --recursive --only-show-errors
  echo "== Insight trên Security Hub: 'CSPM-Prowler: FAIL theo mức độ'"
  IN=$(aws securityhub get-insights --query "Insights[?Name=='CSPM-Prowler: FAIL theo muc do'].InsightArn" --output text)
  [ -n "$IN" ] || IN=$(aws securityhub create-insight --name "CSPM-Prowler: FAIL theo muc do" --group-by-attribute SeverityLabel \
     --filters '{"ProductName":[{"Value":"Prowler","Comparison":"EQUALS"}],"RecordState":[{"Value":"ACTIVE","Comparison":"EQUALS"}],"ComplianceStatus":[{"Value":"FAILED","Comparison":"EQUALS"}]}' --query InsightArn --output text)
  sleep 20; aws securityhub get-insight-results --insight-arn "$IN" --query 'InsightResults.ResultValues' --output table
  echo "Mở console: Security Hub CSPM > Insights > Custom insights > CSPM-Prowler: FAIL theo muc do (chụp ảnh)."
  echo "== Đẩy số FAIL theo mức độ lên CloudWatch (dashboard CSPM-Prowler)"
  [ -s $W/full-$1.csv ] && bash scripts/publish-metrics.sh $W/full-$1.csv
}

lab(){ # thử thật 2 thao tác IAM bị nghi Learner Lab chặn, lưu log
  echo "== 1) Đặt password policy (iam_password_policy_*)"
  aws iam update-account-password-policy --minimum-password-length 14 --require-uppercase-characters --require-lowercase-characters \
    --require-numbers --require-symbols --password-reuse-prevention 24 2>&1 | tee $W/logs/lab-password-policy.txt
  [ -s $W/logs/lab-password-policy.txt ] || { echo "Lệnh chạy được: password policy ĐÃ SỬA, chuyển lỗi sang 'Sửa được'."; aws iam get-account-password-policy; }
  echo "== 2) Tạo role hỗ trợ (iam_support_role_created)"
  aws iam create-role --role-name cspm-support-role --assume-role-policy-document "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::$ACC:root\"},\"Action\":\"sts:AssumeRole\"}]}" \
    --tags Key=Project,Value=$PROJECT Key=Owner,Value=$OWNER --query Role.Arn --output text 2>&1 | tee $W/logs/lab-create-role.txt
  grep -q '^arn:aws:iam::' $W/logs/lab-create-role.txt && { echo "Tạo được role (đề bài không cho tạo IAM role) -> xóa ngay."; aws iam delete-role --role-name cspm-support-role; }
  echo "Dòng AccessDenied ở trên là bằng chứng 'Learner Lab chặn' cho báo cáo."
}

full(){ # quét lại toàn bộ sau khi sửa, so với baseline tuần 2
  need_prowler || return 1
  bash scripts/run-scan.sh after-fix || return 1
  WHERE=cloudshell; [ -z "$AWS_EXECUTION_ENV" ] && WHERE=ec2
  NEW=/tmp/out-after-fix-$WHERE/after-fix-$WHERE.csv
  if [ "$OWNER" = 24110181 ]; then OLD=s3://$B/baseline/ec2/baseline-ec2.csv; else OLD=s3://$B/baseline-tuan2/cloudshell/baseline-tuan2-cloudshell.csv; fi
  aws s3 cp $OLD $W/baseline.csv --only-show-errors || { echo "Không tải được $OLD"; return 1; }
  cp $NEW $W/after-fix.csv
  python3 scripts/summarize.py $W/after-fix.csv; rm -f findings-classify.csv
  echo; echo "== Trước (baseline tuần 2) / Sau (after-fix)"; python3 scripts/summarize.py $W/baseline.csv $W/after-fix.csv | tee $W/so-sanh-baseline-afterfix.txt
  bash scripts/publish-metrics.sh $W/after-fix.csv
  echo "Dashboard: CloudWatch > Dashboards > CSPM-Prowler (chụp ảnh, có cả lần trước và sau)."
}

diem(){
  echo "== Điểm Security Hub CSPM theo chuẩn (Security standards trên console có % chính xác)"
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
  echo "Chụp: Security Hub CSPM > Summary và Security standards. So với tuần 2: Duy 81% / CIS 5.0.0 42%; Khang 82%."
}

run(){ # run <tên> <hàm> [đối số]: log + worklog + sao lưu
  local key=$1 log=$W/logs/$1.txt s m rc; shift; s=$(date +%s)
  echo ">>> $key"; ( evidence; "$@" ) 2>&1 | tee $log; rc=${PIPESTATUS[0]}
  grep -E 'AccessDenied|not authorized to perform|UnauthorizedOperation' $log | sort -u > $W/logs/$key-accessdenied.txt
  [ -s $W/logs/$key-accessdenied.txt ] && warn "Có dòng bị LabRole từ chối: $W/logs/$key-accessdenied.txt (ghi vào báo cáo)" || rm -f $W/logs/$key-accessdenied.txt
  m=$(( ($(date +%s)-s+59)/60 ))
  if [ $rc -eq 0 ]; then
    TZ=Asia/Ho_Chi_Minh date '+%d/%m/%Y %H:%M' > $W/done/$key
    [ -f $W/worklog.csv ] || echo "Ngày giờ,Thành viên,Bước,Phút chạy,Log" > $W/worklog.csv
    echo "$(cat $W/done/$key),$PERSON,$key,$m,$log" >> $W/worklog.csv
    echo ">>> XONG $key sau $m phút."
  else echo ">>> $key CHƯA XONG (mã lỗi $rc)."; fi
  aws s3 cp $W s3://$B/tuan3/$OWNER/ --recursive --only-show-errors --exclude "*.csv" && aws s3 cp $W s3://$B/tuan3/$OWNER/ --recursive --only-show-errors --exclude "*" --include "*.csv"
  return $rc
}

case "$1" in
  check)  run check check;;
  truoc|sau) run scan-$1 scan $1;;
  xem)    ( evidence; show "$2" "$3" ) 2>&1 | tee $W/logs/xem-$2-$3.txt; echo ">>> Chụp ảnh: ${P}_t3_loi${3}_${2}.png";;
  sua)    shift; for n in "$@"; do run sua-$n bash scripts/remediate.sh $n; echo ">>> Chụp ảnh: ${P}_t3_loi${n}_lenh_sua.png"; done;;
  bang)   table;;
  sh)     run sh-$2 sh_import $2;;
  lab)    run lab lab;;
  full)   run full full;;
  diem)   run diem diem;;
  status) for k in check scan-truoc sh-truoc $(for n in $MINE; do echo sua-$n; done) scan-sau full sh-sau diem lab; do printf "%-12s %s\n" $k "$(cat $W/done/$k 2>/dev/null || echo '-')"; done;;
  pack)   Z=~/tuan3-$OWNER.zip; rm -f $Z; (command -v zip >/dev/null && zip -qr $Z $W) || { Z=~/tuan3-$OWNER.tar.gz; tar czf $Z $W; }
          echo "Đã nén: $Z. Tải về: Actions > Download file, đường dẫn ${Z/$HOME/\/home\/cloudshell-user}";;
  *) sed -n 2,20p "$0";;
esac
