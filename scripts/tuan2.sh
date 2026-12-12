#!/usr/bin/env bash
# Tuần 2: chạy theo mạch. Mỗi việc: in khối MINH CHỨNG, ghi log, báo AccessDenied,
# đánh dấu đã xong (chạy lại không làm lại), tự ghi worklog, đồng bộ kết quả lên S3.
# Không sửa script tuần 1; chỉ gọi lại summarize.py, compare.py, securityhub-export.sh, run-scan.sh.
#
# Đứng ở ~/cspm-prowler rồi chạy:
#   bash scripts/tuan2.sh check     kiểm tra tiền điều kiện (chạy đầu mỗi phiên)
#   bash scripts/tuan2.sh 5         Duy: bật CIS 5.0.0 trên Security Hub CSPM (làm trước, chờ đến 24 giờ)
#   bash scripts/tuan2.sh A         Duy: mạch A = việc 1, 2, 3 (tải baseline, so sánh, đối chiếu FSBP)
#   bash scripts/tuan2.sh B         Duy: mạch B = việc 6, 7 (sau khi bật CIS khoảng 24 giờ)
#   bash scripts/tuan2.sh 7 thu     Duy: gửi 1 finding thử để kiểm chứng cảnh báo (tự chuyển RESOLVED)
#   bash scripts/tuan2.sh K         Khang (export OWNER=24110238): việc 4 kiểm tra tag, việc 8 quét lại baseline
#   bash scripts/tuan2.sh <số> lai  chạy lại một việc đã xong
#   bash scripts/tuan2.sh status    xem việc nào đã xong
#   bash scripts/tuan2.sh pack      nén kết quả thành ~/tuan2-<MSSV>.zip để tải về gửi Claude
cd "$(dirname "$0")/.." || exit 1
source scripts/common.sh
W=reports/tuan2; BL=$HOME/baseline
mkdir -p $W/logs $W/done
case $OWNER in 24110181) PERSON="Lê Quang Duy"; WANT=338057626643;; 24110238) PERSON="Bùi Sĩ Khang"; WANT=967702631932;; *) PERSON=$OWNER; WANT="";; esac
CIS_ARN=arn:aws:securityhub:us-east-1::standards/cis-aws-foundations-benchmark/v/5.0.0
CIS_STD=standards/cis-aws-foundations-benchmark/v/5.0.0
EC2CSV=$BL/ec2/baseline-ec2.csv; CSCSV=$BL/cloudshell/baseline-cloudshell.csv
ok(){ echo "  [OK]     $*"; }; warn(){ echo "  [CHÚ Ý]  $*"; }

# Tên ảnh gợi ý cho từng việc (lưu vào evidence/tuan2/<người>-<account>/)
if [ "$OWNER" = 24110238 ]; then declare -A SHOT=(
 [check]="k03_kiem_tra_tien_dieu_kien.png"
 [4]="k04_kiem_tra_tag_tai_nguyen.png"
 [8]="k05_baseline_tuan2_minh_chung.png, k06_baseline_tuan2_fail_theo_muc_do.png (+ k07_securityhub_summary_co_diem.png chụp trên console)" )
else declare -A SHOT=(
 [check]="d23_kiem_tra_tien_dieu_kien.png"
 [5]="d24_bat_cis_5.0.0.png"
 [1]="d25_tai_baseline_findings_classify.png"
 [2]="d26_so_sanh_cloudshell_ec2.png (+ d27_accessdenied_hai_ben.png)"
 [3]="d28_doi_chieu_prowler_securityhub.png"
 [6]="d29_cis_5.0_prowler_va_securityhub.png (+ d30_securityhub_cis_5.0.0_diem.png chụp trên console)"
 [7]="d31_canh_bao_rule_alarm.png (+ d32_email_canh_bao_sns.png chụp hộp thư)" )
fi
declare -A TITLE=(
 [5]="Bật CIS AWS Foundations Benchmark 5.0.0 trên Security Hub CSPM"
 [1]="Tải báo cáo baseline từ S3, tạo findings-classify.csv"
 [2]="So sánh lần quét CloudShell và EC2, đếm AccessDenied"
 [3]="Đối chiếu Prowler với Security Hub CSPM theo control FSBP"
 [4]="Kiểm tra tag Project, Owner của tài nguyên"
 [6]="Đối chiếu Prowler và Security Hub theo CIS 5.0"
 [7]="Kiểm chứng luồng cảnh báo EventBridge, SNS, CloudWatch"
 [8]="Quét lại baseline tài khoản phụ"
)

