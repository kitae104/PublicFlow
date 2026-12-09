# 3일 과정 개편 계획 (로컬 Docker + OpenAI)

> 2일 과정(n8n 클라우드 + Gemini)을 3일 과정(내 PC의 Docker n8n + OpenAI)으로 바꾼다.
> 하루 7시간 수업에서 **본 실습은 약 5시간**으로 잡고, 나머지 시간은 질문·따라잡기·"더 해보기"에 쓴다.
> 이 문서가 개편의 정본이다. `day1-workflow-spec.md`·`day2-project-spec.md`의 노드 구조는
> 그대로 유효하며, 아래 "공통 결정"이 그 위에 덮어쓴다.

---

## 공통 결정

### 결정 T1: n8n은 내 PC의 Docker로 실행한다 (클라우드는 대안)

- 설치 키트: `setup-kit/` (원본) → `public/downloads/n8n-setup.zip` (수강생 배포용)
  - `1_install.bat` → 관리자 권한으로 `scripts/install.ps1` (가상화 확인, WSL2, Docker Desktop 설치)
  - `2_start_n8n.bat` → `scripts/start.ps1` (Docker Desktop 켜기 → `docker compose up -d` → 브라우저 열기)
  - `3_stop_n8n.bat`, `4_update_n8n.bat`, `5_backup_workflows.bat`(→ `n8n-files/backup/날짜`)
  - `docker-compose.yml`, `README.txt`
  - 파일 이름은 모두 영문(압축 풀 때 글자 깨짐 방지). zip은 `python tools/build_setup_zip.py`로 다시 만든다.
- 접속 주소는 모두 `http://localhost:5678`.
- 클라우드 안내(`prep/n8n-setup.html` 방법 ②)는 "집에서 Docker가 안 될 때의 대안"으로 남긴다.

### 결정 T2: PC와 파일을 주고받는 폴더는 `n8n-files` 하나다

n8n 2.0부터 `Read/Write Files from Disk` 노드는 기본적으로 `~/.n8n-files`
(컨테이너 안 `/home/node/.n8n-files`)만 읽고 쓸 수 있다. 따라서 compose는

```yaml
volumes:
  - n8n_data:/home/node/.n8n
  - ./n8n-files:/home/node/.n8n-files
```

로 둔다. 수강생에게는 **"설치 키트 폴더 안의 `n8n-files` = n8n 안의 `/home/node/.n8n-files`"**
한 줄만 가르친다. 실습에서 쓰는 경로는 항상 `/home/node/.n8n-files/...` 형태로 적는다.

### 결정 T3: 구글 연결은 본인 OAuth 클라이언트 하나로 세 자격증명을 만든다

로컬 n8n에는 `Sign in with Google` 버튼만으로 끝나는 관리형 OAuth가 없다. 준비 페이지
`prep/google.html`에서 구글 클라우드 콘솔에 프로젝트를 만들고 **Sheets·Drive·Gmail·Calendar API**
를 켠 뒤, OAuth 동의 화면(외부, 테스트 사용자에 본인 추가)과 **웹 애플리케이션** 클라이언트를
하나 만든다.

- 승인된 리디렉션 URI: `http://localhost:5678/rest/oauth2-credential/callback`
- 같은 Client ID·Secret을 `Google Sheets`·`Gmail`·`Google Calendar` 자격증명 세 곳에 넣는다.
- 테스트 모드 앱은 7일마다 다시 로그인해야 한다(`invalid_grant`). 3일 과정에는 문제없다.
- Client Secret은 만들 때 한 번만 보이므로 메모장에 바로 복사한다.

### 결정 T4: AI는 `OpenAI Chat Model`, 모델은 `gpt-5-mini`

- 노드: `@n8n/n8n-nodes-langchain.lmChatOpenAi` (n8n이 붙이는 기본 이름 `OpenAI Chat Model`, 두 번째는 `OpenAI Chat Model1`)
- `Google Gemini Chat Model`을 쓰던 자리를 모두 이 노드로 바꾼다. 부모 노드(`Basic LLM Chain`,
  `Information Extractor`)와 결과 표현식(`{{ $json.text }}`, `$json.output.…`)은 그대로다.
- 모델: `gpt-5-mini` (노드 기본값). 강의에서는 "목록에 `gpt-5-mini`가 선택되어 있는지 확인"하는 단계를 둔다.
- 자격증명 이름: `OpenAI account`. API 키는 `prep/openai.html`에서 만든다. **선불 크레딧 $5 충전이 필요**하며
  3일 실습 전체 비용은 보통 $1 미만이다. 사용 한도(budget) 설정을 함께 안내한다.
- 음성 → 글자 변환은 `OpenAI` 노드(`@n8n/n8n-nodes-langchain.openAi`)의 `Audio › Transcribe a Recording`.

### 결정 T5: 로컬이라 안 되는 것은 쓰지 않는다

- 인터넷에서 내 PC로 들어오는 웹훅(텔레그램 Trigger, 외부 서비스 Webhook)은 쓰지 않는다.
  텔레그램은 **보내기만** 한다(밖으로 나가는 요청은 문제없다).
- 폼 트리거 주소(`http://localhost:5678/form/...`)는 **내 PC에서만** 열린다. 옆 사람 폰으로 응답받는
  시연은 Google Forms를 쓰는 설문 실습(P5)에서만 한다.
- 스케줄 트리거는 PC가 켜져 있고 Docker가 실행 중일 때만 동작한다. 해당 강의에 명시한다.

---

## 시간표 (하루 본 실습 약 5시간)

