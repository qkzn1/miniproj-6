#!/bin/bash
# ApplicationStop: 실행 중인 Bookworm 백엔드 중지
# - 서비스가 없거나 이미 멈춰 있어도 실패하지 않도록 처리 (최초 배포 대비)
set -u

SERVICE_NAME="bookworm"

echo "[stop] ${SERVICE_NAME} 서비스 중지 시도"

if systemctl list-unit-files | grep -q "^${SERVICE_NAME}.service"; then
  if systemctl is-active --quiet "${SERVICE_NAME}"; then
    systemctl stop "${SERVICE_NAME}"
    echo "[stop] ${SERVICE_NAME} 중지 완료"
  else
    echo "[stop] ${SERVICE_NAME} 이미 중지 상태"
  fi
else
  echo "[stop] ${SERVICE_NAME} 서비스 미등록 (최초 배포) - 건너뜀"
fi

# 혹시 systemd 밖에서 직접 실행된 jar가 8080을 잡고 있으면 정리
if pgrep -f "bookapp.jar" > /dev/null; then
  echo "[stop] 남아 있는 bookapp.jar 프로세스 종료"
  pkill -f "bookapp.jar" || true
  sleep 3
fi

exit 0
