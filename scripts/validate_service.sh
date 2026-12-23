#!/bin/bash
# ValidateService: 배포 후 정상 동작 확인
# 1) Spring Boot 직접 요청  : http://localhost:8080/books
# 2) Nginx 경유 API 요청   : http://localhost/api/books   (/api 제거 후 /books로 전달되는지)
# 3) Nginx 정적 파일(프론트): http://localhost/
# 하나라도 실패하면 exit 1 → 배포 실패 → 자동 롤백
set -u

MAX_RETRY=24      # 24회 x 5초 = 최대 2분 대기 (Spring Boot 기동 시간 고려)
SLEEP_SEC=5

check() {
  local name="$1"
  local url="$2"
  local i=1
  while [ "$i" -le "$MAX_RETRY" ]; do
    code="$(curl -s -o /dev/null -w '%{http_code}' "$url" || echo 000)"
    if [ "$code" = "200" ]; then
      echo "[validate] OK   ${name} (${url}) -> ${code}"
      return 0
    fi
    echo "[validate] WAIT ${name} (${url}) -> ${code} [${i}/${MAX_RETRY}]"
    sleep "$SLEEP_SEC"
    i=$((i + 1))
  done
  echo "[validate] FAIL ${name} (${url}) - 마지막 응답 ${code}"
  return 1
}

check "Spring Boot 직접" "http://localhost:8080/books" || {
  echo "[validate] 최근 앱 로그:"
  journalctl -u bookworm -n 50 --no-pager || true
  exit 1
}

check "Nginx /api 프록시" "http://localhost/api/books" || {
  echo "[validate] Nginx 설정 확인 필요: location /api/ { proxy_pass http://127.0.0.1:8080/; }"
  exit 1
}

check "Nginx 프론트 정적 파일" "http://localhost/" || {
  echo "[validate] /var/www/bookworm/index.html 및 Nginx root 설정 확인 필요"
  exit 1
}

echo "[validate] 모든 검증 통과"
echo "[validate] Intentional deployment failure for rollback verification"
exit 1
