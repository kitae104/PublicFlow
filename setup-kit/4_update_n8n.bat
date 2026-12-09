@echo off
chcp 65001 >nul
title n8n 업데이트
cd /d "%~dp0"
echo n8n 을 최신 버전으로 업데이트합니다... (데이터는 유지됩니다)
docker compose pull
docker compose up -d
echo.
echo 업데이트 완료! http://localhost:5678
pause
