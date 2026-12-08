#!/bin/bash
# Installe les plugins listés dans plugins-externes.json (sessions cloud et Linux/Mac).
LISTE="$(dirname "$0")/../plugins-externes.json"
[ -f "$LISTE" ] || exit 0
python3 -I - "$LISTE" <<'EOF' | while IFS=$'\t' read -r plugin market source; do
import json, sys
for p in json.load(open(sys.argv[1], encoding="utf-8-sig")):
    print(p["plugin"], p["marketplace"], p["source"], sep="\t")
EOF
  claude plugin marketplace add "$source" >/dev/null 2>&1 || true
  claude plugin install "$plugin@$market" >/dev/null 2>&1 || true
done
exit 0
