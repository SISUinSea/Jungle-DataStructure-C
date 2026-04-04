# Docker/DevContainer 수준 2 학습자용

## 이 문서의 목표

이 문서는 이 저장소의 Docker/DevContainer 구조를 학습자가 **자기 말로 설명할 수 있는 수준**까지 빠르게 끌어올리기 위한 학습자용 자료다.

수준 1이 "버튼을 눌러 실습할 수 있다"에 가까웠다면, 수준 2는 아래가 가능해야 한다.

- 왜 이 프로젝트가 Docker를 쓰는지 설명할 수 있다.
- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`의 역할을 구분할 수 있다.
- `Reopen in Container`부터 `F5`까지 어떤 순서로 일이 벌어지는지 설명할 수 있다.
- 내 컴퓨터, Docker, VSCode, 컨테이너, gcc/gdb의 관계를 구조적으로 말할 수 있다.

즉, 수준 2는 "쓸 수 있음"에서 "왜 이렇게 돌아가는지 설명할 수 있음"으로 올라가는 단계다.

---

## 가장 효율적인 학습 방식

이 저장소의 수준 2 학습에서는 **강의안 원문을 처음부터 끝까지 그대로 읽는 것보다, 학습자용 문서를 먼저 보는 방식이 더 효율적이다.**

이유는 단순하다.

- 강의안은 강사용 자료라서 강의 시간 배분, 진행 스크립트, 질문 운영 방식까지 포함한다.
- 학습자는 그 정보까지 한 번에 읽으면 핵심 구조보다 주변 정보에 주의가 분산되기 쉽다.
- 수준 2에서 진짜 중요한 것은 "파일 역할 4개"와 "`F5` 흐름 1개"를 머릿속에 선명하게 잡는 것이다.

따라서 가장 효율적인 순서는 아래다.

1. 이 문서에서 `수준 2 한 줄 요약`, `빠른 구조 그림`, `파일 4개의 역할`, `Reopen in Container부터 F5까지`를 먼저 본다.
2. 그다음 실제 파일을 열어서 설명과 대응시킨다.
3. 마지막에 `확인 질문`과 `체크리스트`로 자기 말 설명이 되는지 점검한다.
4. 더 자세한 해설이 필요할 때만 [DOCKER_LEVEL2_LECTURE.md](./DOCKER_LEVEL2_LECTURE.md)를 참고한다.

즉, **학습자용 문서로 뼈대를 잡고, 강의안은 참고서처럼 쓰는 방식**이 가장 빠르다.

---

## 수준 2 한 줄 요약

이 저장소는 `Dockerfile`로 Linux 기반 C 개발 환경을 만들고, `devcontainer.json`으로 VSCode가 그 환경에 접속하게 하며, `tasks.json`과 `launch.json`으로 gcc 빌드와 gdb 디버깅 흐름을 연결한다.

이 한 문장을 끝까지 풀어서 설명할 수 있으면 수준 2 목표에 거의 도달한 것이다.

---

## 먼저 잡아야 하는 핵심 감각 3개

### 1. Docker는 개발 환경을 통일한다

이 프로젝트에서 Docker는 배포보다 **학습용 개발 환경 통일**에 더 가깝다.

사람마다 운영체제와 설치 상태가 다르면 gcc, gdb, 라이브러리, 터미널 환경이 달라질 수 있다. 그러면 같은 코드를 해도 누군가는 되고 누군가는 안 되는 문제가 생긴다.

Docker는 이 문제를 줄인다. 이 저장소에서는 **같은 Linux 기반 C 개발 환경**을 모두가 쓰게 만들어 준다.

### 2. DevContainer는 VSCode와 컨테이너를 연결한다

Docker만 있다고 해서 VSCode가 자동으로 "개발실처럼" 붙는 것은 아니다.

DevContainer는 VSCode가 컨테이너에 접속해서 아래를 자연스럽게 하도록 만든다.

- 파일 열기
- 터미널 사용
- C/C++ 확장 적용
- 빌드 실행
- 디버깅 실행

즉, Docker가 엔진이라면 DevContainer는 **VSCode 연결 계층**이다.

### 3. 실제 gcc와 gdb는 컨테이너 안에서 돈다

내가 보는 화면은 VSCode지만, 실제 컴파일러와 디버거는 **컨테이너 안의 Linux 환경**에서 동작한다.

수준 2에서는 이 감각이 아주 중요하다.

- 호스트: 내 컴퓨터에서 Docker Desktop과 VSCode를 실행한다.
- 컨테이너: gcc, gdb, make 같은 개발 도구가 실제로 동작한다.
- VSCode: 그 컨테이너를 개발 환경처럼 쓰게 해 준다.

---

## 빠른 구조 그림

```mermaid
flowchart TD
Host["내 컴퓨터(macOS/Windows)"] --> Docker["Docker Desktop"]
Host --> VSCode["VSCode"]
Docker --> Container["Linux 컨테이너"]
VSCode -->|"DevContainer로 접속"| Container
Dockerfile[".devcontainer/Dockerfile"] -->|"이미지 내용 정의"| Container
DevC[".devcontainer/devcontainer.json"] -->|"VSCode 연결 방식 정의"| VSCode
Tasks[".vscode/tasks.json"] -->|"gcc 빌드 정의"| Container
Launch[".vscode/launch.json"] -->|"gdb 디버깅 정의"| Container
Launch -->|"preLaunchTask"| Tasks
```

이 그림을 보고 아래 두 문장을 말할 수 있으면 출발이 좋다.

- `Dockerfile`은 개발 환경 내용을 정한다.
- `devcontainer.json`, `tasks.json`, `launch.json`은 VSCode가 그 환경을 어떻게 쓰는지 정한다.

---

## 이 문서를 가장 효율적으로 쓰는 순서

수준 2는 처음부터 전부 외우려 하면 오히려 느리다. 아래 순서로 보는 것이 가장 효율적이다.

1. `파일 4개의 역할`만 먼저 읽는다.
2. `Reopen in Container부터 F5까지` 순서를 읽는다.
3. 실제 파일 네 개를 열어 "이 줄이 이 설명이구나"를 확인한다.
4. `호스트 / Docker / VSCode / 컨테이너`를 말로 분리해 본다.
5. 마지막에 `확인 질문`에 답해 보고, 막히는 부분만 다시 본다.

핵심은 "정의 암기"보다 **흐름 재구성**이다.

---

## 파일 4개의 역할만 먼저 잡기

수준 2의 중심은 결국 아래 4개다.

### 1. `Dockerfile`

파일: [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)

이 파일은 **컨테이너 안 개발 환경의 내용물**을 정한다.

이 저장소에서 실제로 하는 일:

- `ubuntu:latest`를 기반으로 사용한다.
- `gcc`, `gdb`, `make`, `cmake`, `valgrind` 같은 도구를 설치한다.
- `jungle` 사용자를 만든다.
- 기본 작업 위치를 `/home/jungle`로 둔다.

한 줄로 말하면:

> `Dockerfile`은 "이 프로젝트가 어떤 Linux 개발 환경을 쓸지"를 정의한다.

### 2. `devcontainer.json`

파일: [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)

이 파일은 **VSCode가 그 컨테이너를 어떻게 개발 환경처럼 사용할지**를 정한다.

이 저장소에서 실제로 하는 일:

- 어떤 Dockerfile을 쓸지 연결한다.
- VSCode가 `jungle` 사용자로 접속하게 한다.
- C/C++ 관련 확장을 자동 설치한다.
- 터미널과 컴파일러 관련 기본 설정을 맞춘다.

한 줄로 말하면:

> `devcontainer.json`은 "VSCode가 그 환경에 어떻게 들어가고 어떤 도구를 쓸지"를 정의한다.

### 3. `tasks.json`

파일: [.vscode/tasks.json](../../.vscode/tasks.json)

이 파일은 **현재 C 파일을 어떻게 빌드할지**를 정한다.
> [질문] 빌드한다는게 뭐지??? 실행 파일로 컴파일하는게 빌드인건가?
>
> [피드백]
> 여기서 `빌드`는 넓게는 소스 코드를 실행 가능한 결과물로 만드는 과정이다.
> 이 문서의 `tasks.json`에서는 거의 "현재 C 파일을 gcc로 컴파일해서 실행 파일을 만든다"로 이해하면 된다.
> 참고로 gcc는 내부적으로 전처리, 컴파일, 어셈블, 링크를 거쳐 최종 실행 파일을 만든다.

이 저장소에서 실제로 하는 일:

- `/usr/bin/gcc`를 사용한다.
- `-g` 옵션으로 디버깅 심볼을 넣는다.
- 현재 파일을 컴파일해 실행 파일을 만든다.
- gcc 오류를 VSCode가 읽을 수 있게 연결한다.

한 줄로 말하면:

> `tasks.json`은 "현재 연 C 파일을 gcc로 어떻게 빌드할지"를 정의한다.

### 4. `launch.json`

파일: [.vscode/launch.json](../../.vscode/launch.json)

이 파일은 **빌드된 실행 파일을 어떻게 디버깅할지**를 정한다.

이 저장소에서 실제로 하는 일:

- C/C++ 디버깅 구성을 사용한다.
- gdb를 디버거로 쓴다.
- 현재 파일 기준 실행 파일을 디버깅 대상으로 잡는다.
- `preLaunchTask`로 빌드를 먼저 하게 만든다.

한 줄로 말하면:

> `launch.json`은 "무엇을 gdb로 어떻게 디버깅할지"를 정의한다.

---

## 파일 4개를 한눈에 비교하기

| 파일 | 담당 | 질문으로 바꾸면 |
| --- | --- | --- |
| `Dockerfile` | 환경 내용 정의 | "컨테이너 안에 무엇을 넣을까?" |
| `devcontainer.json` | VSCode 연결 방식 정의 | "VSCode가 그 환경을 어떻게 쓸까?" |
| `tasks.json` | 빌드 정의 | "현재 C 파일을 어떻게 컴파일할까?" |
| `launch.json` | 디버깅 정의 | "빌드된 실행 파일을 어떻게 디버깅할까?" |

이 표를 말로 재현할 수 있으면 절반은 끝난 셈이다.

---

## 꼭 봐야 하는 실제 설정 포인트

수준 2에서는 파일 전체를 다 외울 필요는 없다. 아래 줄들이 핵심이다.

### `Dockerfile`에서 꼭 봐야 하는 것

- `FROM ubuntu:latest`
- `apt-get install -y ... gcc gdb make cmake valgrind ...`
- `RUN useradd -m -s /bin/bash jungle`
- `USER jungle`
- `WORKDIR /home/jungle`

이 줄들을 보면 아래 해석이 가능해야 한다.

- Ubuntu 기반 Linux 환경을 쓴다.
- C 개발/디버깅 도구를 이미지 안에 미리 설치해 둔다.
- 루트 대신 `jungle` 사용자 기준으로 작업한다.

### `devcontainer.json`에서 꼭 봐야 하는 것

- `"dockerFile": "Dockerfile"`
- `"remoteUser": "jungle"`
- `"extensions": ["ms-vscode.cpptools-extension-pack", ...]`
- `"C_Cpp.default.compilerPath": "/usr/bin/gcc"`

이 줄들을 보면 아래 해석이 가능해야 한다.

- VSCode는 이 Dockerfile 기반 환경을 쓴다.
- VSCode는 컨테이너 안에 `jungle` 사용자로 접속한다.
- 에디터 확장과 컴파일러 경로까지 환경 통일의 일부다.

### `tasks.json`에서 꼭 봐야 하는 것

- `"command": "/usr/bin/gcc"`
- `"args": ["-g", "${file}", "-o", "${fileDirname}/${fileBasenameNoExtension}"]`
- `"problemMatcher": ["$gcc"]`

이 줄들을 보면 아래 해석이 가능해야 한다.

- 컨테이너 안 gcc를 사용한다.
- 현재 파일을 디버깅 가능 상태로 빌드한다.
- 컴파일 오류를 VSCode가 읽을 수 있게 한다.

### `launch.json`에서 꼭 봐야 하는 것

- `"type": "cppdbg"`
- `"program": "${fileDirname}/${fileBasenameNoExtension}"`
- `"MIMode": "gdb"`
- `"preLaunchTask": "C/C++: gcc build active file"`

이 줄들을 보면 아래 해석이 가능해야 한다.

- 디버깅 대상은 방금 빌드한 실행 파일이다.
- 디버거는 gdb다.
- `F5`를 누르면 디버깅 전에 빌드가 먼저 실행된다.

---

## `Reopen in Container`부터 `F5`까지

수준 2의 핵심 질문은 이것이다.

**이 프로젝트에서 `Reopen in Container`와 `F5` 사이에는 실제로 무슨 일이 벌어질까?**

아래 순서를 말할 수 있어야 한다.

1. 사용자가 VSCode에서 저장소를 연다.
2. VSCode가 `.devcontainer/devcontainer.json`을 읽는다.
3. `devcontainer.json`이 참조한 `Dockerfile` 기준으로 이미지 준비가 이뤄진다.
4. Docker가 그 이미지 기반 컨테이너를 실행한다.
5. VSCode가 `remoteUser` 설정에 따라 `jungle` 사용자로 컨테이너에 접속한다.
6. C/C++ 확장과 관련 설정이 적용된다.
7. 사용자가 C 파일을 연다.
8. 사용자가 `F5`를 누른다.
9. VSCode가 `.vscode/launch.json`을 읽는다.
10. `launch.json`의 `preLaunchTask`가 `.vscode/tasks.json`의 빌드 작업을 먼저 호출한다.
11. gcc가 현재 파일을 `-g` 옵션으로 컴파일해 실행 파일을 만든다.
12. 그다음 gdb가 실행 파일을 디버깅한다.

여기서 제일 중요한 연결 고리는 이것이다.

> `launch.json`이 시작점이고, `preLaunchTask`가 `tasks.json`을 먼저 호출해 빌드와 디버깅을 하나의 흐름으로 묶는다.

---

## 실행 흐름 그림

```mermaid
sequenceDiagram
participant U as 학습자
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
D->>DF: 이미지 내용 확인
DF-->>D: Ubuntu + gcc + gdb + jungle
D->>C: 컨테이너 실행
V->>C: jungle 사용자로 접속
U->>V: F5
V->>L: 디버깅 설정 읽기
L->>T: preLaunchTask 호출
T->>G: 현재 파일 gcc -g 빌드
G-->>C: 실행 파일 생성
L->>B: gdb로 디버깅 시작
```

이 그림을 보고 아래 질문에 답할 수 있으면 좋다.

- 이미지 내용은 누가 정하는가?
    -> DockerFile을 설정한 주체가 정한다.
- VSCode 접속 방식은 누가 정하는가?
    -> devcontainer.json을 설정한 주체가 정한다.
- 빌드는 누가 정하는가?
    -> launch.json
- 디버깅은 누가 정하는가?
    -> tasks.json

> [피드백]
> 위 답변 중 `빌드는 누가 정하는가?`와 `디버깅은 누가 정하는가?`는 서로 바뀌어 있다.
> 빌드 규칙은 `tasks.json`이 정하고, 디버깅 대상과 시작 방식은 `launch.json`이 정한다.
> `launch.json`은 `preLaunchTask`로 `tasks.json`을 호출해 빌드와 디버깅을 연결한다.

---

## 호스트, Docker, 컨테이너, VSCode를 분리해서 이해하기

수준 2에서 가장 많이 헷갈리는 부분이다.

### 호스트가 하는 일

- 내 컴퓨터에서 Docker Desktop을 실행한다.
- 내 컴퓨터에서 VSCode를 실행한다.
- 프로젝트 폴더를 제공한다.

### Docker가 하는 일

- 이미지로부터 컨테이너를 준비하고 실행한다.

### 컨테이너가 하는 일

- Ubuntu 기반 Linux 환경을 제공한다.
- gcc, gdb, make, valgrind 같은 도구를 실제로 실행한다.

### VSCode가 하는 일

- 파일을 편집한다.
- 컨테이너에 접속한다.
- 빌드/디버깅 설정을 읽고 실행한다.

짧게 정리하면:

> 호스트는 바닥, Docker는 실행 엔진, 컨테이너는 작업실, VSCode는 작업창이다.

---

## 자주 헷갈리는 포인트

### 1. `Dockerfile`이 디버깅 방식까지 정하는 것은 아니다

`Dockerfile`은 환경 내용을 정한다. VSCode의 빌드/디버깅 흐름은 `.vscode` 설정이 담당한다.

### 2. `F5`는 바로 디버깅만 하는 것이 아니다

이 저장소 설정에서는 빌드가 먼저 되고, 그 다음 디버깅이 시작된다. 그 연결점이 `preLaunchTask`다.

### 3. 내가 macOS를 써도 컨테이너 안은 macOS가 아니다

이 프로젝트의 컨테이너는 Ubuntu 기반 Linux 환경이다. 그래서 실제 gcc와 gdb도 Linux 도구다.

### 4. DevContainer는 Docker의 다른 이름이 아니다

Docker는 컨테이너를 실행하는 기반이고, DevContainer는 VSCode가 그 컨테이너를 개발 환경처럼 쓰게 하는 방식이다.

### 5. 환경 통일은 OS만 맞추는 것이 아니다

이 저장소에서는 VSCode 확장, 터미널 프로필, compiler path 같은 편의 설정도 함께 맞춘다.

---

## 이 문서만 보고도 말할 수 있어야 하는 핵심 문장

아래 4문장을 자기 말로 풀어서 설명해 보자.

### 문장 1

이 프로젝트는 Docker로 C 개발 환경을 통일한다.

### 문장 2

`Dockerfile`은 그 환경의 내용물을 정의한다.

### 문장 3

`devcontainer.json`은 VSCode가 그 환경에 접속하고 사용할 방식을 정의한다.

### 문장 4

`tasks.json`과 `launch.json`은 `F5` 빌드/디버깅 흐름을 연결한다.

이 네 문장을 자연스럽게 풀어 말할 수 있으면 수준 2 이해가 잘 된 것이다.

---

## 혼자서 답해 보는 확인 질문

아래 질문은 암기 확인용이 아니라 구조 확인용이다.

1. 왜 이 프로젝트는 각자 로컬에 gcc/gdb를 직접 맞추는 대신 Docker를 쓰는가?
    -> 컴파일러의 버전과 운영체제의 차이에 따라(운영체제에 따라 gcc를 못 설치할 수도 있다??) 같은 C 파일이 누구 컴퓨터에서는 실행되고, 누구 컴퓨터에서는 실행되지 않는 문제를 해결하기 위해서.
2. `Dockerfile`과 `devcontainer.json`은 각각 무엇을 담당하는가?
    -> `DockerFile`은 Docker Container가 어떤 환경(운영체제, 개발 도구, 컴파일러 버전)을 가지고 만들어져야 하는지 정한다.
    -> `devcontainer.json`은 VSC에서 Container에 어떤 방식으로 접근해야 하는지를 정한다.(이건 솔직히 뭔말인지 모르겠음)
3. `tasks.json`과 `launch.json`은 각각 무엇을 담당하는가?
    -> tasks는 빌드를, launch는 디버깅을 어떻게 수행할지에 대한 규칙을 담당한다.
4. 왜 빌드 설정과 디버깅 설정을 분리해 두었을까?
    -> 음... 모르겠다.
5. `F5`를 누르면 어떤 파일들이 어떤 순서로 개입하는가?
    -> 
6. 실제 gcc와 gdb는 내 컴퓨터에서 도는가, 컨테이너 안에서 도는가?
    -> 컨테이너 안에서 돌고, devcontainer 파일과 vsc 의 기능을 통해 vsc에서 container로 접근해서 개발할 수 있다.
7. `USER jungle`과 `"remoteUser": "jungle"`은 왜 서로 연결되어 있는가?
    -> 설정된 유저가 아니면 들어오지 못하게 하려고?? 개인 프로젝트에서는 필요 없지만, 협업하는 과정에서는 중요할 수 있을 것 같음
8. `-g` 옵션이 왜 필요한가?
    -> 모르겠다. 디버깅을 가능하게 하려고??? gcc에 대해서는 알아보지 않았다.
9. `preLaunchTask`가 없으면 어떤 불편이 생길까?
    -> 모르겠다.
10. 환경 통일에는 왜 에디터 확장과 compiler path 같은 설정도 포함될 수 있을까?
    -> 모르겠다.

---

## 답변 피드백

전체적으로 큰 흐름은 잘 잡고 있다. 특히 "Docker를 환경 통일 도구로 본 점", "gcc/gdb가 컨테이너 안에서 돈다는 점"은 핵심을 잘 짚었다. 다만 `tasks.json`과 `launch.json`의 역할 구분, `remoteUser`와 `USER`의 연결, `-g`와 `preLaunchTask`의 의미는 한 번 더 정리해 두면 좋다.

### 1. 왜 이 프로젝트는 각자 로컬에 gcc/gdb를 직접 맞추는 대신 Docker를 쓰는가?

답변 방향은 좋다. 다만 "설치가 아예 안 될 수도 있다"보다 "운영체제와 버전, 기본 툴체인 차이 때문에 같은 저장소라도 실습 경험이 달라질 수 있다" 쪽이 더 정확하다. 특히 macOS에서는 `gcc`라고 쳐도 실제로는 clang이 잡히는 경우가 있어서, Linux 기준 실습 환경 통일이 중요하다.

### 2. `Dockerfile`과 `devcontainer.json`은 각각 무엇을 담당하는가?

`Dockerfile` 설명은 거의 맞았다. `devcontainer.json`은 "VSCode가 컨테이너에 어떻게 접근할지"뿐 아니라, 어떤 확장을 깔고 어떤 사용자로 들어가고 어떤 에디터/컴파일러 설정을 적용할지까지 정한다. 즉 "접속 규칙 + VSCode 개발 환경 설정"이라고 보면 된다.

### 3. `tasks.json`과 `launch.json`은 각각 무엇을 담당하는가?

이 답은 핵심을 잘 잡았다. 더 정확히 말하면 `tasks.json`은 빌드 작업 정의, `launch.json`은 디버깅 시작 설정 정의다. 그리고 `launch.json`이 `preLaunchTask`로 `tasks.json`을 불러와 둘이 연결된다.

### 4. 왜 빌드 설정과 디버깅 설정을 분리해 두었을까?

여기는 아직 빈칸이었는데, 이유는 역할이 다르기 때문이다. 빌드는 "무엇을 어떤 명령으로 만들까"의 문제이고, 디버깅은 "만들어진 실행 파일을 어떤 디버거로 어떻게 실행할까"의 문제다. 이렇게 분리해 두면 빌드만 따로 실행할 수도 있고, 같은 빌드 결과물을 여러 디버깅 설정에서 재사용할 수도 있다.

### 5. `F5`를 누르면 어떤 파일들이 어떤 순서로 개입하는가?

여기는 꼭 외우기보다 흐름으로 기억하면 된다. `launch.json`을 읽고, 그 안의 `preLaunchTask`가 `tasks.json`의 빌드를 먼저 호출하고, gcc가 실행 파일을 만든 뒤, gdb가 디버깅을 시작한다. 컨테이너에 들어오기 전 단계까지 포함하면 그보다 앞에 `devcontainer.json`과 `Dockerfile`이 준비 단계에서 개입한다.

### 6. 실제 gcc와 gdb는 내 컴퓨터에서 도는가, 컨테이너 안에서 도는가?

핵심은 맞았다. 표현만 조금 다듬으면 "VSCode는 호스트에서 실행되지만, 실제 gcc/gdb 명령은 DevContainer로 연결된 컨테이너 안에서 실행된다"가 가장 정확하다. 즉 화면은 로컬 VSCode, 도구 실행은 컨테이너다.

### 7. `USER jungle`과 `"remoteUser": "jungle"`은 왜 서로 연결되어 있는가?

여기서는 "접근 차단"보다는 "같은 사용자 기준으로 일관되게 작업하기 위해"가 핵심이다. `Dockerfile`의 `USER jungle`은 컨테이너 기본 작업 사용자를 정하고, `devcontainer.json`의 `remoteUser`는 VSCode가 접속할 사용자를 정한다. 둘을 맞춰 두면 터미널, 파일 권한, 빌드/디버깅 실행 주체가 모두 `jungle`로 통일된다.

### 8. `-g` 옵션이 왜 필요한가?

느낌은 맞았다. `-g`는 디버깅 심볼을 넣어서, gdb가 "몇 번째 줄인지", "변수 이름과 값이 무엇인지"를 소스 코드 기준으로 추적할 수 있게 해 준다. 이 옵션이 없으면 디버깅은 가능해도 소스 코드와 잘 연결되지 않아 훨씬 불편해진다.

### 9. `preLaunchTask`가 없으면 어떤 불편이 생길까?

여기도 핵심은 "F5 전에 직접 빌드해야 한다"이다. 즉 실행 파일이 없어서 디버깅이 바로 실패할 수 있고, 더 자주 생기는 문제는 소스를 수정했는데 예전 바이너리를 디버깅하게 되는 것이다. `preLaunchTask`는 이 실수를 줄이려고 디버깅 직전 빌드를 자동화한다.

### 10. 환경 통일에는 왜 에디터 확장과 compiler path 같은 설정도 포함될 수 있을까?

여기는 "개발 경험도 환경의 일부"라고 이해하면 된다. 같은 코드를 보더라도 누군가는 IntelliSense가 안 뜨고, 누군가는 다른 compilerPath를 잡고, 누군가는 다른 확장을 써서 진단 메시지가 다르면 학습 경험이 흔들린다. 그래서 이 저장소는 OS와 도구뿐 아니라, VSCode가 코드를 해석하고 보조하는 방식까지 최대한 맞추려는 것이다.

## 한 번 더 정리하면

지금 답변은 "큰 구조는 잡혔고, 세부 연결 고리 몇 개만 보강하면 되는 상태"다. 특히 다음 네 문장만 자기 말로 다시 말해 보면 이해가 훨씬 단단해진다.

- `Dockerfile`은 컨테이너 안 개발 환경 자체를 만든다.
- `devcontainer.json`은 VSCode가 그 환경에 접속하고 쓰는 방법을 정한다.
- `tasks.json`은 gcc 빌드 규칙을 정한다.
- `launch.json`은 gdb 디버깅 설정을 정하고, 필요하면 `preLaunchTask`로 빌드를 먼저 시킨다.

---

## 수준 2 완료 체크리스트

아래 항목을 스스로 설명할 수 있으면 수준 2는 충분하다.

- Docker Engine, Image, Container의 차이를 말할 수 있다.
- `Dockerfile`의 역할을 말할 수 있다.
- `devcontainer.json`의 역할을 말할 수 있다.
- `tasks.json`과 `launch.json`의 차이를 말할 수 있다.
- `preLaunchTask`가 왜 중요한지 말할 수 있다.
- 호스트와 컨테이너의 역할 차이를 말할 수 있다.
- `Reopen in Container`부터 `F5`까지 순서를 말할 수 있다.

---

## 막힐 때 다시 보는 포인트

만약 읽다가 헷갈리면, 아래 순서로 다시 돌아오면 된다.

1. `파일 4개의 역할` 표를 다시 본다.
2. `Reopen in Container부터 F5까지` 순서를 다시 본다.
3. 실제 설정 파일 네 개를 열어서 대응시켜 본다.
4. 그래도 더 자세한 설명이 필요하면 [DOCKER_LEVEL2_LECTURE.md](./DOCKER_LEVEL2_LECTURE.md)를 참고한다.

강의안은 더 자세하지만, **첫 학습의 시작점**으로는 이 문서가 더 효율적이다.

---

## 다음 단계

수준 2가 끝났다면 다음에는 아래 질문으로 넘어가면 좋다.

- `Dockerfile`을 바꾸면 언제 `Rebuild Container`가 필요한가?
- 컨테이너 빌드 실패와 코드 컴파일 실패는 어떻게 구분하는가?
- 브레이크포인트가 기대대로 동작하지 않을 때 어디부터 봐야 하는가?
- `.devcontainer` 변경과 `.vscode` 변경은 각각 어떤 영향을 주는가?

더 자세한 해설이 필요하면 아래 문서를 함께 보면 좋다.

- [DOCKER_LEVEL2_LECTURE.md](./DOCKER_LEVEL2_LECTURE.md)
- [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md)