need_baseline(){ [ -s "$EC2CSV" ] && [ -s "$CSCSV" ] || { echo "Chưa có file baseline trong $BL. Chạy việc 1 trước: bash scripts/tuan2.sh 1"; return 1; }; }
need_prowler(){ source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null || { echo "Phiên CloudShell mới chưa có Prowler. Chạy: bash scripts/install-cloudshell.sh && source /tmp/prowler-path.sh"; return 1; }; }

check(){
  evidence
  A=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) || { warn "Không lấy được credentials: Learner Lab đã hết phiên? Bấm Start Lab rồi mở lại CloudShell."; return 1; }
  [ -z "$WANT" ] || [ "$A" = "$WANT" ] && ok "Account $A khớp OWNER=$OWNER ($PERSON)" || warn "Account $A không khớp OWNER=$OWNER. Kiểm tra lại: export OWNER=..."
  aws s3api head-bucket --bucket $B 2>/dev/null && ok "Bucket $B có" || warn "Không thấy bucket $B"
  aws s3 ls s3://$B/baseline/ --recursive | grep -q 'baseline-.*\.csv' && ok "Có file baseline trên S3" || warn "Chưa thấy file baseline CSV trên S3"
  aws securityhub describe-hub --query HubArn --output text >/dev/null 2>&1 && ok "Security Hub CSPM đang bật" || warn "Security Hub CSPM chưa bật hoặc bị chặn"
  S=$(aws configservice describe-configuration-recorder-status --query 'ConfigurationRecordersStatus[0].[recording,lastStatus]' --output text 2>/dev/null)
  [[ "$S" == True* ]] && ok "AWS Config đang ghi ($S)" || warn "AWS Config: $S"
  aws securityhub get-enabled-standards --query "StandardsSubscriptions[?StandardsArn=='$CIS_ARN'].StandardsStatus" --output text | grep -q . && ok "CIS 5.0.0 đã bật" || warn "CIS 5.0.0 chưa bật (việc 5)"
  source /tmp/prowler-path.sh 2>/dev/null; command -v prowler >/dev/null && ok "Prowler $(prowler -v 2>/dev/null | tail -1)" || warn "Chưa có Prowler trong phiên này (chỉ cần cho việc 6, 8): bash scripts/install-cloudshell.sh"
  F=$(df -m ~ | awk 'NR==2{print $4}'); [ "$F" -gt 200 ] && ok "Home còn ${F} MB" || warn "Home chỉ còn ${F} MB, xóa bớt file cũ"
}

v5(){
  aws securityhub describe-standards --query "Standards[?StandardsArn=='$CIS_ARN'].Name" --output text | grep -q . || { echo "Region này không có CIS 5.0.0. Các chuẩn CIS hiện có:"; aws securityhub describe-standards --query "Standards[?contains(StandardsArn,'cis')].StandardsArn" --output text; return 1; }
  if aws securityhub get-enabled-standards --query "StandardsSubscriptions[?StandardsArn=='$CIS_ARN']" --output text | grep -q .; then echo "CIS 5.0.0 đã bật từ trước."
  else aws securityhub batch-enable-standards --standards-subscription-requests StandardsArn=$CIS_ARN; echo "Chờ 30 giây..."; sleep 30; fi
  aws securityhub get-enabled-standards --query 'StandardsSubscriptions[].[StandardsArn,StandardsStatus]' --output table
  echo "Ghi nhận giờ bật ở trên. Khoảng 24 giờ sau chạy: bash scripts/tuan2.sh B"
}

v1(){
  aws s3 cp s3://$B/baseline/ $BL/ --recursive --only-show-errors --exclude "*" --include "*.csv" --include "*accessdenied.txt"
  echo "File đã tải:"; find $BL -name '*.csv' -o -name 'accessdenied.txt' | sed "s|$HOME|~|"
  [ -s "$EC2CSV" ] || { echo "Thiếu $EC2CSV"; return 1; }
  python3 scripts/summarize.py "$EC2CSV" && mv findings-classify.csv $W/findings-classify.csv
  echo "Đã lưu $W/findings-classify.csv (gốc phân loại là lần quét EC2)."
}

