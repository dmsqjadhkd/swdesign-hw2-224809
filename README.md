# swdesign-hw2-224809 좌석 예약 API

- `GET /health` : 상태와 판 번호
- `GET /seats` : 빈 좌석 목록 (`FEATURE_FLOOR=true` 이면 층 정보 포함, v0.2.0부터)
- 이미지: `ghcr.io/dmsqjadhkd/swdesign-hw2-224809:<버전>`

## 1. 릴리스
`v*` 태그 push → GitHub Actions: `test` 통과 시에만 `build` → ghcr.io 푸시 (태그와 같은 판 번호)

~~~bash
git tag v0.x.0
git push origin v0.x.0
~~~

## 2. 컨테이너 실행
~~~bash
IMG=ghcr.io/dmsqjadhkd/swdesign-hw2-224809
docker run -d --name blue  -p 8081:5000 $IMG:0.1.0
docker run -d --name green -p 8082:5000 -e FEATURE_FLOOR=false $IMG:0.2.0

sudo mkdir -p /etc/nginx/seat
echo "server 127.0.0.1:8081;" | sudo tee /etc/nginx/seat/active.conf
sudo cp deploy/nginx-seat.conf /etc/nginx/conf.d/seat.conf
sudo nginx -t && sudo systemctl restart nginx
curl localhost:8080/health
~~~

## 3. 전환 (블루 → 그린)
그린 `/health` 확인 → 정상일 때만 nginx upstream 교체 → `nginx -s reload`

~~~bash
./deploy/switch.sh green
~~~

측정: `./deploy/load.sh http://127.0.0.1:8080/health 20` (0.1초 간격 요청, 실패 수 집계)
비교(같은 포트 교체): `./deploy/replace.sh 0.2.0`

## 4. 되돌리기 (그린 → 블루)
~~~bash
./deploy/switch.sh blue
~~~

## 기능 깃발
이미지 재빌드 없이 컨테이너 실행 설정만 변경

~~~bash
docker rm -f green
docker run -d --name green -p 8082:5000 -e FEATURE_FLOOR=true $IMG:0.2.0
~~~
