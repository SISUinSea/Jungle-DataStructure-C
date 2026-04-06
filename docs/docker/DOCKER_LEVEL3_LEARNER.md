# Docker/DevContainer 수준 3 학습자용

## 이 문서의 목표

이 문서는 이 저장소의 Docker/DevContainer 환경에서 **문제가 생겼을 때 기본적인 원인을 스스로 분류하고, 어디를 먼저 봐야 할지 판단할 수 있는 수준**까지 올라가도록 돕는 학습자용 자료다.

수준 2가 "구조를 설명할 수 있는 수준"이었다면, 수준 3은 아래가 가능해야 한다.

- 지금 생긴 문제가 환경 문제인지 코드 문제인지 먼저 나눌 수 있다.
- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`, C 코드 중 어디를 먼저 봐야 할지 고를 수 있다.
- 언제 `Rebuild Container`가 필요한지 판단할 수 있다.
- "Docker Desktop이 꺼진 문제", "컨테이너 빌드 실패", "컴파일 실패", "디버깅 실패", "코드 버그"를 섞지 않고 볼 수 있다.

즉, 수준 3은 "구조를 안다"에서 "문제가 생겼을 때 당황하지 않고 진단 순서를 잡는다"로 올라가는 단계다.

---

## 이 문서를 보기 전에

이 문서는 아래 내용을 이미 어느 정도 알고 있다고 가정한다.

- [DOCKER_LEVEL1_LEARNER.md](./DOCKER_LEVEL1_LEARNER.md)
- [DOCKER_LEVEL2_LEARNER.md](./DOCKER_LEVEL2_LEARNER.md)
- [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md)

특히 아래 두 가지가 아직 헷갈리면, 수준 3보다 수준 2를 먼저 다시 보는 편이 더 효율적이다.

- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`의 역할 차이
- `Reopen in Container`부터 `F5`까지의 전체 흐름

---

## 가장 효율적인 학습 방식

수준 3에서는 처음부터 전부 읽기보다, 아래 순서로 보는 것이 가장 효율적이다.

1. `수준 3 한 줄 요약`과 `문제 진단 5단계`를 먼저 본다.
2. `증상별로 어디를 먼저 볼지` 표를 읽는다.
3. 실제 설정 파일을 열어 표와 연결해 본다.
4. `Rebuild Container가 필요한 경우`를 꼭 익힌다.
5. 마지막에 `사례형 질문`과 `체크리스트`로 스스로 진단해 본다.

수준 3에서는 많이 아는 것보다 **빠르게 분류하는 능력**이 더 중요하다.

---

## 수준 3 한 줄 요약

이 저장소의 수준 3은, 문제가 생겼을 때 **호스트/Docker 문제인지, 컨테이너 환경 문제인지, VSCode 설정 문제인지, 빌드/디버깅 설정 문제인지, C 코드 문제인지**를 먼저 구분할 수 있는 수준이다.

---

## 수준 2와 수준 3의 차이

### 수준 2

- 각 파일의 역할을 설명한다.
- `F5` 흐름을 설명한다.
- 호스트와 컨테이너의 관계를 설명한다.

### 수준 3

- 어디서 문제가 시작됐는지 분류한다.
- 어떤 파일을 먼저 봐야 할지 판단한다.
- 언제 컨테이너를 다시 빌드해야 하는지 판단한다.

짧게 말하면:

> 수준 2는 구조 설명, 수준 3은 기본 진단이다.

---

## 문제를 볼 때 먼저 나눠야 하는 5개 층

수준 3에서는 문제를 무조건 이 5개 층 중 하나로 나눠서 본다.

### 1. 호스트 층

내 컴퓨터에서 돌아가는 것들이다.

- Docker Desktop
- VSCode
- 로컬 프로젝트 폴더

### 2. 컨테이너 환경 층

이미지와 컨테이너 자체의 구성 문제다.

- Ubuntu 기반 이미지
- 설치된 패키지
- `gcc`, `gdb`, `valgrind`
- `jungle` 사용자

이 층은 주로 [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)과 연결된다.

### 3. VSCode 연결 층

VSCode가 컨테이너에 어떻게 붙는지와 관련된 층이다.

- 어떤 Dockerfile을 쓰는지
- 어떤 사용자로 붙는지
- 어떤 확장을 자동 설치하는지
- 어떤 기본 설정을 적용하는지

이 층은 주로 [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)과 연결된다.

### 4. 빌드/디버깅 설정 층

활성 파일을 어떻게 컴파일하고, 어떤 실행 파일을 어떤 디버거로 디버깅할지와 관련된 층이다.