v2(){
  need_baseline || return 1
  python3 scripts/summarize.py "$CSCSV"; rm -f findings-classify.csv
  echo; echo "== Khác biệt theo cặp (check, tài nguyên). 'Trước' = CloudShell 5.54.0, 'Sau' = EC2 5.55.0"
  python3 scripts/summarize.py "$CSCSV" "$EC2CSV"
  echo; echo "== Số dòng bị từ chối quyền (file accessdenied.txt của run-scan.sh)"
  for w in cloudshell ec2; do f=$BL/$w/accessdenied.txt; printf "%-11s %s dòng\n" $w "$( [ -f $f ] && wc -l < $f || echo 'không có file')"; done
  echo; echo "== Số check (CHECK_ID) có trong mỗi lần quét"
  python3 - "$CSCSV" "$EC2CSV" <<'PY'
import csv,sys
s=[{r["CHECK_ID"] for r in csv.DictReader(open(p,encoding="utf-8"),delimiter=";")} for p in sys.argv[1:]]
print("CloudShell:",len(s[0]),"| EC2:",len(s[1]),"| chỉ EC2 có:",len(s[1]-s[0]),"| chỉ CloudShell có:",len(s[0]-s[1]))
for c in sorted(s[1]-s[0])[:15]: print("  chỉ EC2:",c)
PY
}

v3(){
  need_baseline || return 1
  if [ -s reports/sh-findings.json ]; then echo "Dùng reports/sh-findings.json có sẵn (xuất ngày $(date -r reports/sh-findings.json '+%d/%m %H:%M'))."
  else bash scripts/securityhub-export.sh; fi
  python3 scripts/compare.py "$EC2CSV" reports/sh-findings.json
  cp reports/sh-findings.json $W/; [ -f reports/compare.csv ] && cp reports/compare.csv $W/
}

