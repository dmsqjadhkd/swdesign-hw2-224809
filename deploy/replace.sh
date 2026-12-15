#!/usr/bin/env bash
# 같은 포트(8083)에서 컨테이너를 멈추고 새 이미지로 다시 띄우는 옛날 방식
IMG=ghcr.io/dmsqjadhkd/swdesign-hw2-224809
start=$(date +%s%N)
docker stop single >/dev/null && docker rm single >/dev/null
docker run -d --name single -p 8083:5000 $IMG:${1:-0.2.0} >/dev/null
end=$(date +%s%N)
echo "[REPLACE] single → ${1:-0.2.0} 교체 명령 완료: $(( (end-start)/1000000 )) ms"