- gcc 빌드 명령
- `-g` 옵션
- 실행 파일 경로
- `preLaunchTask`
- gdb 실행

이 층은 주로 [.vscode/tasks.json](../../.vscode/tasks.json)과 [.vscode/launch.json](../../.vscode/launch.json)과 연결된다.

### 5. C 코드 층

알고리즘, 포인터, 메모리, 출력 결과, 무한 루프, segmentation fault 같은 문제는 대부분 이 층이다.

즉, 환경이 맞아도 코드는 틀릴 수 있다.

---

## 문제 진단 5단계

문제가 생기면 아래 순서로 생각하면 된다.

### 1단계. `Reopen in Container`까지 성공했는가?

여기서 막히면 우선 환경 쪽을 의심한다.

- Docker Desktop이 꺼져 있는가?
- 컨테이너 빌드가 실패했는가?
- `.devcontainer` 설정이 꼬였는가?

### 2단계. 컨테이너 안에서 gcc와 gdb가 준비되어 있는가?

여기서 막히면 `Dockerfile`이나 컨테이너 재빌드 여부를 먼저 본다.

### 3단계. `F5` 전에 빌드가 성공하는가?

여기서 막히면 C 코드 문제인지, `tasks.json` 문제인지 나눈다.

### 4단계. 빌드는 됐는데 디버깅 시작이 안 되는가?

여기서 막히면 `launch.json`과 실행 파일 경로를 먼저 본다.

### 5단계. 실행은 되는데 결과가 이상한가?

이 단계부터는 대부분 C 코드 문제다.

---

## 빠른 진단 그림

```mermaid
flowchart TD
A["문제 발생"] --> B{"Reopen in Container 성공?"}
B -- "아니오" --> C["호스트 / Docker / .devcontainer 먼저 확인"]
B -- "예" --> D{"gcc 빌드 성공?"}
D -- "아니오" --> E{"오류가 C 컴파일 오류처럼 보임?"}
E -- "예" --> F["C 코드 또는 include 문제 먼저 확인"]
E -- "아니오" --> G["tasks.json / gcc 경로 / 컨테이너 구성 확인"]
D -- "예" --> H{"디버깅 시작 성공?"}
H -- "아니오" --> I["launch.json / 실행 파일 경로 / gdb 확인"]
H -- "예" --> J{"실행 결과가 이상함?"}
J -- "예" --> K["C 코드 로직 / 메모리 / 입력 처리 확인"]
J -- "아니오" --> L["정상 동작"]
```

---

## 증상별로 어디를 먼저 볼지

| 증상 | 가장 먼저 의심할 층 | 먼저 볼 파일/장소 | 첫 판단 |
| --- | --- | --- | --- |
| Docker Desktop이 꺼져 있다 | 호스트 | Docker Desktop 상태 | 코드 문제가 아니다 |
| `Reopen in Container` 자체가 실패한다 | 호스트 또는 `.devcontainer` | Docker Desktop, `Dockerfile`, `devcontainer.json` | 아직 C 코드 문제로 가기 이르다 |
| 컨테이너에 들어왔는데 `gcc`가 없다 | 컨테이너 환경 | `Dockerfile` | 이미지 구성 또는 재빌드 문제다 |
| VSCode가 컨테이너에 붙었지만 사용자/확장/설정이 이상하다 | VSCode 연결 | `devcontainer.json` | 접속 방식 문제일 가능성이 크다 |
| `F5` 때 컴파일 에러가 난다 | C 코드 또는 빌드 설정 | C 파일, `tasks.json` | 오류 메시지가 C 문법/타입/링커인지 먼저 본다 |
| 빌드는 됐는데 디버깅이 시작되지 않는다 | 디버깅 설정 | `launch.json` | 실행 파일 경로나 gdb 설정을 의심한다 |
| 브레이크포인트가 기대대로 안 걸린다 | 빌드/디버깅 설정 | `tasks.json`, `launch.json` | `-g`, 실행 대상, 현재 파일 기준 빌드 여부를 본다 |
| 프로그램이 실행되지만 결과가 틀리다 | C 코드 | 현재 C 파일 | 환경보다 로직을 먼저 본다 |
| 실행 중 `segmentation fault`가 난다 | C 코드 | 현재 C 파일 | 메모리 접근 문제일 가능성이 크다 |
| `Dockerfile`을 바꿨는데 반영이 안 된다 | 컨테이너 환경 | `Dockerfile` | `Rebuild Container`가 필요할 가능성이 크다 |

