# =====================================================================
#  n8n 실행 스크립트 - Docker Desktop을 켜고 n8n 컨테이너를 실행합니다.
# =====================================================================
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# PC 와 파일을 주고받는 폴더 (n8n 안에서는 /home/node/.n8n-files)
foreach ($d in @('n8n-files', 'n8n-files\inbox', 'n8n-files\backup')) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
}

Write-Host ""
Write-Host "==== n8n 실행 준비 ====" -ForegroundColor Cyan

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "  [X] Docker 가 설치되어 있지 않습니다. 1_install.bat 을 먼저 실행하세요." -ForegroundColor Red
    exit 1
}

# Docker 엔진이 꺼져 있으면 Docker Desktop 실행
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Docker Desktop 을 시작합니다... (처음엔 1~2분 걸립니다)"
    $exe = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
    if (Test-Path $exe) { Start-Process $exe }
    $sec = 0
    do {
        Start-Sleep -Seconds 3; $sec += 3
        Write-Host "." -NoNewline
        docker info *> $null
    } while ($LASTEXITCODE -ne 0 -and $sec -lt 240)
    Write-Host ""
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  [X] Docker 가 시작되지 않았습니다." -ForegroundColor Red
        Write-Host "      Docker Desktop 창에서 약관 동의(Accept)를 했는지 확인하고 다시 실행하세요." -ForegroundColor Yellow
        exit 1
    }
}
Write-Host "  [OK] Docker 실행 중" -ForegroundColor Green

Write-Host "  n8n 이미지를 내려받고 실행합니다... (처음 1회는 몇 분 걸립니다)"
docker compose pull
docker compose up -d
if ($LASTEXITCODE -ne 0) {
    Write-Host "  [X] n8n 실행 실패. 강의자료의 [문제 해결]을 확인하세요." -ForegroundColor Red
    exit 1
}

Write-Host "  n8n 이 켜지기를 기다리는 중..."
$sec = 0
do {
    Start-Sleep -Seconds 2; $sec += 2
    try { $ok = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 http://localhost:5678/healthz).StatusCode -eq 200 } catch { $ok = $false }
} while (-not $ok -and $sec -lt 120)

Write-Host ""
Write-Host "  [OK] n8n 실행 완료!  ->  http://localhost:5678" -ForegroundColor Green
Start-Process "http://localhost:5678"