| 일차 | 순서 | 내용 | 분 | 파일 |
|---|---|---|---|---|
| 1 | 준비 | 오리엔테이션·개념 지도 | 20 | `prep/glossary.html` |
| 1 | S1 | Docker로 n8n 설치·실행 | 60 | `prep/docker.html` |
| 1 | 01 | 첫 워크플로우 | 30 | `day1/01.html` |
| 1 | 02 | 데이터 흐름과 표현식 | 30 | `day1/02.html` |
| 1 | S2 | 구글 클라우드 연결 준비 | 50 | `prep/google.html` |
| 1 | 03 | 구글 시트 자동 기록 | 40 | `day1/03.html` |
| 1 | 04 | 이메일 자동 발송 | 30 | `day1/04.html` |
| 2 | S3 | OpenAI API 키 | 20 | `prep/openai.html` |
| 2 | 05 | 캘린더 일정 | 30 | `day1/05.html` |
| 2 | 06 | AI 안내문 (OpenAI) | 40 | `day1/06.html` |
| 2 | 07 | 조건 분기 | 30 | `day1/07.html` |
| 2 | 08 | 폼으로 접수받기 | 40 | `day1/08.html` |
| 2 | P1 | 공문서 요약과 기한 등록 | 60 | `day2/p1.html` |
| 2 | P2 | 매일 아침 민원 브리핑 봇 | 40 | `day2/p2.html` |
| 2 | P3 | 보도자료 초안 작성기 (신규) | 40 | `day2/p3.html` |
| 3 | P4 | 엑셀 오류 찾기 (구 P3) | 50 | `day3/p4.html` |
| 3 | P5 | 설문 자동 분석 보고서 (구 P4) | 60 | `day3/p5.html` |
| 3 | P6 | 내 PC 폴더 공문 일괄 요약 (신규) | 50 | `day3/p6.html` |
| 3 | P7 | 회의 녹음 → 회의록 자동 작성 (신규) | 50 | `day3/p7.html` |
| 3 | P8 | 업무 도우미 AI 챗봇 (신규) | 50 | `day3/p8.html` |
| 3 | 마무리 | 내 업무 자동화 설계 | 30 | `wrapup/my-workflow.html` |

- 1일차 강의 파일(01~08)은 `day1/`에 그대로 두되, 05~08의 표시 일차를 "2일차"로 바꾼다(그림 id `fig-d1-…`은 유지).
- 구 P3·P4 파일은 `day3/p4.html`·`day3/p5.html`로 옮기고 표시 번호만 바꾼다. 그림 id `fig-d2-p3-…`, 내려받기
  파일 이름 `day2-p3*.json` 등은 바꾸지 않는다(캡처 도구·기존 링크 보존).
- 텔레그램 봇 만들기(`prep/day2.html`)는 1일차 끝 숙제로 안내한다.
- 추가자료: 날씨 알리미, 수강생 등록과 행사 공지(기존). 각 강 "더 해보기"가 남는 시간을 채운다.

---

## 신규 실습 사양 요약

### P3 보도자료 초안 작성기 (2일차, 40분)

`보도자료 입력 폼`(사업명·일시·장소·대상·핵심 내용·담당부서·연락처) → `보도자료 작성`(Basic LLM Chain + OpenAI)
→ `SNS 홍보 문구`(Basic LLM Chain + OpenAI, 폼에서 부챗살) → `한 건으로 합치기`(Merge, combine by position)
→ `검토 메일`(Gmail, 본인 주소). 새 개념: 한 입력에서 AI 두 개를 나란히 돌리고 Merge로 모으기.

### P6 내 PC 폴더 공문 일괄 요약 (3일차, 50분)

`수동 실행` → `공문 PDF 읽기`(Read Files, `/home/node/.n8n-files/inbox/*.pdf`) → `PDF 텍스트 추출`
→ `AI 한 줄 요약`(Information Extractor: 문서제목·발신기관·제출기한·요약) → `표로 정리`(Set)
→ `엑셀 파일 만들기`(Convert to File, xlsx) → `요약 파일 저장`(Write File, `/home/node/.n8n-files/공문요약_{날짜}.xlsx`).
새 개념: 내 PC 폴더를 읽고 쓰기(로컬 설치의 장점), 여러 파일 한 번에 처리.

### P7 회의 녹음 → 회의록 자동 작성 (3일차, 50분)

`녹음 파일 업로드 폼`(파일 필드 라벨 `AUDIO`) → `음성 받아쓰기`(OpenAI Transcribe) → `회의록 정리`(Basic LLM Chain + OpenAI,
안건·논의·결정·할 일 형식) 와 `할 일 추출`(Information Extractor → 시트에 할 일 행 추가) → `회의록 메일`.
샘플 녹음: `public/downloads/day3-p7-sample.wav` (가상 회의, TTS 생성). OpenAI 음성 변환은 25MB 제한.

### P8 업무 도우미 AI 챗봇 (3일차, 50분)

`채팅 시작`(Chat Trigger) → `업무 도우미`(AI Agent) ← `OpenAI Chat Model`, `대화 기억`(Simple Memory),
`업무 안내 시트 조회`(Google Sheets Tool, `업무안내` 탭: 업무·담당부서·담당자·내선·처리기한·근거·안내문).
새 개념: AI가 스스로 도구를 골라 쓰는 "에이전트". 시스템 메시지로 "시트에 없는 내용은 모른다고 답할 것".

---

## 캡처가 새로 필요한 곳

각 페이지의 `<figure class="capture" id="fig-…">` 자리표시자로 남겨 두고 `python tools/apply_captures.py --list`
로 목록을 뽑는다. 새 그림 id 접두어: `fig-docker-`, `fig-google-`, `fig-openai-`, `fig-d2-p3n-`(보도자료),
`fig-d3-p6-`, `fig-d3-p7-`, `fig-d3-p8-`.
