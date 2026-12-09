"""3일차 P6 실습용 가상 공문 PDF 4장을 만들어 zip으로 묶는다.

출력: public/downloads/day3-p6-samples.zip
      (안에 doc1.pdf ~ doc4.pdf, 최상위 폴더 없음 — n8n-files\\inbox 에 그대로 풀면 된다)

모두 가상 기관·가상 내용이다. 실제 기관·인물·사업과 무관하다.
  doc1  한빛도 기획조정관        제출기한 2026-12-22 (설명회 날짜 12-16 섞임)
  doc2  한빛시 안전총괄과        제출기한 2026-12-15 (점검 기간 12-01~12-10 섞임)
  doc3  한빛도 인재개발원        제출기한 없음 (교육 안내)
  doc4  한빛시 문화관광과        제출기한 2027-01-08 (행사일 12-20 섞임)

HTML을 만들어 Microsoft Edge 헤드리스 인쇄(--print-to-pdf)로 PDF를 만든다.
글자 PDF이므로 n8n의 Extract from File(PDF)로 글자를 뽑을 수 있다(스캔본 아님).

사용법: python tools/make_p6_samples.py
"""
import subprocess
import sys
import tempfile
import time
import zipfile
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "public" / "downloads" / "day3-p6-samples.zip"

EDGE_CANDIDATES = [
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
]

CSS = """
@page { size: A4; margin: 22mm 20mm; }
body { font-family: 'Malgun Gothic', sans-serif; font-size: 11.5pt; line-height: 1.75; color: #111; }
.org { text-align: center; font-size: 20pt; font-weight: bold; letter-spacing: 4px; margin-bottom: 18px; }
.meta td { padding: 2px 8px 2px 0; vertical-align: top; }
.meta td:first-child { font-weight: bold; width: 60px; }
hr { border: 0; border-top: 2px solid #333; margin: 14px 0; }
.title { font-weight: bold; }
ol { padding-left: 22px; }
.sender { text-align: center; font-size: 17pt; font-weight: bold; letter-spacing: 3px; margin-top: 36px; }
.foot { margin-top: 28px; font-size: 9.5pt; color: #444; border-top: 1px solid #999; padding-top: 6px; }
.fake { margin-top: 10px; font-size: 9pt; color: #777; }
"""

# (파일명, 기관명, 수신, 제목, 본문 목록, 붙임, 발신명의, 시행번호·날짜·담당)
DOCS = [
    (
        "doc1.pdf",
        "한 빛 도",
        "수신자 참조(각 시·군 기획예산담당관)",
        "2027년도 주요업무계획 제출 요청",
        [
            "관련: 한빛도 기획조정관-3120(2026. 11. 28.)",
            "2027년도 도정 운영 방향을 수립하고자 각 시·군의 주요업무계획을 아래와 같이 요청하오니 기한 내 제출하여 주시기 바랍니다.",
            "작성 내용: 2027년 핵심 추진 과제 5개 이내, 과제별 추진 일정과 소요 예산, 2026년 성과 요약",
            "작성 설명회: 2026. 12. 16.(수) 14:00, 도청 별관 2층 대회의실 (각 시·군 담당자 1명 참석)",
            "제출 기한: <b>2026. 12. 22.(화) 18:00까지</b> 업무관리시스템으로 제출",
            "문의: 기획조정관 정책기획팀 주무관 가상일 (내선 2214)",
        ],
        "붙임  1. 주요업무계획 작성 서식 1부.  2. 작성 예시 1부.  끝.",
        "한 빛 도 지 사",
        "시행 기획조정관-3245 (2026. 12. 2.)  |  협조  정책기획팀",
    ),
    (
        "doc2.pdf",
        "한 빛 시",
        "각 읍·면·동장",
        "겨울철 다중이용시설 안전점검 결과 제출",
        [
            "관련: 한빛시 안전총괄과-1877(2026. 11. 20.)",
            "겨울철 화재·한파 사고를 예방하기 위하여 관내 다중이용시설에 대한 안전점검을 실시하고 그 결과를 제출하여 주시기 바랍니다.",
            "점검 기간: 2026. 12. 1.(화) ~ 12. 10.(목)",
            "점검 대상: 경로당, 작은도서관, 주민센터 체력단련실 등 읍·면·동 관리 시설 전체",
            "점검 항목: 소화기 비치·유효기간, 난방기 주변 가연물, 비상구 확보, 동파 우려 배관",
            "결과 제출: <b>2026. 12. 15.(화)까지</b> 붙임 서식에 따라 안전총괄과로 제출",
            "문의: 안전총괄과 재난예방팀 주무관 가상이 (내선 5132)",
        ],
        "붙임  안전점검 결과 보고 서식 1부.  끝.",
        "한 빛 시 장",
        "시행 안전총괄과-1930 (2026. 11. 27.)  |  협조  재난예방팀",
    ),
    (
        "doc3.pdf",
        "한 빛 도 인 재 개 발 원",
        "수신자 참조(각 기관 교육 담당 부서)",
        "2027년 상반기 공무원 디지털 역량 강화 교육 운영 안내",
        [
            "한빛도 인재개발원에서는 공무원의 디지털 업무 역량을 높이기 위하여 2027년 상반기 교육 과정을 아래와 같이 운영함을 알려 드립니다.",
            "과정: 업무 자동화 입문(3일), 데이터 시각화 기초(2일), 생성형 AI 활용 실무(2일)",
            "운영 기간: 2027. 2월 ~ 6월, 과정별 월 1회 운영",
            "교육 방법: 집합 교육(인재개발원 전산교육장) 및 온라인 실시간 교육 병행",
            "신청 방법: 과정별 개강 2주 전 인재개발원 교육관리시스템에서 개인별 신청 (별도 공문 회신 불필요)",
            "기관에서는 소속 직원에게 이 내용을 널리 안내하여 주시기 바랍니다.",
        ],
        "붙임  2027년 상반기 교육 과정 안내문 1부.  끝.",
        "한 빛 도 인 재 개 발 원 장",
        "시행 인재개발원-0981 (2026. 12. 1.)  |  협조  교육운영과",
    ),
    (
        "doc4.pdf",
        "한 빛 시",
        "수신자 참조(행사 참여 부서 및 읍·면·동)",
        "2026 한빛 겨울빛 축제 결과보고 및 정산서 제출 요청",
        [
            "관련: 한빛시 문화관광과-2541(2026. 11. 3.)",
            "2026 한빛 겨울빛 축제가 2026. 12. 20.(일) 한빛광장 일원에서 개최될 예정입니다. 행사에 참여하는 부서와 읍·면·동에서는 행사 종료 후 결과보고서와 정산서를 아래와 같이 제출하여 주시기 바랍니다.",
            "행사 일시: 2026. 12. 20.(일) 17:00 ~ 21:00",
            "제출 서류: 부스 운영 결과보고서 1부, 예산 집행 정산서 1부, 현장 사진 5매 이상",
            "제출 기한: <b>2027. 1. 8.(금)까지</b> 문화관광과 축제팀으로 제출",
            "기한 내 정산서를 제출하지 않으면 2027년 행사 지원 예산 배정 시 불이익이 있을 수 있습니다.",
            "문의: 문화관광과 축제팀 주무관 가상삼 (내선 3305)",
        ],
        "붙임  1. 결과보고서 서식 1부.  2. 정산서 서식 1부.  끝.",
        "한 빛 시 장",
        "시행 문화관광과-2790 (2026. 12. 3.)  |  협조  축제팀",
    ),
]


