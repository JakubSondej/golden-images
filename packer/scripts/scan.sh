#!/usr/bin/env bash
# OpenSCAP CIS Level 1 Server scan, SCAN_NAME selects the output file names
set -euo pipefail

BUILD_DIR=/var/tmp/build
REPORT_DIR=/var/tmp/reports
mkdir -p "$REPORT_DIR"

# Exit code 2 means that some rules failed, which is an expected result
rc=0
oscap xccdf eval \
  --profile xccdf_org.ssgproject.content_profile_cis_level1_server \
  --results "$BUILD_DIR/$SCAN_NAME.xml" \
  --report "$REPORT_DIR/$SCAN_NAME.html" \
  "$BUILD_DIR/ds.xml" >"$BUILD_DIR/$SCAN_NAME.log" || rc=$?
if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
  cat "$BUILD_DIR/$SCAN_NAME.log"
  exit "$rc"
fi

# Summary: counts per result and the list of failed rules
python3 - "$BUILD_DIR/$SCAN_NAME.xml" <<'EOF' | tee "$REPORT_DIR/$SCAN_NAME.txt"
import collections, sys, xml.etree.ElementTree as ET

ns = {"x": "http://checklists.nist.gov/xccdf/1.2"}
rules = ET.parse(sys.argv[1]).getroot().findall(".//x:TestResult/x:rule-result", ns)
results = {r.get("idref"): r.findtext("x:result", namespaces=ns) for r in rules}
count = collections.Counter(results.values())
checked = count["pass"] + count["fail"]
print(f"pass={count['pass']} fail={count['fail']} compliance={100 * count['pass'] / checked:.1f}%")
for rule, result in sorted(results.items()):
    if result == "fail":
        print(rule.replace("xccdf_org.ssgproject.content_rule_", ""))
EOF

chmod -R a+rX "$REPORT_DIR"
