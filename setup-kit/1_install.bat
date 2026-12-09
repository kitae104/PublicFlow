@echo off
chcp 65001 >nul
title n8n 수업 - Docker 자동 설치
rem ---- 관리자 권한이 아니면 관리자 권한으로 다시 실행 ----
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo 관리자 권한이 필요합니다. 팝업 창에서 [예]를 눌러주세요.
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1"
echo.
pause
