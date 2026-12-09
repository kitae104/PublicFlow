"""setup-kit/ 폴더를 수강생 배포용 public/downloads/n8n-setup.zip 으로 묶는다.

사용법:  python tools/build_setup_zip.py
- 압축 안의 최상위 폴더 이름은 n8n-setup 이다 (압축을 풀면 n8n-setup 폴더 하나가 생김).
- .gitkeep 은 넣지 않지만 빈 폴더(n8n-files/inbox)는 폴더 항목으로 남긴다.
- 파일 이름은 모두 영문이라 Windows 탐색기 압축 풀기에서 글자가 깨지지 않는다.
주의: python3 는 이 머신에서 스토어 스텁이므로 반드시 python 을 쓸 것.
"""
import sys
import zipfile
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
KIT = ROOT / "setup-kit"
OUT = ROOT / "public" / "downloads" / "n8n-setup.zip"
TOP = "n8n-setup"


def main() -> int:
    if not KIT.is_dir():
        print(f"FAIL: {KIT} 가 없습니다")
        return 1
    count = 0
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(KIT.rglob("*")):
            rel = path.relative_to(KIT).as_posix()
            if path.name == ".gitkeep":
                continue
            if path.is_dir():
                zf.writestr(f"{TOP}/{rel}/", "")
                continue
            zf.write(path, f"{TOP}/{rel}")
            count += 1
    print(f"OK: {OUT.relative_to(ROOT).as_posix()} ({count}개 파일, {OUT.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