이 표를 빠르게 떠올릴 수 있으면 수준 3 감각이 잡힌 것이다.

---

## 실제 파일을 어떻게 의심해야 하는가

### 1. `Dockerfile`을 먼저 봐야 할 때

파일: [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)

이 파일을 먼저 봐야 하는 대표 상황:

- 컨테이너 안에 필요한 패키지가 없다.
- `gcc`, `gdb`, `valgrind` 같은 도구가 없다.
- 사용자 환경이 기대와 다르다.
- 패키지를 추가로 설치했는데 반영이 안 된다.

이 저장소에서 특히 중요한 줄:

- `FROM ubuntu:latest`
- `apt-get install -y ... gcc gdb make cmake valgrind ...`
- `RUN useradd -m -s /bin/bash jungle`
- `USER jungle`

이 파일과 연결해서 기억할 핵심:

> `Dockerfile`은 이미지 재료를 정의한다. 그래서 이 파일을 바꾸면 보통 컨테이너를 다시 빌드해야 한다.

### 2. `devcontainer.json`을 먼저 봐야 할 때

파일: [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)

이 파일을 먼저 봐야 하는 대표 상황:

- VSCode가 컨테이너에 기대한 방식으로 붙지 않는다.
- 자동 확장이 안 잡힌다.
- 컨테이너 안 사용자 계정이 기대와 다르다.
- 컴파일러 경로 같은 기본 설정이 이상하다.

이 저장소에서 특히 중요한 포인트:

- `"dockerFile": "Dockerfile"`
- `"remoteUser": "jungle"`
- `customizations.vscode.extensions`
- `customizations.vscode.settings` 안의 `"C_Cpp.default.compilerPath": "/usr/bin/gcc"`

이 파일과 연결해서 기억할 핵심:

> `devcontainer.json`은 VSCode 연결 방식이다. Docker 환경 그 자체보다, VSCode가 그 환경을 어떻게 쓰는지에 가깝다.

### 3. `tasks.json`을 먼저 봐야 할 때

파일: [.vscode/tasks.json](../../.vscode/tasks.json)

이 파일을 먼저 봐야 하는 대표 상황:

- 빌드 명령이 기대와 다르게 돈다.
- `F5`를 눌렀을 때 빌드 단계에서 이상하게 멈춘다.
- 실행 파일 생성 위치가 예상과 다르다.
- 디버깅 심볼이 빠진 것처럼 보인다.

이 저장소에서 특히 중요한 줄:

- `"command": "/usr/bin/gcc"`
- `"args": ["-g", "${file}", "-o", "${fileDirname}/${fileBasenameNoExtension}"]`
- `"problemMatcher": ["$gcc"]`

이 파일과 연결해서 기억할 핵심:

> `tasks.json`은 빌드 방법을 정한다. 컴파일 단계에서의 문제는 여기와 C 코드를 함께 본다.

### 4. `launch.json`을 먼저 봐야 할 때

파일: [.vscode/launch.json](../../.vscode/launch.json)

이 파일을 먼저 봐야 하는 대표 상황:

- 빌드는 됐는데 디버깅 시작이 안 된다.
- 엉뚱한 실행 파일을 디버깅하는 것 같다.
- 브레이크포인트가 이상하게 동작한다.
- `preLaunchTask` 연결이 깨진 것 같다.

이 저장소에서 특히 중요한 줄:

- `"program": "${fileDirname}/${fileBasenameNoExtension}"`
- `"MIMode": "gdb"`
- `"preLaunchTask": "C/C++: gcc build active file"`

이 파일과 연결해서 기억할 핵심:

> `launch.json`은 디버깅 출발점이다. 빌드는 성공했는데 디버깅이 이상하면 이 파일을 먼저 본다.

### 5. C 코드를 먼저 봐야 할 때

현재 편집 중인 C 파일을 먼저 봐야 하는 대표 상황:

- 문법 에러
- 타입 에러
- 링커 에러의 원인이 코드 정의 누락에 가까움
- 출력이 틀림
- 무한 루프
- segmentation fault
- 포인터, 배열, 메모리 접근 버그

핵심은 이것이다.

> 실행 환경이 맞아도, 알고리즘과 메모리는 여전히 직접 고쳐야 한다.

---

## 이 저장소에서 바로 써먹는 빠른 확인 명령

컨테이너 안 터미널에서 아래 정도는 빠르게 확인할 수 있으면 좋다.

```bash
whoami
echo $HOME
which gcc
which gdb
gcc --version
gdb --version
```

