#!/usr/bin/env bash
URL=${1:-http://127.0.0.1:8080/health}
DURATION=${2:-20}
ok=0; fail=0
end=$((SECONDS + DURATION))
while [ $SECONDS -lt $end ]; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 1 "$URL")
  if [ "$code" = "200" ]; then ok=$((ok+1))
  else fail=$((fail+1)); echo "$(date +%T.%N | cut -c1-12) FAIL($code)"; fi
  sleep 0.1
done
echo "총 $((ok+fail))회 / 성공 $ok / 실패 $fail"
