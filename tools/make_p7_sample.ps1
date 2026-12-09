# 3일차 P7 실습용 가상 회의 녹음(WAV) 생성
#
# 출력: public/downloads/day3-p7-sample.wav  (16 kHz, 16bit, 모노)
# Windows 기본 음성 합성(System.Speech)으로 만든다. 한국어 음성 "Microsoft Heami Desktop"이 필요하다.
# 한국어 음성이 하나뿐이므로 발언자마다 말 빠르기·높낮이를 조금씩 바꾸고, 대화 안에서 서로 이름을 부르게 했다.
# 내용은 모두 가상이다(실제 기관·인물·행사와 무관).
#
# 사용법 (PowerShell):  powershell -ExecutionPolicy Bypass -File tools\make_p7_sample.ps1
# 이 파일은 Windows PowerShell 5.1에서 한글이 깨지지 않도록 UTF-8(BOM 포함)으로 저장한다.

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Speech

$root = Split-Path -Parent $PSScriptRoot
$out  = Join-Path $root 'public\downloads\day3-p7-sample.wav'

$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$voice = $synth.GetInstalledVoices() |
    Where-Object { $_.Enabled -and $_.VoiceInfo.Culture.Name -eq 'ko-KR' } |
    Select-Object -First 1
if (-not $voice) {
    Write-Error '한국어(ko-KR) 음성이 설치되어 있지 않습니다. 설정 > 시간 및 언어 > 음성에서 한국어 음성을 추가하세요.'
}
$voiceName = $voice.VoiceInfo.Name
Write-Host "음성: $voiceName"

# 발언자별 말투 (rate: SSML prosody rate, pitch: SSML prosody pitch)
$speakers = @{
    '팀장' = @{ rate = '-5%';  pitch = '-15%' }   # 김민준 팀장 (진행)
    '이'   = @{ rate = '+5%';  pitch = '+10%' }   # 이서연 주무관 (행사 준비)
    '박'   = @{ rate = '+12%'; pitch = '-5%'  }   # 박지훈 주무관 (예산·홍보)
}

$lines = @(
    @('팀장', '네, 그럼 12월 14일 월요일 문화예술팀 주간 업무회의 시작하겠습니다. 오늘 안건은 연말 나눔 음악회 준비, 예산, 그리고 홍보입니다. 먼저 이서연 주무관, 행사 준비 상황 말씀해 주세요.'),
    @('이',   '네, 이서연입니다. 음악회는 12월 23일 수요일 저녁 7시, 시민회관 대공연장에서 합니다. 출연진 섭외는 끝났고요, 무대 음향 업체와 계약만 남았습니다. 음향 업체 계약은 제가 12월 16일까지 마무리하겠습니다.'),
    @('팀장', '좋습니다. 박지훈 주무관, 예산은 어떻게 됐나요?'),
    @('박',   '네, 박지훈입니다. 전체 예산 천이백만 원 가운데 현재 팔백만 원이 집행 예정입니다. 다만 관객 간식비가 조금 부족해서, 예비비 사용 신청을 제가 12월 17일까지 올리겠습니다.'),
    @('팀장', '알겠습니다. 홍보는요?'),
    @('박',   '홍보 포스터 시안은 나왔습니다. 시청 누리집과 에스엔에스에는 이번 주 금요일, 12월 18일에 게시하려고 합니다. 게시도 제가 맡겠습니다.'),
    @('팀장', '포스터 시안은 제가 내일, 12월 15일까지 검토해서 의견 드리겠습니다. 그리고 지난번에 말한 주차 안내는 정해졌나요?'),
    @('이',   '그건 아직 시민회관과 협의 중이라서, 다음 회의 때 다시 말씀드리겠습니다.'),
    @('팀장', '네, 정리하겠습니다. 음악회는 예정대로 12월 23일에 진행합니다. 음향 계약은 이서연 주무관이 16일까지, 예비비 신청은 박지훈 주무관이 17일까지, 홍보 게시는 박지훈 주무관이 18일에 합니다. 포스터 검토는 제가 15일까지 하겠습니다. 다음 회의는 12월 21일 월요일 오전 10시입니다. 수고하셨습니다.')
)

$sb = New-Object System.Text.StringBuilder
[void]$sb.Append('<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="ko-KR">')
[void]$sb.Append("<voice name=`"$voiceName`">")
[void]$sb.Append('<break time="600ms"/>')
foreach ($l in $lines) {
    $s = $speakers[$l[0]]
    $text = [System.Security.SecurityElement]::Escape($l[1])
    [void]$sb.Append("<prosody rate=`"$($s.rate)`" pitch=`"$($s.pitch)`">$text</prosody>")
    [void]$sb.Append('<break time="900ms"/>')
}
[void]$sb.Append('</voice></speak>')

$fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(
    16000,
    [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen,
    [System.Speech.AudioFormat.AudioChannel]::Mono)

$synth.SetOutputToWaveFile($out, $fmt)
$synth.SpeakSsml($sb.ToString())
$synth.SetOutputToNull()
$synth.Dispose()

$info = Get-Item $out
$seconds = [math]::Round(($info.Length - 44) / 32000, 1)
Write-Host ("OK: {0} ({1:N0} bytes, 약 {2}초)" -f $info.FullName, $info.Length, $seconds)
