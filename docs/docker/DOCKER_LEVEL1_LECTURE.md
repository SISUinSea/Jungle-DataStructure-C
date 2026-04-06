# Docker/DevContainer 수준 1 강의안

## 강의 목표

이 강의안의 목표는 "이 프로젝트를 Docker와 VSCode DevContainer로 실제로 실행할 수 있는 수준"까지 학습자를 데려가는 것이다.

수준 1은 깊은 이론보다 다음 3가지를 해낼 수 있으면 된다.

- Docker Desktop이 왜 필요한지 한 문장으로 말할 수 있다.
- VSCode에서 `Reopen in Container`를 실행할 수 있다.
- C 파일을 열고 `F5`로 빌드와 디버깅을 시작할 수 있다.

이 단계에서는 Docker 명령어를 외우는 것이 목표가 아니다. "왜 이 프로젝트가 이런 방식으로 동작하는지"를 아주 얕고 정확하게 이해하는 것이 목표다.

---

## 이 강의에서 다루는 범위

### 반드시 이해해야 하는 것

- Docker는 같은 개발 환경을 맞추기 위한 도구다.
- DevContainer는 VSCode가 Docker 컨테이너를 개발 환경처럼 쓰게 해준다.
- 이 프로젝트에서는 C 코드의 컴파일과 디버깅이 컨테이너 안에서 일어난다.

### 아직 몰라도 되는 것

- Docker Compose
- 복잡한 Docker CLI 명령어
- 이미지 최적화
- 네트워크와 볼륨 심화
- Kubernetes

수준 1에서는 "쓸 수 있음"이 핵심이다.

---

## 강의 시작 질문

강의는 아래 질문으로 시작하는 것이 좋다.

**왜 그냥 내 컴퓨터에 gcc를 설치하지 않고 Docker를 쓸까?**

이 질문에서 끌어내야 하는 답은 아래와 같다.

- 사람마다 운영체제가 다르다.
- 설치 방법이 다르면 gcc, gdb, 라이브러리 상태가 달라진다.
- 같은 과제를 해도 환경 차이 때문에 오류가 다르게 날 수 있다.
- Docker는 이 차이를 줄여 준다.

이 첫 질문이 잡히면, 뒤의 모든 설명이 자연스럽게 연결된다.

---

## 수업 한 줄 요약

이 프로젝트는 Docker로 Linux 기반 C 개발 환경을 준비해 두고, VSCode가 DevContainer를 통해 그 환경에 접속해서 코드를 빌드하고 디버깅하게 만든다.

---

## 빠른 구조 그림

수준 1에서는 세부 설정까지 다 보지 않아도 된다. 아래 그림에서 "내 컴퓨터 위의 VSCode와 Docker가, 컨테이너 안의 Linux 개발 환경을 사용하게 만든다"는 흐름만 잡히면 충분하다.

```mermaid
flowchart LR
User["학습자"] --> VSCode["VSCode"]
VSCode -->|"Reopen in Container"| Docker["Docker Desktop"]
Docker -->|"컨테이너 실행"| Container["Linux 컨테이너"]
VSCode -->|"컨테이너에 접속"| Container
Container --> Tools["gcc / gdb"]
Tools --> Result["C 코드 빌드/디버깅"]
```

---

## 수업 흐름

### 1. 문제 상황 제시

학습자에게 먼저 익숙한 문제를 던진다.

- 어떤 사람은 macOS를 쓴다.
- 어떤 사람은 Windows를 쓴다.
- 누군가는 gcc가 설치되어 있고, 누군가는 없다.
- 누군가는 gdb가 되고, 누군가는 안 된다.

여기서 강조할 문장:

> Docker는 "코드"를 통일하는 도구가 아니라, 코드를 실행하는 "환경"을 통일하는 도구다.

---

### 2. 핵심 개념 3개만 소개

수준 1에서는 아래 3개만 설명하면 충분하다.

#### Docker Engine

컨테이너를 실제로 실행해 주는 바닥 시스템이다.

#### Docker Image

개발 환경 설계도다. 어떤 운영체제를 바탕으로 하고, 어떤 도구를 설치할지 적어 둔 결과물이다.

#### Docker Container

이미지로부터 실제로 실행 중인 환경이다.

강의에서는 이렇게 단순화해도 된다.

- Image = 레시피
- Container = 요리된 실제 실행 환경

---

### 3. 이 프로젝트와 연결

이제 개념을 바로 저장소와 연결한다.

- [README.md](../../README.md): 전체 사용 흐름 설명
- [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile): C 개발 환경 재료 정의
- [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json): VSCode가 컨테이너에 어떻게 붙을지 정의
- [.vscode/tasks.json](../../.vscode/tasks.json): gcc 빌드 방식 정의
- [.vscode/launch.json](../../.vscode/launch.json): F5 디버깅 방식 정의

여기서 학습자가 알아야 하는 핵심은 하나다.

> README의 클릭 안내는 단순한 설명이 아니라, 실제 설정 파일들과 연결된 실행 절차다.

---

### 4. 실습 절차 설명

강의 중 실제로 따라 하게 할 절차는 아래와 같다.