이 저장소 기준으로 기대하는 감각은 아래와 같다.

- `whoami`는 `jungle` 쪽이 자연스럽다.
- `echo $HOME`은 `/home/jungle` 쪽이 자연스럽다.
- `which gcc`는 `/usr/bin/gcc` 쪽이 자연스럽다.
- `which gdb`도 컨테이너 안 경로가 나와야 자연스럽다.

이 확인이 안 되면, 알고리즘을 고치기 전에 환경부터 보는 편이 맞다.

---

## `Rebuild Container`가 필요한 경우

수준 3에서 가장 자주 헷갈리는 포인트 중 하나다.

### 보통 `Rebuild Container`가 필요한 경우

- [.devcontainer/Dockerfile](../../.devcontainer/Dockerfile)을 수정했다.
- 이미지에 설치되는 패키지를 바꿨다.
- 기본 사용자나 환경 변수처럼 이미지 자체 구성을 바꿨다.
- `Dockerfile`을 고쳤는데 컨테이너 안에서 변화가 안 보인다.

### 경우에 따라 다시 열기나 재연결이 필요한 경우

- [.devcontainer/devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)을 수정했다.
- VSCode 연결 방식, 사용자, 확장, 설정을 바꿨다.

이 경우는 변경 내용에 따라 `Reopen in Container`만으로 충분할 때도 있고, 재빌드가 필요한 경우도 있다. 중요한 것은 **이 파일은 VSCode 연결 방식과 관련이 깊다**는 점이다.

### 보통 `Rebuild Container`가 필요하지 않은 경우

- C 파일 내용만 수정했다.
- [.vscode/tasks.json](../../.vscode/tasks.json)을 수정했다.
- [.vscode/launch.json](../../.vscode/launch.json)을 수정했다.

이 경우는 대개 다시 빌드하거나 `F5`를 다시 실행하면 된다.

짧게 정리하면:

> 이미지 재료를 바꾸면 재빌드 가능성을 먼저 생각하고, 실행 절차를 바꾸면 빌드/디버깅 재실행을 먼저 생각하면 된다.

---

## 환경 문제와 코드 문제를 구분하는 기준

이 기준은 외워 둘 가치가 있다.

### 환경 문제에 가까운 신호

- Docker Desktop이 안 켜져 있다.
- `Reopen in Container` 자체가 실패한다.
- 컨테이너에 붙었는데 `gcc`나 `gdb`가 없다.
- 내가 고친 `Dockerfile` 내용이 반영되지 않는다.
- VSCode가 기대한 사용자/확장/설정으로 붙지 않는다.

### 코드 문제에 가까운 신호

- C 컴파일 문법 에러가 난다.
- 실행은 되지만 출력이 틀리다.
- segmentation fault가 난다.
- 무한 루프가 돈다.
- 입력 처리나 포인터 로직이 이상하다.

### 중간에 걸쳐 있는 신호

- `F5`에서 빌드는 되는데 디버깅이 시작되지 않는다.
- 브레이크포인트가 기대대로 안 걸린다.
- 실행 파일 경로가 이상하다.

이럴 때는 C 코드만 보지 말고 `.vscode` 설정도 같이 본다.

---

## Level 3에서 꼭 설명할 수 있어야 하는 질문

아래 질문은 수준 3 핵심 질문이다.

1. 지금 문제는 환경 문제인가, 코드 문제인가?
2. `Reopen in Container` 전 단계에서 막혔는가, 후 단계에서 막혔는가?
3. 컨테이너 안에 `gcc`와 `gdb`가 실제로 준비되어 있는가?
4. 빌드 단계 문제인가, 디버깅 단계 문제인가?
5. 빌드 설정은 어느 파일에 있고, 디버깅 설정은 어느 파일에 있는가?
6. `Dockerfile`을 바꿨다면 왜 바로 반영되지 않을 수 있는가?
7. 언제 `Rebuild Container`를 해야 하는가?
8. 코드 버그를 Docker 문제로 착각하고 있지는 않은가?

---

## 사례형 미니 실습

아래 상황을 보고 어디를 먼저 볼지 말해 보자.

### 사례 1

`Dev Containers: Reopen in Container`를 눌렀는데 컨테이너가 열리지 않는다.

먼저 볼 것:

- Docker Desktop 실행 상태
- `.devcontainer` 설정

핵심 판단:

- 아직 C 코드 문제라고 보기 어렵다.

### 사례 2

컨테이너에는 들어왔는데 `gcc: command not found`가 나온다.