def find_edge() -> Path:
    for p in EDGE_CANDIDATES:
        if p.exists():
            return p
    sys.exit("msedge.exe 를 찾지 못했습니다. Microsoft Edge 설치 위치를 확인하세요.")


def build_html(org, to, title, items, attach, sender, foot) -> str:
    lis = "\n".join(f"<li>{it}</li>" for it in items)
    return f"""<!doctype html>
<html lang="ko"><head><meta charset="utf-8"><style>{CSS}</style></head>
<body>
<div class="org">{org}</div>
<table class="meta">
<tr><td>수신</td><td>{to}</td></tr>
<tr><td>(경유)</td><td></td></tr>
<tr><td>제목</td><td class="title">{title}</td></tr>
</table>
<hr>
<ol>
{lis}
</ol>
<p>{attach}</p>
<div class="sender">{sender}</div>
<div class="foot">{foot}<br>우 00000 한빛로 1 (가상 주소) / 전화 000-000-0000 / 공개구분 공개</div>
<div class="fake">※ 이 문서는 n8n 실습용 가상 공문입니다. 실제 기관·인물·사업과 무관합니다.</div>
</body></html>
"""


def wait_for_file(path: Path, timeout: float = 60.0) -> bool:
    last = -1
    end = time.time() + timeout
    while time.time() < end:
        if path.exists():
            size = path.stat().st_size
            if size > 0 and size == last:
                return True
            last = size
        time.sleep(1)
    return False


def main() -> int:
    edge = find_edge()
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        tmp = Path(tmp)
        pdfs = []
        for name, org, to, title, items, attach, sender, foot in DOCS:
            html = tmp / (Path(name).stem + ".html")
            html.write_text(build_html(org, to, title, items, attach, sender, foot), encoding="utf-8")
            pdf = tmp / name
            subprocess.run(
                [
                    str(edge),
                    "--headless=new",
                    "--disable-gpu",
                    "--no-pdf-header-footer",
                    f"--user-data-dir={tmp / 'edge-profile'}",
                    f"--print-to-pdf={pdf}",
                    html.as_uri(),
                ],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=120,
            )
            # msedge.exe 는 인쇄를 끝내기 전에 먼저 돌아오는 경우가 있어, 파일이 생기고 크기가 멈출 때까지 기다린다.
            if not wait_for_file(pdf):
                sys.exit(f"PDF 생성 실패: {name}")
            pdfs.append(pdf)
            print(f"  {name}: {pdf.stat().st_size:,} bytes")

        OUT.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as zf:
            for pdf in pdfs:
                zf.write(pdf, arcname=pdf.name)
    print(f"OK: {OUT.relative_to(ROOT).as_posix()} ({OUT.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
