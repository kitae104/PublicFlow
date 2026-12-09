@echo off
chcp 65001 >nul
title n8n 시작
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start.ps1"
echo.
pause
