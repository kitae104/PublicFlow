# =====================================================================
#  n8n 수업용 - Docker Desktop 자동 설치 스크립트 (Windows 10/11)
#  1_install.bat 이 관리자 권한으로 이 파일을 실행합니다.
#  하는 일: 가상화 확인 -> WSL2 켜기 -> Docker Desktop 설치 -> 재부팅 안내
# =====================================================================
$ErrorActionPreference = 'Continue'
$needReboot = $false

function Title($t) { Write-Host ""; Write-Host "==== $t ====" -ForegroundColor Cyan }
function Ok($t)    { Write-Host "  [OK] $t" -ForegroundColor Green }
function Warn($t)  { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Fail($t)  { Write-Host "  [X]  $t" -ForegroundColor Red }

Write-Host ""
Write-Host "  n8n 수업 환경 자동 설치를 시작합니다." -ForegroundColor White
Write-Host "  (중간에 창을 닫지 마세요. 10~20분 정도 걸릴 수 있습니다.)"

# ---------------------------------------------------------------------
Title "1/5  Windows 버전 확인"
$build = [int](Get-CimInstance Win32_OperatingSystem).BuildNumber
if ($build -lt 19041) {
    Fail "Windows 빌드 $build 입니다. Windows 10 (2004 이상) 또는 Windows 11 이 필요합니다."
    Fail "Windows 업데이트를 먼저 진행한 뒤 다시 실행하세요."
    exit 1
}
Ok "Windows 빌드 $build - 지원되는 버전입니다."

# ---------------------------------------------------------------------
Title "2/5  CPU 가상화(BIOS) 확인"
$cs  = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
if ($cs.HypervisorPresent -or $cpu.VirtualizationFirmwareEnabled) {
    Ok "가상화가 켜져 있습니다."
} else {
    Fail "CPU 가상화가 꺼져 있는 것 같습니다."
    Warn "강의자료의 [1단계 - BIOS에서 가상화 켜기]를 따라 설정한 뒤 다시 실행하세요."
    Warn "(설치는 계속 진행할 수 있지만, 가상화가 꺼져 있으면 Docker가 실행되지 않습니다.)"
    $ans = Read-Host "  그래도 계속 설치할까요? (Y/N)"
    if ($ans -notmatch '^[Yy]') { exit 1 }
}

# ---------------------------------------------------------------------
Title "3/5  WSL2 / 가상 머신 플랫폼 켜기"
foreach ($f in @('Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform')) {
    $state = (Get-WindowsOptionalFeature -Online -FeatureName $f).State
    if ($state -eq 'Enabled') {
        Ok "$f 이미 켜져 있음"
    } else {
        Write-Host "  $f 켜는 중..."
        $r = Enable-WindowsOptionalFeature -Online -FeatureName $f -All -NoRestart
        if ($r.RestartNeeded) { $needReboot = $true }
        Ok "$f 켜짐"
    }
}
Write-Host "  WSL 최신 버전 설치/업데이트 중..."
wsl.exe --install --no-distribution 2>&1 | Out-Null
wsl.exe --update 2>&1 | Out-Null
wsl.exe --set-default-version 2 2>&1 | Out-Null
Ok "WSL2 준비 완료 (재부팅 후 완전히 적용됩니다)"

# ---------------------------------------------------------------------
Title "4/5  Docker Desktop 설치"
$dockerExe = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
if (Test-Path $dockerExe) {
    Ok "Docker Desktop 이 이미 설치되어 있습니다."
} elseif (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host "  winget 으로 Docker Desktop 다운로드/설치 중... (약 500MB, 수 분 소요)"
    winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
    if (Test-Path $dockerExe) { Ok "Docker Desktop 설치 완료"; $needReboot = $true }
    else { Fail "설치에 실패했습니다. 강의자료의 [수동 설치] 방법을 따라주세요." }
} else {
    Fail "winget 을 찾을 수 없습니다. 브라우저에서 Docker Desktop 설치 파일을 직접 받아주세요."
    Start-Process "https://www.docker.com/products/docker-desktop/"
}

# 현재 로그인한 사용자를 docker-users 그룹에 추가 (권한 오류 방지)
try {
    $user = $cs.UserName
    if ($user) {
        Add-LocalGroupMember -Group 'docker-users' -Member $user -ErrorAction Stop
        Ok "$user 를 docker-users 그룹에 추가했습니다."
    }
} catch {
    if ($_.Exception.Message -match 'already') { Ok "docker-users 그룹 설정 완료" }
}

# ---------------------------------------------------------------------
Title "5/5  마무리"
if ($needReboot) {
    Write-Host ""
    Write-Host "  설치가 끝났습니다. 변경 사항을 적용하려면 재부팅이 필요합니다." -ForegroundColor Green
    Write-Host "  재부팅 후 [Docker Desktop]을 한 번 실행해서 약관에 동의(Accept)하고," -ForegroundColor Green
    Write-Host "  그 다음 2_start_n8n.bat 을 더블클릭하세요." -ForegroundColor Green
    $ans = Read-Host "`n  지금 재부팅할까요? (Y/N)"
    if ($ans -match '^[Yy]') { Restart-Computer -Force }
} else {
    Write-Host "  모든 준비가 이미 되어 있습니다! 2_start_n8n.bat 을 실행하세요." -ForegroundColor Green
}