v4(){
  echo "== Máy EC2 của đồ án"
  aws ec2 describe-instances --filters "Name=tag:Name,Values=cspm-*" --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`]|[0].Value,Tags[?Key==`Project`]|[0].Value,Tags[?Key==`Owner`]|[0].Value,State.Name]' --output table
  echo "== Mọi tài nguyên có tag Project=$PROJECT"
  aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=$PROJECT --query 'ResourceTagMappingList[].[ResourceARN,Tags[?Key==`Owner`]|[0].Value]' --output table
  echo "== Tài nguyên thiếu tag Owner (None ở cột cuối) cần gắn: aws ec2 create-tags --resources <id> --tags Key=Owner,Value=$OWNER"
}

cis_prowler(){
  F=$(ls $W/compliance/*cis_5.0_aws*.csv $BL/ec2/compliance/*cis_5.0_aws*.csv 2>/dev/null | head -1)
  if [ -z "$F" ]; then
    echo "Baseline chưa có file tuân thủ CIS 5.0, quét riêng theo CIS 5.0 (10-30 phút)"
    need_prowler || return 1
    prowler aws -f us-east-1 --compliance cis_5.0_aws -M csv html -o /tmp/out-cis5 -F cis5-cloudshell --no-banner
    aws s3 cp /tmp/out-cis5/ s3://$B/cis5/cloudshell/ --recursive --only-show-errors
    F=$(ls /tmp/out-cis5/compliance/*cis_5.0_aws*.csv 2>/dev/null | head -1)
  fi
  [ -n "$F" ] || { echo "Không tìm thấy file tuân thủ CIS 5.0"; return 1; }
  cp "$F" $W/prowler-cis5.csv; echo "Prowler, file: ${F/$HOME/~}"
  python3 - "$F" <<'PY'
import csv,sys,collections
rows=list(csv.DictReader(open(sys.argv[1],encoding="utf-8"),delimiter=";"))
k=next(c for c in rows[0] if c.upper().endswith("REQUIREMENTS_ID"))
req=collections.defaultdict(set)
for r in rows: req[r[k]].add(r["STATUS"])
st={q:("FAIL" if "FAIL" in s else "PASS" if "PASS" in s else "MANUAL") for q,s in req.items()}
c=collections.Counter(st.values())
print(f"Prowler CIS 5.0: {len(st)} yêu cầu: PASS {c['PASS']}, FAIL {c['FAIL']}, MANUAL {c['MANUAL']}")
print("Yêu cầu FAIL:", ", ".join(sorted((q for q in st if st[q]=="FAIL"), key=lambda x:[int(p) if p.isdigit() else p for p in x.split(".")])))
PY
}

v6(){
  cis_prowler || return 1
  echo; echo "== Security Hub CSPM, chuẩn CIS 5.0.0: control đang FAILED"
  aws securityhub get-findings --filters "{\"ComplianceAssociatedStandardsId\":[{\"Value\":\"$CIS_STD\",\"Comparison\":\"EQUALS\"}],\"RecordState\":[{\"Value\":\"ACTIVE\",\"Comparison\":\"EQUALS\"}],\"ComplianceStatus\":[{\"Value\":\"FAILED\",\"Comparison\":\"EQUALS\"}]}" \
    --query 'Findings[].[Compliance.SecurityControlId,Severity.Label]' --output text > $W/sh-cis5-failed.txt
  N=$(cut -f1 $W/sh-cis5-failed.txt | sort -u | grep -c .)
  echo "Số finding FAILED: $(grep -c . $W/sh-cis5-failed.txt); số control khác nhau: $N"
  cut -f1,2 $W/sh-cis5-failed.txt | sort | uniq -c | sort -rn | head -20
  [ "$N" -gt 0 ] || echo "Chưa có kết quả CIS 5.0.0. Chờ thêm vài giờ rồi chạy lại: bash scripts/tuan2.sh 6 lai"
  echo "Chụp thêm trên console: Security Hub CSPM > Security standards > CIS 5.0.0 (điểm %)."
}

v7(){
  T=arn:aws:sns:us-east-1:$ACC:cspm-alerts
  echo "== Subscription của cspm-alerts (không được là PendingConfirmation)"
  aws sns list-subscriptions-by-topic --topic-arn $T --query 'Subscriptions[].[Protocol,SubscriptionArn]' --output table
  echo "== Rule"; aws events describe-rule --name cspm-high-findings --query '[Name,State]' --output text
  if [ "$1" = thu ]; then
    echo "== Gửi 1 finding thử (HIGH, FAILED, NEW) vào Security Hub để kích hoạt rule"
    ID=cspm-test-alert-$(date +%s); NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    aws securityhub batch-import-findings --findings "[{\"SchemaVersion\":\"2018-10-08\",\"Id\":\"$ID\",\"ProductArn\":\"arn:aws:securityhub:us-east-1:$ACC:product/$ACC/default\",\"GeneratorId\":\"cspm-prowler-test\",\"AwsAccountId\":\"$ACC\",\"Types\":[\"Software and Configuration Checks\"],\"CreatedAt\":\"$NOW\",\"UpdatedAt\":\"$NOW\",\"Severity\":{\"Label\":\"HIGH\"},\"Title\":\"CSPM-Prowler: finding thử để kiểm chứng cảnh báo\",\"Description\":\"Finding thử của nhóm, sẽ được lưu trữ ngay sau khi kiểm chứng.\",\"Resources\":[{\"Type\":\"AwsS3Bucket\",\"Id\":\"arn:aws:s3:::$B\"}],\"Compliance\":{\"Status\":\"FAILED\"},\"Workflow\":{\"Status\":\"NEW\"},\"RecordState\":\"ACTIVE\"}]"
    echo "Chờ 6 phút để rule, SNS và alarm xử lý..."; sleep 360
    aws securityhub batch-update-findings --finding-identifiers "Id=$ID,ProductArn=arn:aws:securityhub:us-east-1:$ACC:product/$ACC/default" --workflow Status=RESOLVED --note Text="Finding thử đã kiểm chứng xong",UpdatedBy=$OWNER >/dev/null && echo "Đã chuyển finding thử sang RESOLVED."
  fi
  echo "== Số sự kiện rule bắt được trong 48 giờ qua (MatchedEvents)"
  aws cloudwatch get-metric-statistics --namespace AWS/Events --metric-name MatchedEvents --dimensions Name=RuleName,Value=cspm-high-findings \
    --start-time $(date -u -d '-48 hours' +%Y-%m-%dT%H:%M:%SZ) --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) --period 3600 --statistics Sum \
    --query 'sort_by(Datapoints,&Timestamp)[].[Timestamp,Sum]' --output table
  echo "== Alarm"
  aws cloudwatch describe-alarms --alarm-names cspm-high-findings --query 'MetricAlarms[].[AlarmName,StateValue,StateUpdatedTimestamp]' --output table
  aws cloudwatch describe-alarm-history --alarm-name cspm-high-findings --history-item-type StateUpdate --max-items 5 --query 'AlarmHistoryItems[].[Timestamp,HistorySummary]' --output table
  echo "Nếu MatchedEvents trống: chạy bash scripts/tuan2.sh 7 thu để gửi finding thử. Nhớ chụp email cảnh báo trong hộp thư."
}

v8(){
  [ "$OWNER" = 24110238 ] || { echo "Việc 8 là của Khang: export OWNER=24110238 trước khi chạy."; return 1; }
  [ "$ACC" = 967702631932 ] || { echo "Đang ở account $ACC, không phải tài khoản phụ 967702631932."; return 1; }
  need_prowler || return 1
  # Tên mới baseline-tuan2 để không ghi đè báo cáo baseline tuần 1 trên S3
  bash scripts/run-scan.sh baseline-tuan2 || return 1
  python3 scripts/summarize.py /tmp/out-baseline-tuan2-cloudshell/baseline-tuan2-cloudshell.csv && mv findings-classify.csv $W/findings-classify-khang.csv
  cp /tmp/out-baseline-tuan2-cloudshell/baseline-tuan2-cloudshell.csv /tmp/out-baseline-tuan2-cloudshell/accessdenied.txt $W/ 2>/dev/null
  mkdir -p $W/compliance; cp /tmp/out-baseline-tuan2-cloudshell/compliance/*.csv $W/compliance/ 2>/dev/null
  echo "Accessdenied: $(wc -l < /tmp/out-baseline-tuan2-cloudshell/accessdenied.txt) dòng"
  aws securityhub get-enabled-standards --query 'StandardsSubscriptions[].[StandardsArn,StandardsStatus]' --output table
}

run(){ # run <số> [lai|thu]
  local n=$1 log=$W/logs/viec$1.txt s
  if [ -f $W/done/$n ] && [ "$2" != lai ] && [ "$2" != thu ]; then echo ">>> Việc $n đã xong lúc $(cat $W/done/$n). Muốn chạy lại: bash scripts/tuan2.sh $n lai"; return 0; fi
  echo; echo ">>> Việc $n: ${TITLE[$n]}"; s=$(date +%s)
  ( evidence; v$n "$2" ) 2>&1 | tee $log; local rc=${PIPESTATUS[0]}
  grep -E 'AccessDenied\)|AccessDeniedException|not authorized to perform|UnauthorizedOperation' $log | sort -u > $W/logs/viec$n-accessdenied.txt
  [ -s $W/logs/viec$n-accessdenied.txt ] && warn "Có $(wc -l < $W/logs/viec$n-accessdenied.txt) dòng bị LabRole từ chối (xem $W/logs/viec$n-accessdenied.txt). Đây là giới hạn Learner Lab, ghi vào báo cáo." || rm -f $W/logs/viec$n-accessdenied.txt
  local m=$(( ($(date +%s)-s+59)/60 ))
  if [ $rc -eq 0 ]; then
    TZ=Asia/Ho_Chi_Minh date '+%d/%m/%Y %H:%M' > $W/done/$n
    [ -f $W/worklog.csv ] || echo "Ngày giờ,Thành viên,Công việc,Phút chạy,Log,Ảnh gợi ý" > $W/worklog.csv
    echo "$(cat $W/done/$n),$PERSON,Việc $n: ${TITLE[$n]},$m,$log,${SHOT[$n]}" >> $W/worklog.csv
    echo ">>> XONG việc $n sau $m phút. Chụp ảnh: ${SHOT[$n]:-xem sơ đồ}"
  else echo ">>> Việc $n CHƯA XONG (mã lỗi $rc). Đọc dòng lỗi phía trên rồi chạy lại: bash scripts/tuan2.sh $n"; fi
  aws s3 cp $W s3://$B/tuan2/$OWNER/ --recursive --only-show-errors && echo "(Đã sao lưu kết quả lên s3://$B/tuan2/$OWNER/)"
  return $rc
}

case "$1" in
  check) check 2>&1 | tee $W/logs/check.txt; echo ">>> Chụp ảnh: ${SHOT[check]}";;
  A) for n in 1 2 3; do run $n || break; done;;
  B) for n in 6 7; do run $n; done;;
  K) for n in 4 8; do run $n; done;;
  1|2|3|4|5|6|7|8) run "$1" "$2";;
  status) for n in 5 1 2 3 4 6 7 8; do printf "Việc %s %-62s %s\n" $n "${TITLE[$n]}" "$(cat $W/done/$n 2>/dev/null || echo '-')"; done;;
  pack) Z=~/tuan2-$OWNER.zip; rm -f $Z; (command -v zip >/dev/null && zip -qr $Z $W) || { Z=~/tuan2-$OWNER.tar.gz; tar czf $Z $W; }
        echo "Đã nén: $Z. Tải về bằng Actions > Download file, đường dẫn: ${Z/$HOME/\/home\/cloudshell-user}";;
  *) sed -n 2,15p "$0";;
esac
