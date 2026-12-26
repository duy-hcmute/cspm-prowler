#!/usr/bin/env python3
"""So sánh Prowler với Security Hub CSPM theo control của chuẩn AWS FSBP.

  python3 compare.py <prowler.csv> reports/sh-findings.json

Prowler ghi trong cột COMPLIANCE mỗi check thuộc control FSBP nào (ví dụ EC2.19).
Security Hub ghi control trong Compliance.SecurityControlId, chỉ lấy finding thuộc chuẩn FSBP
(Compliance.AssociatedStandards) để hai bên cùng phạm vi, bỏ finding chỉ thuộc CIS. Script ghép hai bên theo control
và in: control cả hai cùng FAIL, chỉ Prowler FAIL, chỉ Security Hub FAIL, và số check
Prowler FAIL không thuộc FSBP (phần Prowler phủ thêm). Ghi reports/compare.csv.
"""
import csv, json, sys
from collections import defaultdict

prow_csv, sh_json = sys.argv[1], sys.argv[2]
prow = defaultdict(set)      # control -> {check_id}
no_map = set()
with open(prow_csv, newline="", encoding="utf-8") as f:
    for r in csv.DictReader(f, delimiter=";"):
        if r["STATUS"] != "FAIL":
            continue
        ctrls = []
        for part in r["COMPLIANCE"].split(" | "):
            k, _, v = part.partition(": ")
            if k.startswith("AWS-Foundational-Security-Best-Practices"):
                ctrls += [c.strip() for c in v.split(",") if c.strip()]
        for c in ctrls:
            prow[c].add(r["CHECK_ID"])
        if not ctrls:
            no_map.add(r["CHECK_ID"])

FSBP = "standards/aws-foundational-security-best-practices/"
sh = defaultdict(int)        # control -> số tài nguyên FAILED
findings = json.load(open(sh_json, encoding="utf-8"))["Findings"]
for x in findings:
    comp = x.get("Compliance", {})
    c = comp.get("SecurityControlId")
    if c and any(s["StandardsId"].startswith(FSBP) for s in comp.get("AssociatedStandards", [])):
        sh[c] += 1
print(f"Finding Security Hub FAILED: {len(findings)} (mọi chuẩn), {sum(sh.values())} thuộc FSBP ({len(sh)} control)")

both = sorted(set(prow) & set(sh)); p_only = sorted(set(prow) - set(sh)); s_only = sorted(set(sh) - set(prow))
print(f"Control FSBP cả hai cùng FAIL: {len(both)}")
print(f"Chỉ Prowler FAIL: {len(p_only)}   Chỉ Security Hub FAIL: {len(s_only)}")
print(f"Check Prowler FAIL không thuộc FSBP (Prowler phủ thêm): {len(no_map)}")
with open("reports/compare.csv", "w", newline="", encoding="utf-8-sig") as f:
    w = csv.writer(f)
    w.writerow(["Control FSBP", "Kết quả", "Check Prowler", "Số tài nguyên FAIL (Security Hub)"])
    for c in both:   w.writerow([c, "Cả hai", ", ".join(sorted(prow[c])), sh[c]])
    for c in p_only: w.writerow([c, "Chỉ Prowler", ", ".join(sorted(prow[c])), 0])
    for c in s_only: w.writerow([c, "Chỉ Security Hub", "", sh[c]])
    for k in sorted(no_map): w.writerow(["(không có)", "Prowler, ngoài FSBP", k, ""])
print("Đã ghi reports/compare.csv")
