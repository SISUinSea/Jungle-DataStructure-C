# Docker/DevContainer 수준 2 강의안

## 문서 목적

이 문서는 이 저장소의 Docker/DevContainer 구조를 학습자가 **설명할 수 있는 수준**까지 끌어올리기 위한 강의용 문서다.

수준 1이 "따라 할 수 있음"에 가까웠다면, 수준 2는 아래가 가능해야 한다.

- 이 프로젝트가 왜 Docker를 쓰는지 이유를 설명할 수 있다.
- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`의 역할을 구분할 수 있다.
- `F5`를 눌렀을 때 어떤 순서로 무엇이 일어나는지 말할 수 있다.
- 내 컴퓨터, Docker, VSCode, 컨테이너, gcc/gdb의 관계를 구조적으로 설명할 수 있다.

즉, 수준 2는 "사용자"에서 "구조를 이해한 사용자"로 올라가는 단계다.

---

## 이 강의안의 전제

이 강의는 다음 문서를 이미 한 번 읽었거나, 최소한 실습을 한 번 해 본 사람을 대상으로 한다.

- [README.md](../../README.md)
- [DOCKER_LEVEL1_LECTURE.md](./DOCKER_LEVEL1_LECTURE.md)
- [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md)

학습자 선행 조건:

- Docker Desktop을 설치하고 켤 수 있다.
- VSCode에서 `Reopen in Container`를 실행해 본 적이 있다.
- C 파일을 열고 `F5`로 디버깅을 시작해 본 적이 있다.

---

## 수준 2의 정의

수준 2는 아래 문장을 스스로 설명할 수 있으면 달성이다.

> 이 저장소는 `Dockerfile`로 Linux 기반 C 개발 환경 이미지를 정의하고, `devcontainer.json`으로 VSCode가 그 환경에 접속하도록 설정하며, `tasks.json`과 `launch.json`으로 gcc 빌드와 gdb 디버깅 흐름을 연결한다.

이 문장을 단순 암기가 아니라, 각 파일의 역할과 연결 관계까지 설명할 수 있어야 한다.

---

## 학습 목표

강의 종료 시 학습자는 아래 항목을 설명할 수 있어야 한다.

1. Docker Engine, Image, Container의 차이
2. DevContainer가 Docker 위에 얹히는 이유
3. 이 저장소에서 이미지가 어떻게 정의되는지
4. VSCode가 컨테이너에 어떻게 접속하고 개발 환경처럼 쓰는지
5. 빌드 설정과 디버깅 설정이 어디에 나뉘어 있는지
6. `F5` 실행 시 설정 파일들이 어떤 순서로 동작하는지
7. 호스트 환경과 컨테이너 환경의 역할 분담

---

## 강의 범위와 비범위

### 이번 강의에서 다룰 것

- Docker 개념의 실습형 최소 구조
- 이 저장소의 `.devcontainer`와 `.vscode` 설정 해석
- 빌드/디버깅 동작 순서
- 구조 설명 중심 질문과 발표 포인트

### 이번 강의에서 다루지 않을 것

- Docker Compose
- 복잡한 컨테이너 네트워크
- 볼륨 설계 심화
- 배포용 이미지 최적화
- Kubernetes
- Docker 보안/운영 심화

수준 2의 핵심은 "구조를 이해하고 설명하는 것"이지, Docker 전반을 마스터하는 것이 아니다.

---

## 강의 핵심 메시지

이번 강의는 아래 4문장으로 압축할 수 있다.

1. Docker는 이 프로젝트의 C 개발 환경을 표준화한다.
2. `Dockerfile`은 그 표준 환경의 내용을 정의한다.
3. `devcontainer.json`은 VSCode가 그 환경을 개발 환경처럼 쓰게 만든다.
4. `tasks.json`과 `launch.json`은 코드 빌드와 디버깅의 실제 실행 절차를 담당한다.

---

## 권장 강의 시간

90분에서 110분 구성을 권장한다.

예시 구성:

- 10분: 수준 1 복습과 수준 2 목표 제시
- 15분: Docker, Image, Container, DevContainer 관계 정리
- 20분: `Dockerfile` 해설
- 15분: `devcontainer.json` 해설
- 15분: `tasks.json`, `launch.json` 해설
- 15분: 실행 흐름 시뮬레이션과 질의응답
- 10분: 체크 질문과 미니 발표

---

## 강의 준비물

강사는 아래 파일을 미리 열어 두는 것이 좋다.

- [README.md](../../README.md)
- [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)
- [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)
- [.vscode/tasks.json](../../.vscode/tasks.json)
- [.vscode/launch.json](../../.vscode/launch.json)

추가로 준비하면 좋은 것:

- C 파일 하나
- 실제 `F5` 디버깅 시연용 간단한 예제
- Docker Desktop 실행 상태 확인 화면

---

## 강의 시작 질문

수준 2는 아래 질문으로 시작하는 것이 가장 좋다.

**이 프로젝트에서 `Reopen in Container`와 `F5` 사이에는 실제로 무슨 일이 벌어질까?**

이 질문이 좋은 이유:

- 수준 1에서는 버튼을 눌렀다.
- 수준 2에서는 버튼 뒤의 구조를 이해해야 한다.
- 이 질문 하나가 Docker, DevContainer, VSCode 설정 파일을 모두 끌어낸다.

보조 질문:

- 왜 굳이 컨테이너 안에서 개발해야 할까?
- 왜 VSCode는 Docker만으로 충분하지 않고 DevContainer를 따로 쓰는 걸까?
- 왜 빌드 설정과 디버깅 설정이 분리되어 있을까?

---

## 전체 구조를 먼저 보여 주기

강의 초반에는 세부 파일로 들어가기 전에 전체 구조를 한 번에 보여 주는 것이 좋다.

### 구조 그림

수준 2에서는 단순히 "컨테이너를 쓴다"가 아니라, 어떤 설정 파일이 어떤 책임을 가지는지 보여 주는 그림이 효과적이다.

```mermaid
flowchart TD
Readme["README.md"] -->|"사용 흐름 안내"| DevC["devcontainer.json"]
DevC -->|"참조"| Dockerfile["Dockerfile"]
Dockerfile -->|"이미지 정의"| Image["Docker Image"]
Image -->|"실행"| Container["Docker Container"]
DevC -->|"remoteUser / extensions / settings"| VSCode["VSCode"]
VSCode -->|"컨테이너 접속"| Container
Tasks["tasks.json"] -->|"gcc 빌드 정의"| GCC["gcc"]
Launch["launch.json"] -->|"gdb 디버깅 정의"| GDB["gdb"]
Launch -->|"preLaunchTask"| Tasks
Container --> GCC
Container --> GDB
```

### 이 프로젝트의 구조적 흐름

1. 내 컴퓨터에는 macOS 또는 Windows가 있다.
2. 그 위에서 Docker Desktop이 실행된다.
3. Docker는 Linux 기반 컨테이너를 실행한다.
4. VSCode는 DevContainer 설정을 읽고 그 컨테이너에 접속한다.
5. 사용자는 VSCode 안에서 C 파일을 연다.
6. `tasks.json`이 gcc 빌드를 수행한다.
7. `launch.json`이 gdb 디버깅을 시작한다.

이 흐름을 설명할 때 반드시 강조할 점:

> 내가 보는 편집기는 VSCode지만, 실제 컴파일러와 디버거는 컨테이너 안의 Linux 도구다.

---

## 개념 강의 파트

### 1. Docker Engine

강의 포인트:

- 컨테이너를 실제로 실행하는 기반 시스템이다.
- 학습자 입장에서는 "컨테이너를 돌릴 수 있게 해 주는 바닥" 정도로 이해하면 된다.

강사가 해설할 표현:

> Docker Engine이 없으면 이미지가 있어도 컨테이너를 실제로 실행할 수 없다.

### 2. Docker Image

강의 포인트:

- 실행 환경의 설계도다.
- 어떤 베이스 OS를 쓰고 어떤 패키지를 설치할지 정의한 결과물이다.

강사가 해설할 표현:

> Image는 고정된 환경 청사진이다. 아직 실행 중인 상태는 아니다.

### 3. Docker Container

강의 포인트:

- 이미지로부터 실제로 실행 중인 환경이다.
- 학습자가 코드를 빌드하고 디버깅하는 실제 장소다.

강사가 해설할 표현:

> Container는 실행 중인 Linux 개발 환경이다.

### 4. DevContainer

강의 포인트:

- Docker 그 자체가 아니라, VSCode가 컨테이너를 개발 환경으로 사용하도록 돕는 설정 방식이다.
- 컨테이너에 들어가서 파일을 열고 확장을 적용하고 터미널을 붙이고 디버깅하는 흐름을 VSCode와 연결한다.

강사가 해설할 표현:

> Docker가 엔진이라면, DevContainer는 VSCode가 그 엔진 위의 컨테이너를 개발실처럼 쓰게 하는 접착층이다.

---

## 파일 해설 파트

이 파트가 수준 2의 핵심이다. 학습자는 이 네 파일을 구분하지 못하면 구조 설명이 흔들린다.

---

## 1. `Dockerfile` 해설

대상 파일:

- [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)

이 파일은 이 프로젝트의 **개발 환경 이미지 내용**을 정의한다.

### 줄 단위로 설명할 핵심 포인트

#### `FROM ubuntu:latest`

설명 포인트:

- Ubuntu를 기반 운영체제로 삼겠다는 뜻이다.
- 이 프로젝트의 C 개발 환경은 Linux 사용자 공간 위에 만들어진다.

강의용 추가 해설:

- 교육용/실습용으로는 이해하기 쉽다.
- 실무에서는 `latest` 대신 버전을 고정해 재현성을 높이는 경우가 많다.

#### `ENV TZ=Asia/Seoul LANG=ko_KR.UTF-8 LANGUAGE=ko_KR.UTF-8`

설명 포인트:

- 시간대와 언어/로케일 환경을 맞춘다.
- 같은 환경을 만든다는 것은 패키지 설치만이 아니라, 로케일까지 포함될 수 있다.

강의용 질문:

- 왜 개발 환경 통일에 시간대와 문자 인코딩도 영향을 줄 수 있을까?

예상 답:

- 로그 시간 표시가 달라질 수 있고, 문자열/출력 처리 차이도 생길 수 있기 때문이다.

#### `RUN apt-get update && ... apt-get install -y ...`

설명 포인트:

- 필요한 도구들을 이미지에 설치한다.
- `build-essential`, `gcc`, `gdb`, `make`, `cmake`, `valgrind` 등은 C 개발과 디버깅을 위한 핵심 도구다.

강의 포인트:

- 이 줄이 바로 "왜 팀원마다 따로 설치하지 않아도 되는가"의 답이다.
- 필요한 도구를 이미지에 미리 넣어 두었기 때문에, 같은 이미지를 쓰는 사람은 같은 도구를 쓰게 된다.

패키지별 간단 설명:

- `build-essential`: 기본 빌드 도구 모음
- `gcc`: C 컴파일러
- `gdb`: 디버거
- `make`, `cmake`: 빌드 보조 도구
- `valgrind`: 메모리 문제 분석 도구
- `git`, `curl`, `wget`, `vim`: 개발 보조 도구

#### `RUN useradd -m -s /bin/bash jungle && usermod -aG sudo jungle`

설명 포인트:

- 루트가 아닌 일반 사용자 `jungle`를 만들어 그 계정으로 작업하게 한다.
- 실습 환경에서도 사용자 계정을 분리하는 방식이 더 자연스럽다.

강의용 질문:

- 왜 무조건 root로 작업하지 않을까?

예상 답:

- 권한과 작업 환경을 분리하기 위해서
- 실제 개발 환경과 비슷한 사용 방식을 만들기 위해서

#### `RUN echo 'jungle:jungle' | chpasswd`

설명 포인트:

- 교육용/실습용으로 비밀번호를 설정해 둔 것이다.
- 보안보다는 편의가 우선된 설정이다.

강의 주의:

- 실무 운영 환경에서는 이런 식의 단순 비밀번호 설정은 적절하지 않을 수 있다.

#### `USER jungle`

설명 포인트:

- 이후 작업을 `jungle` 사용자 기준으로 수행한다.
- VSCode에서도 이 사용자 기준으로 연결되도록 맞춰진다.

#### `WORKDIR /home/jungle`

설명 포인트:

- 기본 작업 위치를 잡아 준다.
- 컨테이너 안에서 명령을 시작할 때 어느 위치를 기준으로 볼지 정해 준다.

### `Dockerfile` 파트의 핵심 결론

> `Dockerfile`은 "이 프로젝트가 요구하는 Linux 기반 C 개발 환경의 재료 목록과 기본 사용자 환경"을 정의한다.

---

## 2. `devcontainer.json` 해설

대상 파일:

- [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)

이 파일은 **VSCode가 컨테이너를 어떤 개발 환경으로 인식하고 연결할지**를 정의한다.

### 항목별 설명 포인트

#### `"name": "C Development Container"`

설명 포인트:

- VSCode에서 보이는 개발 컨테이너 이름이다.
- 기능적 핵심은 아니지만 식별에 도움이 된다.

#### `"dockerFile": "Dockerfile"`

설명 포인트:

- 어떤 Dockerfile을 사용해 이미지/컨테이너 구성을 할지 지정한다.
- 즉, VSCode가 어떤 환경 정의를 기반으로 움직일지 연결해 준다.

#### `"remoteUser": "jungle"`

설명 포인트:

- VSCode가 컨테이너에 접속할 때 어떤 사용자 기준으로 들어갈지 정한다.
- `Dockerfile`에서 만든 사용자와 맞물려 동작한다.

강의용 강조:

> `Dockerfile`에서 사용자를 만들고, `devcontainer.json`에서 VSCode가 그 사용자로 들어가게 한다.

#### `"extensions"`

설명 포인트:

- C/C++ 관련 VSCode 확장을 자동으로 준비한다.
- 학습자가 매번 수동 설치하지 않아도 같은 도구 구성을 맞출 수 있다.

강의용 질문:

- 환경 통일은 OS와 패키지뿐 아니라, 에디터 확장까지 포함될 수 있을까?

예상 답:

- 그렇다. 디버깅, 코드 인식, 자동완성 경험도 팀마다 같아질 수 있기 때문이다.

#### `"settings"`

설명 포인트:

- Linux 터미널 기본 프로필을 `bash`로 맞춘다.
- include path와 compiler path를 지정한다.
- C/C++ 확장이 어떤 컴파일러/헤더 환경을 기준으로 동작할지 명확하게 잡아 준다.

### `devcontainer.json` 파트의 핵심 결론

> `devcontainer.json`은 Docker 컨테이너를 VSCode가 실제 개발 공간처럼 쓰게 만드는 접속/도구/편의 설정이다.

---

## 3. `tasks.json` 해설

대상 파일:

- [.vscode/tasks.json](../../.vscode/tasks.json)

이 파일은 **현재 열려 있는 C 파일을 어떻게 빌드할지**를 정의한다.

### 핵심 필드 설명

#### `"command": "/usr/bin/gcc"`

설명 포인트:

- 어떤 컴파일러를 쓸지 명시한다.
- 컨테이너 안의 gcc 경로를 직접 지정한다.

#### `"args": ["-g", "${file}", "-o", "${fileDirname}/${fileBasenameNoExtension}"]`

설명 포인트:

- `-g`: 디버깅 심볼 포함
- `${file}`: 현재 열려 있는 파일 컴파일
- `-o ...`: 실행 파일 생성 위치 지정

강의용 질문:

- 왜 `-g`가 중요할까?

예상 답:

- gdb가 소스코드 기준으로 디버깅할 수 있게 해 주기 때문이다.

#### `"options": { "cwd": "${fileDirname}" }`

설명 포인트:

- 현재 파일 폴더를 기준으로 빌드 작업을 수행한다.
- 상대 경로나 출력 파일 위치를 현재 파일 기준으로 다루기 쉽다.

#### `"problemMatcher": ["$gcc"]`

설명 포인트:

- gcc 컴파일 오류 메시지를 VSCode가 이해하고 연결하도록 돕는다.
- 에디터에서 오류 위치를 바로 확인할 수 있게 해 준다.

#### `"group": { "kind": "build", "isDefault": true }`

설명 포인트:

- 이 작업이 기본 빌드 작업이라는 뜻이다.
- VSCode가 빌드 단계에서 우선적으로 사용할 수 있다.

### `tasks.json` 파트의 핵심 결론

> `tasks.json`은 "지금 연 C 파일을 어떻게 gcc로 빌드할 것인가"를 정의한다.

---

## 4. `launch.json` 해설

대상 파일:

- [.vscode/launch.json](../../.vscode/launch.json)

이 파일은 **빌드된 실행 파일을 어떻게 디버깅할지**를 정의한다.

### 핵심 필드 설명

#### `"type": "cppdbg"`

설명 포인트:

- C/C++ 디버깅 구성을 사용한다는 뜻이다.

#### `"request": "launch"`

설명 포인트:

- 이미 준비된 프로그램을 실행하며 디버깅한다는 의미다.

#### `"program": "${fileDirname}/${fileBasenameNoExtension}"`

설명 포인트:

- 디버깅 대상 프로그램은 바로 직전에 빌드된 실행 파일이다.

#### `"cwd": "${fileDirname}"`

설명 포인트:

- 디버깅 실행 기준 디렉터리를 현재 파일 폴더로 맞춘다.

#### `"externalConsole": false`

설명 포인트:

- VSCode 내부 콘솔 중심으로 디버깅한다.

#### `"MIMode": "gdb"`

설명 포인트:

- gdb를 디버깅 엔진으로 사용한다는 뜻이다.

#### `"preLaunchTask": "C/C++: gcc build active file"`

설명 포인트:

- 디버깅 전에 먼저 빌드 작업을 실행하라는 의미다.
- 이 설정이 `tasks.json`과 `launch.json`을 연결해 준다.

강의용 강조:

> 빌드 설정과 디버깅 설정은 파일이 다르지만, `preLaunchTask`가 둘을 하나의 흐름으로 묶어 준다.

### `launch.json` 파트의 핵심 결론

> `launch.json`은 "무엇을 어떤 디버거로 어떤 순서로 실행할지"를 정의한다.

---

## 실행 흐름 강의 파트

이제 개별 파일 설명을 끝냈다면, 반드시 전체 실행 순서를 다시 묶어 줘야 한다.

### `Reopen in Container`부터 `F5`까지

1. 사용자가 저장소를 VSCode에서 연다.
2. VSCode가 `.devcontainer/devcontainer.json`을 읽는다.
3. 지정된 `Dockerfile`을 기반으로 개발 환경 이미지를 준비한다.
4. Docker가 그 이미지 기반 컨테이너를 실행한다.
5. VSCode가 `remoteUser` 기준으로 그 컨테이너에 접속한다.
6. C/C++ 확장과 설정이 적용된다.
7. 사용자가 C 파일을 연다.
8. 사용자가 `F5`를 누른다.
9. `launch.json`이 `preLaunchTask`로 `tasks.json`의 빌드를 호출한다.
10. gcc가 활성 파일을 디버깅 심볼 포함 상태로 컴파일한다.
11. 실행 파일이 생성된다.
12. `launch.json`이 gdb로 실행 파일을 디버깅한다.

이 전체 흐름을 학습자가 말로 재구성할 수 있어야 수준 2다.

### 실행 순서 그림

아래 시퀀스 다이어그램은 `Reopen in Container`부터 `F5`까지의 실제 개입 순서를 보여 준다. 수준 2에서는 이 그림을 보고 각 단계의 책임 파일을 짚을 수 있어야 한다.

```mermaid
sequenceDiagram
participant U as 사용자
participant V as VSCode
participant DC as devcontainer.json
participant DF as Dockerfile
participant D as Docker
participant C as 컨테이너
participant L as launch.json
participant T as tasks.json
participant G as gcc
participant B as gdb
U->>V: Reopen in Container
V->>DC: 설정 읽기
DC-->>V: Dockerfile, remoteUser, extensions
V->>D: 컨테이너 준비 요청
D->>DF: 이미지 정의 확인
DF-->>D: Ubuntu + gcc + gdb + jungle
D->>C: 컨테이너 실행
V->>C: jungle 사용자로 접속
U->>V: F5
V->>L: 디버깅 설정 읽기
L->>T: preLaunchTask 호출
T->>G: 현재 파일 gcc -g 빌드
G-->>C: 실행 파일 생성
L->>B: gdb로 실행 시작
B->>C: 프로그램 디버깅
```

---

## 호스트와 컨테이너를 분리해서 설명하는 파트

수준 2에서 학습자가 자주 헷갈리는 부분이 이것이다.

### 호스트가 하는 일

- Docker Desktop 실행
- VSCode 실행
- 프로젝트 폴더 제공

### 컨테이너가 하는 일

- gcc 실행
- gdb 실행
- Linux 기반 개발 도구 제공

### VSCode가 하는 일

- 파일 편집
- 컨테이너 연결
- 빌드/디버깅 설정 적용

강의용 정리 문장:

> 호스트는 개발 환경을 띄우는 바닥이고, 컨테이너는 실제 개발 도구가 들어 있는 실험실이며, VSCode는 그 실험실에 들어가 작업하게 해 주는 작업창이다.

---

## 강의 중간 점검 질문

여기서는 암기 질문보다 구조 질문을 던지는 것이 좋다.

### 질문 1

**`Dockerfile`과 `devcontainer.json`의 차이는 무엇인가?**

기대 답:

- `Dockerfile`은 환경 내용을 정의한다.
- `devcontainer.json`은 VSCode가 그 환경에 어떻게 접속하고 사용할지 정의한다.

### 질문 2

**왜 `tasks.json`과 `launch.json`이 분리되어 있을까?**

기대 답:

- 빌드와 디버깅은 역할이 다르기 때문이다.
- 빌드 방법과 실행/디버깅 방법을 나누면 구조가 명확해진다.

### 질문 3

**`F5`를 눌렀을 때 제일 먼저 실행되는 설정은 무엇인가?**

기대 답:

- `launch.json`이 시작되지만, 그 안의 `preLaunchTask` 때문에 빌드 작업이 먼저 수행된다.

### 질문 4

**이 프로젝트에서 컴파일러는 내 로컬 컴퓨터의 gcc인가, 컨테이너 안의 gcc인가?**

기대 답:

- 컨테이너 안의 gcc다.

### 질문 5

**왜 `remoteUser`와 `USER jungle`이 서로 연결되어 있는가?**

기대 답:

- 컨테이너 안에서 만든 사용자 환경으로 VSCode가 접속하게 맞추기 위해서다.

---

## 미니 실습 제안

수준 2에서는 단순 실행보다 "설정과 동작의 연결"을 확인하는 실습이 중요하다.

### 실습 1. 어떤 파일이 어떤 역할인지 구분하기

학습자에게 아래를 묻는다.

- 환경 재료를 정의하는 파일은?
- VSCode 접속 방식을 정하는 파일은?
- gcc 빌드를 정의하는 파일은?
- 디버깅 실행을 정의하는 파일은?

정답:

- `Dockerfile`
- `devcontainer.json`
- `tasks.json`
- `launch.json`

### 실습 2. `F5` 흐름 말로 설명하기

학습자에게 아래를 설명하게 한다.

- 내가 C 파일을 열고 `F5`를 누르면, 어떤 파일들이 어떤 순서로 개입하는가?

이 실습은 수준 2 핵심 평가에 적합하다.

### 실습 3. 설정 변경 영향 예측하기

학습자에게 아래 질문을 던진다.

- `Dockerfile`에 패키지를 하나 추가하면 어느 단계에 영향이 있는가?
- `tasks.json`의 `-g`를 제거하면 디버깅 경험이 어떻게 달라질까?
- `launch.json`의 `preLaunchTask`가 없으면 무슨 일이 생길까?

이 질문으로 파일별 책임 범위를 검증할 수 있다.

---

## 강사용 상세 진행 스크립트

아래는 강사가 실제로 설명할 때 사용할 수 있는 흐름이다.

### 오프닝 5분

- 수준 1에서는 버튼을 눌렀다.
- 수준 2에서는 그 버튼 뒤의 구조를 해부한다.
- 오늘 목표는 Docker를 다 배우는 것이 아니라, 이 저장소가 왜 이런 식으로 동작하는지 설명할 수 있게 되는 것이다.

### 개념 15분

- Docker Engine, Image, Container 차이를 설명한다.
- Docker와 DevContainer를 구분한다.
- "Docker는 실행 환경, DevContainer는 VSCode 연결 방식"으로 정리한다.

### `Dockerfile` 20분

- 파일을 열고 위에서 아래로 해설한다.
- Ubuntu 기반, 패키지 설치, 사용자 생성, 작업 디렉터리 지정 흐름을 따라간다.
- "이 프로젝트의 실습실을 만드는 설계도"라는 비유를 반복한다.

### `devcontainer.json` 15분

- VSCode 관점의 설정 파일임을 강조한다.
- Dockerfile과의 관계를 설명한다.
- 확장 자동 설치와 compiler path 설정이 왜 중요한지 연결한다.

### `tasks.json`와 `launch.json` 15분

- 둘을 반드시 함께 보여 준다.
- "빌드"와 "디버깅"을 분리해서 설명한다.
- `preLaunchTask`로 둘이 연결된다는 점을 강조한다.

### 실행 흐름 정리 10분

- `Reopen in Container`부터 `F5`까지 말로 다시 묶어 준다.
- 학습자에게 빈칸 형태로 순서를 다시 말하게 한다.

### 마무리 10분

- 파일별 역할 질문
- 왜 Docker가 필요한지 질문
- 왜 VSCode가 DevContainer를 쓰는지 질문
- 호스트/컨테이너 역할 구분 질문

---

## 학습자가 자주 하는 혼동

### 혼동 1

"Dockerfile이 VSCode 디버깅 방법까지 정한다."

아니다. Dockerfile은 환경 내용을 정의한다. VSCode 빌드/디버깅 흐름은 `.vscode` 설정이 담당한다.

### 혼동 2

"DevContainer는 Docker의 다른 이름이다."

아니다. DevContainer는 Docker 컨테이너를 개발 환경처럼 쓰기 위한 VSCode 중심 설정 방식이다.

### 혼동 3

"내가 macOS를 쓰면 컨테이너 안에서도 macOS 도구가 도는 것이다."

아니다. 이 프로젝트에서는 Ubuntu 기반 Linux 환경이 컨테이너 안에서 실행된다.

### 혼동 4

"`F5`는 바로 디버깅만 한다."

아니다. 이 설정에서는 빌드가 먼저 수행되고, 그 다음 디버깅이 시작된다.

### 혼동 5

"같은 파일에 설정이 다 들어 있을 것이다."

아니다. 이 프로젝트는 환경, 접속, 빌드, 디버깅을 파일별로 분리해 두었다.

---

## 수준 2 이해 체크리스트

학습자가 아래 항목을 직접 설명할 수 있으면 수준 2는 충분하다.

- Docker Engine, Image, Container를 구분할 수 있다.
- `Dockerfile`의 역할을 설명할 수 있다.
- `devcontainer.json`의 역할을 설명할 수 있다.
- `tasks.json`과 `launch.json`의 역할 차이를 설명할 수 있다.
- `preLaunchTask`가 왜 중요한지 설명할 수 있다.
- 호스트와 컨테이너의 역할 차이를 설명할 수 있다.
- `F5`의 내부 흐름을 순서대로 말할 수 있다.

---

## 평가용 질문 세트

### 기본 질문

1. 왜 이 프로젝트는 Docker를 쓰는가?
2. Image와 Container의 차이는 무엇인가?
3. `Dockerfile`은 이 저장소에서 무엇을 정의하는가?
4. `devcontainer.json`은 누구를 위한 설정인가?
5. `tasks.json`과 `launch.json`은 각각 무엇을 담당하는가?

### 중간 질문

1. `remoteUser`가 왜 필요한가?
2. `-g` 옵션이 왜 필요한가?
3. `preLaunchTask`는 왜 중요한가?
4. VSCode 확장 자동 설치는 왜 환경 통일의 일부가 될 수 있는가?

### 설명형 질문

1. `Reopen in Container` 이후부터 `F5`까지 어떤 순서로 동작하는지 설명하라.
2. 호스트 OS, Docker, 컨테이너, VSCode의 관계를 설명하라.
3. 이 프로젝트에서 환경 정의와 빌드 정의와 디버깅 정의가 각각 어디에 있는지 설명하라.

---

## 수준 2에서 도달해야 하는 설명 능력

강의 마지막에는 학습자가 아래 3문장을 자신의 말로 설명해 보게 하면 좋다.

### 문장 1

이 프로젝트에서 Docker는 개발 환경을 통일하기 위해 사용된다.

### 문장 2

VSCode는 DevContainer 설정을 통해 Docker 컨테이너를 개발 환경처럼 사용한다.

### 문장 3

`F5` 동작은 `tasks.json`의 gcc 빌드와 `launch.json`의 gdb 디버깅이 연결된 결과다.

이 3문장을 스스로 풀어서 말할 수 있으면, 수준 2 목표는 달성이다.

---

## 강의 마무리 멘트

수준 1에서 학습자는 "컨테이너에서 열기"와 `F5`를 사용할 수 있었다. 수준 2에서는 그 버튼 뒤에 있는 구조를 해석할 수 있어야 한다.

이 단계에서 중요한 것은 Docker 이론을 넓히는 것이 아니라, **이 저장소가 실제로 어떤 파일과 어떤 설정으로 환경을 만들고 실행하는지 설명하는 힘**이다.

수준 2가 끝났다면, 다음 단계는 단순 구조 설명을 넘어서 **문제가 생겼을 때 환경 문제와 코드 문제를 구분하고, 어떤 설정을 봐야 할지 판단하는 수준**으로 가는 것이다.

---

## 다음 단계

다음 단계에서는 아래 질문으로 넘어가면 된다.

- 컨테이너 빌드 실패와 코드 컴파일 실패를 어떻게 구분할까?
- 언제 `Rebuild Container`가 필요한가?
- `Dockerfile` 변경과 `.vscode` 변경은 각각 어떤 영향을 주는가?
- 브레이크포인트가 예상대로 동작하지 않으면 어디를 먼저 봐야 하는가?

이 단계는 수준 3 문서에서 다루는 것이 적절하다.
