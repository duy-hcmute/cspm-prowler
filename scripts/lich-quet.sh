#!/usr/bin/env bash
# Phase 2 (thử nghiệm): quét Prowler theo lịch trên EC2 runner bằng systemd timer, so với lần quét trước,
# đẩy metric xu hướng, gửi email qua SNS cspm-alerts CHỈ khi có FAIL mới.
# Dùng lại run-scan.sh, summarize.py, publish-metrics.sh của Phase 1.
#
# Chạy trên runner bằng ec2-user, đứng ở thư mục repo:
#   bash scripts/lich-quet.sh cai         cài timer 08:00 giờ VN mỗi ngày (máy tắt lúc đó thì quét bù khi bật lại)
#                                         và hẹn thêm một lần tự chạy sau 2 phút để kiểm chứng
#   bash scripts/lich-quet.sh trangthai   lịch, lần chạy gần nhất, lịch sử các lần quét
#   bash scripts/lich-quet.sh log         nhật ký đầy đủ của lần quét gần nhất
#   bash scripts/lich-quet.sh quet        quét ngay (timer cũng gọi lệnh này)
#   bash scripts/lich-quet.sh go          gỡ timer, giữ lại kết quả và lịch sử
# Kết quả: s3://prowler-reports-<acc>/lich-<ngày>-<giờ>/ec2/ và ~/lich-quet/. Không ghi vào baseline/, after-fix/,
# final/ trên S3 hay reports/week4/.
cd "$(dirname "$0")/.." || exit 1
REPO=$PWD
D=$HOME/lich-quet                       # nằm trên ổ EBS nên còn sau khi Stop/Start (khác /tmp)
UNIT=cspm-lich-quet; MOT_LAN=cspm-lich-quet-thu
export PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH
export TZ=Asia/Ho_Chi_Minh
mkdir -p "$D/log"

nap_bien(){ source scripts/common.sh; [[ "$ACC" =~ ^[0-9]{12}$ ]] || { echo "LỖI: không lấy được Account ID (kiểm tra LabInstanceProfile)."; return 1; }; }

quet(){
  exec 9> "$D/khoa"; flock -n 9 || { echo "Đang có một lần quét khác, bỏ qua."; return 1; }
  nap_bien || return 1
  local TEN BD CSV TRUOC MOI=0 HET=0 EMAIL="không cần" N
  TEN=lich-$(date +%Y%m%d-%H%M%S); BD=$(date +%s)
  local OUT=/tmp/out-$TEN-ec2
  CSV=$OUT/$TEN-ec2.csv
  echo "== $TEN, kích hoạt bởi: ${NGUON:-chạy tay}"
  bash scripts/run-scan.sh "$TEN"
  [ -s "$CSV" ] || { echo "LỖI: Prowler không tạo ra $CSV. Giữ nguyên mốc so sánh cũ."; return 1; }

  TRUOC=$D/truoc.csv
  if [ ! -s "$TRUOC" ]; then            # lần đầu: so với lần quét cuối của Phase 1 (chỉ đọc)
    aws s3 cp "s3://$B/final/ec2/final-ec2.csv" "$TRUOC" --only-show-errors || rm -f "$TRUOC"
  fi
  if [ -s "$TRUOC" ]; then
    python3 scripts/summarize.py "$TRUOC" "$CSV" > "$D/so-sanh.txt" || { echo "LỖI: không so sánh được."; return 1; }
    cat "$D/so-sanh.txt"
    HET=$(sed -n 's/^Đã hết FAIL (\([0-9]*\)).*/\1/p' "$D/so-sanh.txt")
    MOI=$(sed -n 's/^FAIL mới xuất hiện (\([0-9]*\)).*/\1/p' "$D/so-sanh.txt"); MOI=${MOI:-0}
  else echo "Chưa có lần quét trước, lần này làm mốc."; : > "$D/so-sanh.txt"; fi

  bash scripts/publish-metrics.sh "$CSV" | tee "$D/muc-do.txt"
  if [ "$MOI" -gt 0 ]; then
    { echo "Lần quét $TEN trên tài khoản $ACC có $MOI FAIL mới so với lần trước:"
      sed -n '/^FAIL mới xuất hiện/,$p' "$D/so-sanh.txt" | sed -n '2,51p'
      echo; echo "Báo cáo: s3://$B/$TEN/ec2/$TEN-ec2.html"; } > "$D/email.txt"
    if aws sns publish --topic-arn "arn:aws:sns:$AWS_REGION:$ACC:cspm-alerts" \
         --subject "[CSPM] $MOI FAIL moi - $TEN" --message "file://$D/email.txt" --output text; then EMAIL="đã gửi"
    else EMAIL="LỖI gửi"; echo "LỖI: không gửi được SNS (lý do ở dòng trên). Nội dung còn ở $D/email.txt"; fi
  else echo "Không có FAIL mới, không gửi email."; fi

  n(){ sed -n "s/^$1: \([0-9]*\)$/\1/p" "$D/muc-do.txt"; }
  N=$(( $(n critical) + $(n high) + $(n medium) + $(n low) ))
  [ -f "$D/lich-su.csv" ] || echo "Lần quét,Kích hoạt,FAIL,Critical,High,Medium,Low,Hết FAIL,FAIL mới,Email,Giây" > "$D/lich-su.csv"
  echo "$TEN,${NGUON:-chạy tay},$N,$(n critical),$(n high),$(n medium),$(n low),${HET:-0},$MOI,$EMAIL,$(( $(date +%s) - BD ))" >> "$D/lich-su.csv"
  cp "$CSV" "$D/truoc.csv"
  aws s3 cp "$D/lich-su.csv" "s3://$B/lich-su-quet/lich-su.csv" --only-show-errors
  aws s3 cp "$D/so-sanh.txt" "s3://$B/$TEN/ec2/so-sanh-lan-truoc.txt" --only-show-errors
  # /tmp nằm trong RAM: xóa bản tạm của chính lần này khi đã chắc báo cáo có trên S3
  if aws s3api head-object --bucket "$B" --key "$TEN/ec2/$TEN-ec2.csv" >/dev/null 2>&1; then rm -rf "$OUT" "$OUT.log"
  else echo "CHÚ Ý: chưa thấy báo cáo trên S3, giữ bản tạm ở $OUT"; fi
  echo "XONG $TEN: $N FAIL, $MOI mới, ${HET:-0} đã hết, email: $EMAIL."
}

