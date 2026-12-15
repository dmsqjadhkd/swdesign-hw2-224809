#!/usr/bin/env bash
set -euo pipefail
TARGET=${1:?usage: switch.sh blue|green}
case "$TARGET" in
  blue)  PORT=8081 ;;
  green) PORT=8082 ;;
  *) echo "blue 또는 green"; exit 1 ;;
esac
CONF=/etc/nginx/seat/active.conf
start=$(date +%s%N)

# 1) 대상 헬스체크 (최대 5번)
ok=0
for i in 1 2 3 4 5; do
  if curl -fsS --max-time 2 "http://127.0.0.1:$PORT/health" | grep -q '"status": *"ok"'; then
    ok=1; break
  fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "[ABORT] $TARGET 비정상 → 전환 안 함"; exit 1; }

# 2) 설정 교체 (실패 시 원복)
sudo cp "$CONF" "$CONF.bak"
echo "server 127.0.0.1:$PORT;" | sudo tee "$CONF" >/dev/null
if ! sudo nginx -t 2>/dev/null; then
  sudo mv "$CONF.bak" "$CONF"; echo "[ABORT] nginx 설정 오류"; exit 1
fi

# 3) graceful reload
sudo nginx -s reload
end=$(date +%s%N)
echo "[OK] $TARGET(:$PORT) 전환 완료: $(( (end-start)/1000000 )) ms"
sleep 1
curl -s http://127.0.0.1:8080/health; echo
