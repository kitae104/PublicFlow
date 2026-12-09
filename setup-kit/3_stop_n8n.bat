@echo off
chcp 65001 >nul
title n8n 중지
cd /d "%~dp0"
echo n8n 을 중지합니다... (작업한 워크플로우는 그대로 보관됩니다)
docker compose down
echo.
echo 중지 완료. 다시 시작하려면 2_start_n8n.bat 을 실행하세요.
pause