cai(){
  [ -z "$AWS_EXECUTION_ENV" ] || { echo "Chạy trên runner, không chạy trên CloudShell."; return 1; }
  [ "$(id -u)" != 0 ] || { echo "Chạy bằng ec2-user, không dùng root: sudo su - ec2-user"; return 1; }
  command -v prowler >/dev/null || { echo "Không thấy prowler trong $HOME/.local/bin"; return 1; }
  nap_bien || return 1
  sudo tee /etc/systemd/system/$UNIT.service >/dev/null <<EOF || return 1
[Unit]
Description=CSPM: quet Prowler theo lich
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=$(id -un)
WorkingDirectory=$REPO
Environment=HOME=$HOME
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
Environment=LANG=C.UTF-8
Environment=OWNER=$OWNER
Environment=NGUON=systemd
ExecStart=/usr/bin/bash $REPO/scripts/lich-quet.sh quet-ghi-log
TimeoutStartSec=45min
EOF
  sudo tee /etc/systemd/system/$UNIT.timer >/dev/null <<EOF || return 1
[Unit]
Description=CSPM: quet Prowler 08:00 gio VN moi ngay, lo gio thi quet bu

[Timer]
OnCalendar=*-*-* 08:00:00 Asia/Ho_Chi_Minh
Persistent=true

[Install]
WantedBy=timers.target
EOF
  sudo systemctl daemon-reload && sudo systemctl enable --now $UNIT.timer || return 1
  # Hẹn riêng một lần sau 2 phút, không ảnh hưởng lịch hằng ngày
  sudo systemctl stop $MOT_LAN.timer 2>/dev/null
  sudo systemd-run --unit=$MOT_LAN --on-active=2min --timer-property=AccuracySec=1s \
    /usr/bin/systemctl start --no-block $UNIT.service || return 1
  echo "Đã cài lúc $(date '+%d/%m/%Y %H:%M:%S'). Lần thử tự chạy sau 2 phút, không cần làm gì."
  systemctl list-timers "$UNIT*" --all --no-pager
}

trangthai(){
  nap_bien && evidence
  echo "== Lịch"; systemctl list-timers "$UNIT*" --all --no-pager
  echo; echo "== Lần chạy gần nhất qua systemd"
  systemctl show $UNIT.service -p ActiveState -p Result -p ExecMainStartTimestamp -p ExecMainExitTimestamp
  echo; echo "== Lịch sử quét"; cat "$D/lich-su.csv" 2>/dev/null || echo "Chưa có lần nào xong."
  echo; echo "== Cuối nhật ký"; tail -4 "$D/log/gan-nhat.txt" 2>/dev/null | cut -c1-200
}

go(){
  sudo systemctl stop $MOT_LAN.timer 2>/dev/null
  sudo systemctl disable --now $UNIT.timer
  sudo rm -f /etc/systemd/system/$UNIT.timer /etc/systemd/system/$UNIT.service
  sudo systemctl daemon-reload
  echo "Đã gỡ lịch quét. Kết quả còn ở $D và S3."
}

ghi_log(){
  local L; L=$D/log/$(date +%Y%m%d-%H%M%S).txt; ln -sfn "$L" "$D/log/gan-nhat.txt"
  ( quet ) 2>&1 | tee "$L"; return "${PIPESTATUS[0]}"
}

case "$1" in
  cai|trangthai|go) "$1";;
  quet|quet-ghi-log) ghi_log;;
  log) cat "$D/log/gan-nhat.txt";;
  *) sed -n 2,15p "$0";;
esac
