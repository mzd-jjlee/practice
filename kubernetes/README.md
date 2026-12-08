# 쿠버네티스 기초 실습

노드 3대짜리 쿠버네티스 클러스터를 맥 안에 만들고, 개념 문서(`k8s-basics.html`, 이 폴더에 있음)에 나온 것을 직접 확인하는 실습입니다.
특정 프로젝트와 무관한 학습용입니다.

- 상태: **파일만 작성, 클러스터에서 실행해 보지 않음** (2026-12-08). 작성할 때 Docker가 꺼져 있었습니다. YAML 문법만 확인했습니다.
- 준비물: Rancher Desktop(도커)이 켜져 있어야 합니다. `minikube`와 `kubectl`은 이미 설치돼 있습니다.

## 0. 클러스터 만들기와 지우기

```bash
cd ~/projects/practice/kubernetes
minikube start -p mst-k8s --driver=docker --nodes 3 --cpus 2 --memory 1800
kubectl config use-context mst-k8s
```

- 노드 1대가 도커 컨테이너 1개로 뜹니다. 실제로는 서버 3대인 것을 컨테이너 3개로 흉내 낸 것입니다.
- 처음에는 이미지를 받느라 몇 분 걸립니다.
- 메모리가 모자라 실패하면 Rancher Desktop 설정에서 가상 머신 메모리를 6GB 이상으로 올리거나 `--nodes 2`로 줄입니다.

다 끝나면 지웁니다. 클러스터와 그 안의 것이 모두 사라집니다.

```bash
minikube delete -p mst-k8s
```

## 1. 노드 보기

```bash
kubectl get nodes -o wide
kubectl describe node mst-k8s-m02 | grep -A 6 "Allocatable"
```

확인할 것: 노드가 3개이고, 노드마다 쓸 수 있는 CPU와 메모리(Allocatable)가 적혀 있습니다.

## 2. 같은 프로그램을 3개 띄우기

```bash
kubectl apply -f manifests/01-web-deployment.yaml
kubectl get pods -o wide
```

확인할 것: 파드 3개가 생기고 `NODE` 열에 어느 노드에 올라갔는지 나옵니다. 어디에 올릴지는 내가 정하지 않았습니다.

## 3. 죽이면 되살아난다

```bash
kubectl delete pod $(kubectl get pods -l app=web -o name | head -1)
kubectl get pods -o wide
```

확인할 것: 파드가 2개로 줄었다가 곧 새 이름의 파드가 생겨 다시 3개가 됩니다. "3개"라는 선언을 쿠버네티스가 지키는 것입니다.

## 4. 개수 바꾸기

```bash
kubectl scale deployment web --replicas 6
kubectl get pods -o wide
kubectl scale deployment web --replicas 3
```

확인할 것: 숫자만 바꾸면 늘고 줄어듭니다. YAML의 `replicas`를 고쳐 다시 `apply`해도 같습니다.

## 5. 고정된 이름으로 접속하기

```bash
kubectl apply -f manifests/02-web-service.yaml
kubectl port-forward service/web 8080:80      # 이 터미널은 켜 둔다
```

다른 터미널에서 여러 번 요청합니다.

```bash
for i in 1 2 3 4 5 6; do curl -s localhost:8080 | grep Hostname; done
```

확인할 것: 응답에 파드 이름이 나옵니다. `port-forward`는 연결 하나를 한 파드에 붙이므로 같은 이름만 나올 수 있습니다. 클러스터 안에서 부르면 여러 파드로 나뉩니다.

```bash
kubectl run tmp --rm -it --image=busybox:1.36 --restart=Never -- \
  sh -c 'for i in 1 2 3 4 5 6; do wget -qO- http://web | grep Hostname; done'
```

## 6. 자리가 없으면 Pending

```bash
kubectl apply -f manifests/03-too-big.yaml
kubectl get pod too-big
kubectl describe pod too-big | tail -5
kubectl delete pod too-big
```

