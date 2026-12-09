@echo off
chcp 65001 >nul
title n8n 워크플로우 백업
cd /d "%~dp0"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmm"') do set STAMP=%%i
echo 모든 워크플로우를 n8n-files\backup\%STAMP% 폴더에 저장합니다...
docker exec n8n mkdir -p /home/node/.n8n-files/backup/%STAMP%
docker exec n8n n8n export:workflow --all --separate --output=/home/node/.n8n-files/backup/%STAMP%/
if %errorlevel% neq 0 (
  echo.
  echo [X] 백업 실패 - n8n 이 켜져 있는지 확인하세요. 2_start_n8n.bat 을 먼저 실행합니다.
) else (
  echo.
  echo [OK] 백업 완료 - n8n-files\backup\%STAMP% 폴더를 확인하세요.
  start "" "%~dp0n8n-files\backup\%STAMP%"
)
pause
