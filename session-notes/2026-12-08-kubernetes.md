## 세션 요약: 2026-12-08

`~/projects/mst` 세션에서 작업하다가 과제와 무관한 학습 자료를 이 폴더로 옮겼습니다. 이 노트는 여기서 새 세션을 열었을 때 이어서 작업할 수 있도록 남깁니다.

- 지금 공부하는 것: **쿠버네티스(k8s) 개념**
  - 계기: 유튜브 쇼츠 "Prequal 유튜브 로드밸런서 원리 - Google NSDI 2024"를 보다가, 영상에 나온 "k8s 컨테이너 자원 관리(CPU 할당량, 남는 CPU 빌려 쓰기)"를 이해하려고 시작
  - 목표 수준: 클러스터 운영이 아니라 **사용자로서 아는 수준**. 파드·Deployment·Service·Job이 무엇인지 설명하고, `kubectl get / describe / logs`로 상태를 보고, `Pending`·`OOMKilled`의 이유를 읽고, requests·limits를 정할 수 있는 정도

- 지금까지 이해한 것 (대화로 확인한 내용)
  - k8s는 Kubernetes의 줄임말 (K와 s 사이 글자 8개)
  - 서버 자원을 노드로 "나누는" 것이 아니라 **서버 여러 대(노드)를 하나로 "묶어"** 그 위에 컨테이너를 배치하는 시스템
  - "서버별로 서비스를 띄우고 k8s로 관리한다"는 방향은 맞지만, **어느 서버에 띄울지는 사람이 정하지 않는다.** 원하는 상태만 적으면 쿠버네티스가 배치하고 유지함
  - Docker Compose는 서버 1대에서 손으로 띄우는 것, 쿠버네티스는 여러 대에서 자동으로 하는 것
  - requests는 최소 보장량(배치할 때 기준), limits는 상한(메모리는 넘으면 죽고 CPU는 넘으면 느려짐)
  - 클라이언트·서버, 포트, API, GET·POST 같은 백엔드 기초는 앞선 대화에서 정리함 (서버는 "포트에 앉아 요청을 기다리는 프로그램")

- 끝낸 것
  - `kubernetes/k8s-basics.html`: 개념 문서 10개 절 (어떤 문제를 푸는가, 구성 요소, 원하는 상태를 적는 방식, 자주 보는 오브젝트, 자원 관리, Docker Compose와 비교, 데이터 엔지니어에게 닿는 곳, 명령 모음). 화면을 캡처해 그림이 제대로 나오는 것까지 확인
  - `kubernetes/README.md`, `kubernetes/manifests/` 7개: minikube로 노드 3대짜리 클러스터를 만들어 확인하는 실습 10단계
  - `readonly-view/`를 `~/projects/mst/practice/`에서 이 폴더로 옮김. 문서 안의 경로 표기도 맞춤
  - `CLAUDE.md` 작성 (폴더 설명, 작업 원칙, 환경)

- 다음에 할 것
  1. **쿠버네티스 실습을 처음부터 끝까지 실제로 돌려 검증.** Rancher Desktop을 켠 뒤 `kubernetes/README.md`의 0단계부터 진행. 오류가 나면 README와 YAML을 고치고, 다 되면 README 첫머리의 상태 줄("파일만 작성, 실행해 보지 않음")을 고침
  2. 사용자가 직접 실습을 따라가며 단계마다 "확인할 것"을 눈으로 확인. 막히는 곳은 `kubectl describe`의 Events와 `kubectl logs`를 같이 읽기
  3. 실습이 끝나면 `minikube delete -p mst-k8s`로 클러스터 삭제
  4. 이어서 볼 만한 주제 (사용자가 정함): Helm 차트로 설치하기, Airflow의 KubernetesPodOperator, Namespace와 자원 할당량(ResourceQuota), HPA로 개수 자동 조절

- 막힌 부분/주의할 점
  - **쿠버네티스 실습은 한 번도 실행하지 않았음.** 작성 당시 Docker가 꺼져 있어 YAML 문법만 확인함. 명령이나 설정에 오류가 있을 수 있음
    - 특히 확인할 곳: `minikube start --nodes 3 --memory 1800`이 Rancher Desktop의 가상 머신 메모리 안에서 뜨는지, `04-memory-hog.yaml`이 실제로 `OOMKilled`가 되는지, `07-postgres.yaml`의 PVC가 minikube 다중 노드에서 정상적으로 붙는지(파드가 다른 노드로 옮겨 가면 데이터가 안 보일 수 있음), 8단계 `kubectl drain`이 PVC를 가진 `pg` 파드 때문에 막히지 않는지
  - 맥 메모리 16GB. minikube 3노드와 다른 컨테이너를 같이 켜면 빠듯함. 안 되면 `--nodes 2`로 줄임
  - `readonly-view`의 컨테이너(`mst-practice-readonly-view`)는 옛 경로(`~/projects/mst/practice/readonly-view/sql`)를 물고 만들어졌음. 새 위치에서 `docker compose up -d`를 하면 컨테이너가 다시 만들어지고, 데이터 볼륨(`readonly-view_pgdata`)은 폴더 이름이 같아 그대로 이어짐. 이 동작은 옮긴 뒤 아직 확인하지 않음
  - DBeaver 연결 설정(`localhost:55432`, DB `tqmes`, 계정 `mz_reader`/`mes_admin`)은 그대로 쓸 수 있음
  - 12/8에 git 저장소로 만들고 첫 커밋을 함. GitHub 원격 저장소는 아직 없음 (만들지 사용자 확인 대기)
