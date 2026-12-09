공무원을 위한 n8n — 수업용 설치 키트
=====================================

강의자료: https://kitae-n8n.vercel.app  →  준비 S1 "Docker로 n8n 설치하기"

[처음 한 번]
  1_install.bat        더블클릭 → 팝업에서 [예]
                       (가상화 확인 → WSL2 → Docker Desktop 설치, 10~20분)
                       끝나면 재부팅 → Docker Desktop 을 한 번 열어 약관 동의(Accept)

[수업 때마다]
  2_start_n8n.bat      n8n 켜기. 브라우저에 http://localhost:5678 이 열립니다.
  3_stop_n8n.bat       n8n 끄기. 작업한 내용은 그대로 남습니다.

[가끔]
  4_update_n8n.bat     n8n 최신 버전으로 올리기
  5_backup_workflows.bat  모든 워크플로우를 n8n-files\backup 에 파일로 저장

[폴더]
  n8n-files            PC 와 n8n 이 함께 쓰는 폴더입니다.
                       n8n 안에서는  /home/node/.n8n-files  라는 이름으로 보입니다.
  n8n-files\inbox      3일차 "공문 일괄 요약" 실습에서 PDF 를 넣는 곳

주의: 이 폴더를 통째로 다른 곳으로 옮기거나 이름을 바꾸지 마세요.
      옮겼다면 3_stop_n8n.bat → 2_start_n8n.bat 순서로 다시 켜면 됩니다.
