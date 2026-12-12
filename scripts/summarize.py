#!/usr/bin/env python3
"""Tóm tắt file CSV của Prowler (dấu phân cách ;). Chỉ dùng thư viện chuẩn.

  python3 summarize.py baseline.csv
      -> thống kê FAIL theo mức độ, dịch vụ; ghi findings-classify.csv (mỗi check FAIL một dòng)
         để nhóm mở bằng Excel, chọn >= 20 dòng, điền cột Nhóm và Người phân loại.
  python3 summarize.py baseline.csv after-fix.csv
      -> bảng trước/sau theo mức độ + danh sách cặp (check, tài nguyên) đã từ FAIL thành PASS.
"""
import csv, sys
from collections import Counter, defaultdict

SEV = ["critical", "high", "medium", "low", "informational"]
# Gợi ý nhóm. Nhóm phải tự kiểm tra lại, vì quyền của LabRole có thể khác giữa các lớp.
LAB_BLOCKED = {
    "iam_root_mfa_enabled", "iam_root_hardware_mfa_enabled", "iam_no_root_access_key",
    "iam_password_policy_minimum_length_14", "iam_password_policy_reuse_24",
    "iam_password_policy_uppercase", "iam_password_policy_lowercase", "iam_password_policy_symbol",
    "iam_password_policy_number", "iam_support_role_created",
    "account_security_contact_information_is_registered", "account_maintain_current_contact_details",
    "account_security_questions_are_registered_in_the_aws_account",
    "iam_policy_attached_only_to_group_or_roles", "organizations_account_part_of_organizations",
    "guardduty_is_enabled", "macie_is_enabled", "inspector2_is_enabled",
}
FIXABLE = {
    "ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_22",
    "ec2_securitygroup_allow_ingress_from_internet_to_tcp_port_3389",
    "ec2_securitygroup_default_restrict_traffic", "ec2_instance_imdsv2_enabled",
    "ec2_instance_account_imdsv2_enabled", "ec2_ebs_default_encryption", "ec2_ebs_volume_encryption",
    "s3_bucket_level_public_access_block", "s3_account_level_public_access_blocks",
    "s3_bucket_object_versioning", "s3_bucket_secure_transport_policy", "s3_bucket_default_encryption",
    "s3_bucket_server_access_logging_enabled", "vpc_flow_logs_enabled", "securityhub_enabled",
    "config_recorder_all_regions_enabled", "accessanalyzer_enabled", "cloudtrail_multi_region_enabled",
    "cloudtrail_log_file_validation_enabled", "ec2_ebs_snapshot_account_block_public_access",
    "ec2_instance_port_ssh_exposed_to_internet", "ec2_instance_port_rdp_exposed_to_internet",
}


def load(path):
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f, delimiter=";"))


def sev_key(s):
    return SEV.index(s.lower()) if s.lower() in SEV else 9


def summary(rows, path):
    print(f"\n== {path}: {len(rows)} kết quả")
    print("Trạng thái:", dict(Counter(r["STATUS"] for r in rows)))
    fails = [r for r in rows if r["STATUS"] == "FAIL"]
    bysev = Counter(r["SEVERITY"].lower() for r in fails)
    print("FAIL theo mức độ:", {s: bysev.get(s, 0) for s in SEV})
    print("FAIL theo dịch vụ (top 10):", Counter(r["SERVICE_NAME"] for r in fails).most_common(10))
    checks = defaultdict(list)
    for r in fails:
        checks[r["CHECK_ID"]].append(r)
    order = sorted(checks, key=lambda c: (sev_key(checks[c][0]["SEVERITY"]), c))
    out = "findings-classify.csv"
    with open(out, "w", newline="", encoding="utf-8-sig") as f:   # utf-8-sig để Excel đọc đúng tiếng Việt
        w = csv.writer(f)
        w.writerow(["#", "Check ID", "Dịch vụ", "Mức độ", "Số tài nguyên FAIL", "Ví dụ tài nguyên",
                    "Tiêu đề", "Nhóm (gợi ý)", "Hướng xử lý (Prowler gợi ý)", "Người phân loại"])
        for i, c in enumerate(order, 1):
            r = checks[c][0]
            grp = "Learner Lab chặn" if c in LAB_BLOCKED else "Sửa được" if c in FIXABLE else "(nhóm tự quyết)"
            w.writerow([i, c, r["SERVICE_NAME"], r["SEVERITY"], len(checks[c]), r["RESOURCE_UID"],
                        r["CHECK_TITLE"], grp, r["REMEDIATION_RECOMMENDATION_TEXT"], ""])
    print(f"Có {len(order)} check khác nhau bị FAIL. Đã ghi {out}.")


def diff(before, after):
    def fails(rows):
        return {(r["CHECK_ID"], r["RESOURCE_UID"]): r for r in rows if r["STATUS"] == "FAIL"}
    b, a = fails(before), fails(after)
    cb = Counter(r["SEVERITY"].lower() for r in b.values())
    ca = Counter(r["SEVERITY"].lower() for r in a.values())
    print("\nMức độ;Trước;Sau;Giảm")
    for s in SEV:
        print(f"{s};{cb.get(s,0)};{ca.get(s,0)};{cb.get(s,0)-ca.get(s,0)}")
    print(f"Tổng;{len(b)};{len(a)};{len(b)-len(a)}")
    fixed = sorted(set(b) - set(a))
    print(f"\nĐã hết FAIL ({len(fixed)}):")
    for c, res in fixed:
        print(f"  {c}  {res}")
    new = sorted(set(a) - set(b))
    if new:
        print(f"\nFAIL mới xuất hiện ({len(new)}), cần giải thích trong báo cáo:")
        for c, res in new:
            print(f"  {c}  {res}")


if __name__ == "__main__":
    if len(sys.argv) == 2:
        summary(load(sys.argv[1]), sys.argv[1])
    elif len(sys.argv) == 3:
        diff(load(sys.argv[1]), load(sys.argv[2]))
    else:
        print(__doc__)
