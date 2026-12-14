#!/usr/bin/env bash
set -euo pipefail
base=${1:?Usage: smoke.sh BASE_URL EXPECTED_COMMIT}
expected=${2:?Expected commit required}
for attempt in {1..30}; do
  if curl --fail --silent --show-error --max-time 10 "$base/api/health" 2>/dev/null | python3 -c 'import json,sys; x=json.load(sys.stdin); assert x["status"]=="ok" and x["commit"]==sys.argv[1]' "$expected" 2>/dev/null; then
    for page in index.html style.css app.js api/controls; do
      curl -fsS --max-time 10 "$base/$page" >/dev/null
    done
    curl -fsS --max-time 10 "$base/api/controls" | python3 -c 'import json,sys; x=json.load(sys.stdin); print(json.dumps({"candidate":sys.argv[1],"statuses":{c["id"]:"pending" for c in x["controls"]}}))' "$expected" | curl -fsS --max-time 10 -H 'Content-Type: application/json' --data-binary @- "$base/api/readiness" | python3 -c 'import json,sys; x=json.load(sys.stdin); assert x["decision"]=="HOLD" and x["score"]==0'
    echo "Health, release identity and readiness API verified: $expected"; exit 0
  fi
  sleep 5
done
echo 'Health or release identity check failed' >&2; exit 1
