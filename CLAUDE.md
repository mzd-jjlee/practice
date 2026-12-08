# practice: 학습용 실습 모음

특정 프로젝트에 속하지 않는 학습 자료와 실습을 주제별 폴더로 모아 둡니다.
작업 기록은 `session-notes/`에 있으니, 새 세션은 가장 최근 파일부터 읽습니다.

## 사용자

- 메가존 데이터 엔지니어. Airflow, SQL, Docker Compose는 써 봤고, 쿠버네티스와 백엔드·인프라 쪽은 배우는 중입니다.
- 직접 손으로 해 보며 익히려는 목적이므로, 다 만들어 주기보다 **무대를 깔고 단계별로 확인할 것을 안내**하는 방식을 우선합니다. 막힌 곳은 같이 봅니다.

## 폴더

| 폴더 | 내용 | 상태 |
|---|---|---|
| `kubernetes/` | 쿠버네티스 개념 문서(`k8s-basics.html`)와 minikube 실습(`README.md`, `manifests/`) | 파일만 작성. 클러스터에서 실행해 보지 않음 |
| `readonly-view/` | PostgreSQL로 "읽기 전용 뷰 + 읽기 전용 계정"을 확인하는 실습 (Docker Compose) | DBeaver로 접속해 뷰 조회와 권한 거부까지 확인함 |
| `session-notes/` | 날짜별 작업 기록 (끝낸 것, 다음에 할 것, 주의할 점) | |

## 작업 원칙

- 답변과 문서는 한국어로 작성합니다.
- 새 주제는 `주제이름/` 폴더를 만들고 그 안에 `README.md`(실습 순서)를 둡니다. 개념 설명은 그림이 많은 HTML 문서로 만듭니다 (파일 하나로 열리게, 외부 파일 참조 없이).
- 실행해 보지 않은 실습은 README 첫머리에 그렇게 적습니다. 실행해서 확인한 뒤에 상태를 고칩니다.
- 비밀번호는 로컬 실습 전용 값만 쓰고, 그 사실을 파일에 적습니다.
- 실습용 컨테이너와 클러스터는 끝나면 내립니다. 맥 메모리가 16GB라 켜 둔 채로 두지 않습니다.
- git으로 관리합니다. 커밋과 푸시는 사용자가 요청할 때만 합니다.

## 환경

- macOS, Apple M1 Pro, 메모리 16GB
- Rancher Desktop(도커). 맥을 켠 뒤에는 Rancher Desktop을 직접 실행해야 `docker`가 됩니다. Rancher Desktop 자체의 쿠버네티스 기능이 켜져 있는지는 확인하지 못했고, 실습은 그것과 별개로 `minikube`를 씁니다.
- 설치된 것: `docker`, `kubectl`, `minikube`, `helm`, `uv`, `ollama`(모델 `qwen2.5:7b`)
- 파이썬 실행은 `uv run`을 씁니다.

## 관련 자료 (다른 폴더)

실습의 배경이 된 신흥MST 과제 자료는 `~/projects/mst/`에 있습니다. 이 폴더의 실습은 그 과제의 구성이 아니라 개념 학습용입니다.

| 파일 | 내용 |
|---|---|
| `~/projects/mst/research/data-engineering-stack.html` | 운영 DB의 데이터를 어디로 어떻게 옮기는가, 기술 스택 지도 |
| `~/projects/mst/research/mes-db-typical.html` | MES DB의 일반적인 구조와 테이블 관계도 |
| `~/projects/mst/research/mes-data-flow-team.html` | MES 연계 방식과 사업계획서의 구성 |