먼저 볼 것:

- `Dockerfile`
- 컨테이너 재빌드 여부

핵심 판단:

- 이미지 구성 문제일 가능성이 크다.

### 사례 3

`F5`를 눌렀더니 컴파일 에러가 여러 줄 뜬다.

먼저 볼 것:

- C 코드
- 필요하면 `tasks.json`

핵심 판단:

- 오류 메시지가 문법/타입/선언 문제라면 대부분 코드 쪽이다.

### 사례 4

컴파일은 성공했는데 디버깅 시작이 안 된다.

먼저 볼 것:

- `launch.json`
- 실행 파일 경로
- `preLaunchTask` 연결

핵심 판단:

- 빌드와 런치는 다른 층이다.

### 사례 5

디버깅은 시작되는데 결과가 이상하거나 `segmentation fault`가 난다.

먼저 볼 것:

- C 코드

핵심 판단:

- 환경이 아니라 메모리/로직 문제일 가능성이 훨씬 크다.

### 사례 6

`Dockerfile`에 패키지를 추가했는데 컨테이너 안에서 여전히 그 명령어가 없다.

먼저 볼 것:

- `Rebuild Container` 수행 여부

핵심 판단:

- 이미지 재료 변경은 재빌드 없이는 바로 반영되지 않을 수 있다.

---

## 자주 하는 혼동

### 혼동 1

"실행 결과가 틀리면 Docker가 잘못된 것이다."

대부분 아니다. 출력 값이 틀리거나 로직이 어긋나는 문제는 보통 코드 문제다.

### 혼동 2

"컨테이너에 들어왔으니 환경 문제는 끝났다."

아니다. 컨테이너에 들어와도 `gcc`, `gdb`, 사용자, 설정, 경로가 기대와 다를 수 있다.

### 혼동 3

"`Dockerfile`을 고치면 바로 반영된다."

아니다. 이미지 재료를 바꿨다면 재빌드를 생각해야 한다.

### 혼동 4

"`F5` 문제는 전부 코드 문제다."

아니다. `F5`는 `tasks.json`과 `launch.json`이 함께 개입한다.

### 혼동 5

"브레이크포인트가 이상하면 무조건 gdb가 나쁘다."

항상 그렇지 않다. 빌드 옵션, 실행 파일 경로, 현재 파일 기준 빌드 여부도 같이 봐야 한다.

---

## 수준 3 완료 체크리스트

아래 항목을 스스로 설명할 수 있으면 수준 3은 충분하다.

- 환경 문제와 코드 문제를 먼저 나눌 수 있다.
- `Reopen in Container` 실패와 `F5` 실패를 다른 층의 문제로 볼 수 있다.
- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`, C 코드 중 무엇을 먼저 볼지 고를 수 있다.
- `gcc`가 없을 때 왜 `Dockerfile`과 재빌드를 먼저 봐야 하는지 설명할 수 있다.
- 빌드 성공 후 디버깅 실패 시 왜 `launch.json`을 먼저 의심하는지 설명할 수 있다.
- `segmentation fault`를 환경 문제와 구분할 수 있다.
- 언제 `Rebuild Container`가 필요한지 설명할 수 있다.

---

## 최종 목표

이 저장소에서 수준 3까지 왔다는 것은 아래 문장을 자기 말로 설명할 수 있다는 뜻이다.

> 이 프로젝트에서는 Docker와 DevContainer가 Linux 기반 C 개발 환경을 통일해 주지만, 문제가 생겼을 때는 호스트, 컨테이너, VSCode 연결, 빌드/디버깅 설정, C 코드 중 어느 층에서 문제가 났는지 먼저 나눠서 봐야 한다.

이 문장을 납득하고 실제로 적용할 수 있으면, 이 저장소에서 필요한 Docker/DevContainer 이해 수준은 충분히 실전적이다.

---

## 다음 단계

수준 3 다음에는 아래 질문으로 넘어가면 좋다.

- 브레이크포인트가 안 걸릴 때 어떤 순서로 더 깊게 확인할까?
- `valgrind`를 이용해 메모리 문제를 어떻게 진단할까?
- `.devcontainer` 변경과 `.vscode` 변경의 영향 범위를 더 세밀하게 어떻게 나눌까?
- 환경 문제가 아니라는 확신을 더 빨리 얻으려면 어떤 확인 루틴을 만들까?

필요하면 다음에는 이 문서를 바탕으로 **Level 3 문제 상황 퀴즈형 자료**나 **Level 4 심화 자료 초안**도 이어서 만들 수 있다.