1. Docker Desktop을 설치하고 실행한다.
2. 저장소를 연다.
3. VSCode에서 폴더를 연다.
4. 명령 팔레트에서 `Dev Containers: Reopen in Container`를 실행한다.
5. 컨테이너가 빌드될 때까지 기다린다.
6. C 파일 하나를 연다.
7. `F5`를 눌러 빌드 후 디버깅을 시작한다.

강의 포인트:

- 처음 컨테이너 빌드는 시간이 걸릴 수 있다.
- 이 시간은 "개발 환경을 준비하는 시간"이다.
- 한 번 준비되면 이후 실습은 훨씬 단순해진다.

### 실습 순서 그림

아래 그림은 학습자가 실제로 따라 하는 순서를 보여 준다. 수준 1에서는 이 순서를 입으로 설명할 수 있으면 충분하다.

```mermaid
sequenceDiagram
participant U as 학습자
participant V as VSCode
participant D as Docker Desktop
participant C as 컨테이너
U->>V: 저장소 열기
U->>V: Reopen in Container
V->>D: 컨테이너 준비 요청
D->>C: Linux 개발 환경 실행
U->>V: C 파일 열기 + F5
V->>C: gcc 빌드
V->>C: gdb 디버깅 시작
```

---

## 실습 중 설명할 핵심 문장

### 문장 1

지금 내가 보고 있는 파일은 익숙한 VSCode 화면에 있지만, 실제 컴파일과 디버깅은 컨테이너 안의 Linux 환경에서 일어난다.

### 문장 2

이 프로젝트에서 Docker를 쓰는 이유는 배포가 아니라, 학습용 개발 환경 통일이다.

### 문장 3

수준 1에서는 Docker를 조작하는 법보다, Docker가 왜 필요한지와 DevContainer를 통해 어떻게 쓰는지만 이해하면 충분하다.

---

## 강의용 질문 흐름

아래 질문 순서대로 진행하면 학습자가 덜 막힌다.

### 질문 1

**왜 Docker가 필요한가?**

예상 답:

- 환경 차이를 줄이기 위해서

### 질문 2

**이 프로젝트에서 무엇이 통일되는가?**

예상 답:

- gcc, gdb, 라이브러리, Linux 기반 개발 환경

### 질문 3

**DevContainer는 왜 필요한가?**

예상 답:

- VSCode가 컨테이너를 개발 환경처럼 쓰게 해 주기 위해서

### 질문 4

**내 코드는 어디서 실행되는가?**

예상 답:

- 컨테이너 내부 Linux 환경

### 질문 5

**F5를 누르면 왜 바로 디버깅이 되는가?**

예상 답:

- VSCode 설정 파일이 빌드와 디버깅 순서를 미리 정해 두었기 때문

---

## 수준 1에서 딱 여기까지만 알면 된다

학습자가 아래를 설명할 수 있으면 수준 1 목표는 달성이다.

1. Docker는 개발 환경 차이를 줄이기 위한 도구다.
2. DevContainer는 VSCode가 Docker 컨테이너를 개발 환경처럼 쓰게 한다.
3. 이 프로젝트에서는 C 코드가 컨테이너 안에서 빌드되고 디버깅된다.
4. 나는 `Reopen in Container`와 `F5`를 사용해 실습을 시작할 수 있다.

---

## 수준 1 체크리스트

### 사용 체크

- Docker Desktop을 켰다.
- 저장소를 VSCode로 열었다.
- `Reopen in Container`를 실행했다.
- C 파일을 열고 `F5`를 눌렀다.

### 이해 체크

- Image와 Container를 구분할 수 있다.
- 왜 로컬 설치 대신 Docker를 쓰는지 설명할 수 있다.
- DevContainer의 역할을 한 문장으로 설명할 수 있다.

---

## 자주 나오는 오해

### 오해 1

"Docker를 쓰면 내 코드가 자동으로 맞아진다."

아니다. Docker는 환경을 맞춘다. 코드 논리 오류는 직접 고쳐야 한다.

### 오해 2

"VSCode에서 여는 파일은 다 내 컴퓨터에서 실행된다."

이 프로젝트에서는 컴파일러와 디버거가 컨테이너 안에서 돌아간다.

### 오해 3

"Docker를 이해하려면 명령어를 많이 외워야 한다."

수준 1에서는 아니다. 이 저장소에서는 VSCode가 많은 작업을 대신해 준다.

---

## 강의 마무리 질문

강의 마지막에는 아래 질문 3개로 정리하면 된다.

1. 왜 이 프로젝트는 Docker를 쓰는가?
2. VSCode DevContainer는 정확히 무엇을 도와주는가?
3. 내가 지금 코드를 빌드하고 디버깅하는 곳은 어디인가?

이 3개에 답할 수 있으면 수준 1은 통과다.

---

## 다음 단계

수준 1 다음에는 아래 질문으로 넘어가면 된다.

- `Dockerfile`은 정확히 무엇을 설치하고 있는가?
- `devcontainer.json`은 VSCode 동작을 어떻게 바꾸는가?
- `tasks.json`과 `launch.json`은 F5 흐름을 어떻게 연결하는가?

이 질문들은 다음 문서인 [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md)에서 더 깊게 다룬다.