확인할 것: 상태가 `Pending`에서 바뀌지 않습니다. `describe`의 Events에 `Insufficient cpu`, `Insufficient memory`가 나옵니다. **파드가 안 뜰 때는 `describe`의 Events를 먼저 봅니다.**

## 7. 메모리 상한을 넘으면 죽는다

```bash
kubectl apply -f manifests/04-memory-hog.yaml
kubectl get pod memory-hog -w            # 상태가 바뀌면 Ctrl+C
kubectl describe pod memory-hog | grep -A 4 "Last State\|State:"
kubectl delete pod memory-hog
```

확인할 것: 상태가 `OOMKilled`가 됩니다. 프로그램에 버그가 없어도 상한을 낮게 잡으면 죽습니다.

## 8. 노드를 비우면 다른 노드로 옮겨 간다

```bash
kubectl get pods -o wide                                     # 지금 어느 노드에 있는지
kubectl drain mst-k8s-m03 --ignore-daemonsets --delete-emptydir-data
kubectl get pods -o wide                                     # m03에 있던 파드가 다른 노드로
kubectl uncordon mst-k8s-m03                                 # 노드를 다시 쓸 수 있게
```

확인할 것: 서버 점검이나 고장으로 노드 하나가 빠져도 프로그램은 다른 노드에서 계속 돕니다.

## 9. 한 번 도는 작업과 주기 작업

```bash
kubectl apply -f manifests/05-job.yaml
kubectl get jobs
kubectl logs job/load-once

kubectl apply -f manifests/06-cronjob.yaml
kubectl get cronjob,jobs                                     # 1~2분 기다린 뒤 다시
kubectl delete -f manifests/06-cronjob.yaml
```

확인할 것: Job은 끝나면 `Completed`로 남고 로그를 볼 수 있습니다. CronJob은 1분마다 Job을 새로 만듭니다. Airflow가 쿠버네티스에서 작업을 돌릴 때도 작업마다 이런 파드를 띄웁니다.

## 10. 데이터를 가진 프로그램

```bash
kubectl apply -f manifests/07-postgres.yaml
kubectl get pods,pvc -l app=pg
kubectl get pvc
kubectl exec -it deploy/pg -- psql -U postgres -d practice -c "CREATE TABLE t(x int); INSERT INTO t VALUES (1); SELECT * FROM t;"

kubectl delete pod -l app=pg                                 # 파드를 죽인다
kubectl get pods -l app=pg -w                                # 새 파드가 Running이 되면 Ctrl+C
kubectl exec -it deploy/pg -- psql -U postgres -d practice -c "SELECT * FROM t;"
```

확인할 것: 파드를 죽여도 테이블과 행이 남아 있습니다. 데이터가 파드가 아니라 따로 요청한 저장 공간(PVC)에 있기 때문입니다.

`~/projects/practice/readonly-view/docker-compose.yml`과 비교해 보세요.

| docker-compose.yml | 쿠버네티스 |
|---|---|
| `services: db:` | Deployment + Service |
| `image`, `environment`, `ports` | 컨테이너의 `image`, `env`, `ports` |
| `volumes: pgdata:` | PersistentVolumeClaim |
| 비밀번호를 파일에 직접 적음 | Secret에 두고 참조 |
| 한 대에서 `docker compose up` | 여러 대 중 어디에 올릴지 쿠버네티스가 정함 |

## 자주 쓰는 명령

| 명령 | 뜻 |
|---|---|
| `kubectl get pods -o wide` | 파드 목록과 올라간 노드 |
| `kubectl describe pod 이름` | 파드의 자세한 상태와 Events. 문제가 생기면 가장 먼저 봄 |
| `kubectl logs 이름` | 프로그램이 찍은 로그 |
| `kubectl exec -it 이름 -- sh` | 파드 안에 들어가기 |
| `kubectl apply -f 파일` | YAML에 적은 상태로 맞추기 |
| `kubectl delete -f 파일` | YAML로 만든 것 지우기 |
| `kubectl top nodes` | 노드별 사용량 (minikube는 `minikube addons enable metrics-server -p mst-k8s` 뒤에) |
