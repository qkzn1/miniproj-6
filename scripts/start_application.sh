#!/bin/bash
# ApplicationStart: systemd로 Bookworm 백엔드 실행
# - 서비스 파일이 없으면 생성, 있으면 갱신 후 재시작
set -euo pipefail

SERVICE_NAME="bookworm"
APP_DIR="/opt/bookworm/app"
JAR_PATH="${APP_DIR}/bookapp.jar"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
JAVA_BIN="$(command -v java || echo /usr/bin/java)"

echo "[start] JAR 확인: ${JAR_PATH}"
if [ ! -f "${JAR_PATH}" ]; then
  echo "[start] ERROR: ${JAR_PATH} 없음 - appspec files 경로 확인 필요"
  exit 1
fi

echo "[start] systemd 서비스 파일 작성: ${SERVICE_FILE}"
cat > "${SERVICE_FILE}" <<EOF
[Unit]
Description=Bookworm Spring Boot Backend
After=network.target

[Service]
Type=simple
WorkingDirectory=${APP_DIR}
# t3.micro(메모리 1GB) 기준 힙 제한. 인스턴스 유형에 맞게 조정
ExecStart=${JAVA_BIN} -Xms256m -Xmx512m -jar ${JAR_PATH} --server.port=8080 --spring.profiles.active=prod
SuccessExitStatus=143
Restart=on-failure
RestartSec=5
# 로그: journalctl -u ${SERVICE_NAME} -f
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable "${SERVICE_NAME}"
systemctl restart "${SERVICE_NAME}"

echo "[start] ${SERVICE_NAME} 시작 요청 완료"
systemctl status "${SERVICE_NAME}" --no-pager || true
