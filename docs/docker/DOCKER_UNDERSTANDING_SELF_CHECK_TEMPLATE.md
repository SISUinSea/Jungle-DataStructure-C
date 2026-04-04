# Docker 이해 점검용 Q&A 템플릿

## 이 문서는 어떻게 쓰면 좋은가

이 문서는 "읽고 끝"이 아니라, **직접 답을 써 보면서 이해도를 점검하는 템플릿**이다.

추천 사용 순서:

1. 먼저 [README.md](../../README.md), [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md), [DOCKER_VM_ENGINE_CONTAINER_GUIDE.md](./DOCKER_VM_ENGINE_CONTAINER_GUIDE.md)를 읽는다.
2. 아래 질문에 **내 말로** 답한다.
3. 정말 막힐 때만 각 질문 아래의 `힌트 보기`를 펼친다.
4. 마지막에 `최종 한 문장 요약`까지 써 본다.

중요한 규칙:

- 복붙하지 말고 내 문장으로 쓴다.
- 한 질문당 먼저 `한 줄 답`을 쓰고, 그다음 `설명`을 쓴다.
- 가능하면 꼭 `이 프로젝트 예시`까지 연결해서 적는다.
- 힌트는 가능한 한 마지막까지 보지 않는다.

---

## 답변 형식

각 질문마다 아래 형식을 그대로 복사해서 채우면 된다.

```md
### 질문

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:
```

---

## 1. 왜 Docker를 쓰는가

### 질문 1. 이 프로젝트는 왜 그냥 내 컴퓨터에 gcc를 설치하는 대신 Docker를 쓰는가?

한 줄 답: 
    같은 개발환경을 편하게 보장하기 위해서이다.

설명: 
    컴퓨터의 운영체제나 개발환경 차이 등에 따라 같은 코드를 짰는데 어떤 컴퓨터에서는 동작하는 코드가 다른 컴퓨터에서는 동작하지 않는 상황을 해결하기 위해서다.
    이를 위해서 같은 운영체제 설치, 같은 개발 환경으로 설정하기를 직접 할 수도 있지만, 도커를 사용하면 그 과정들을 편하게 수행할 수 있다.

이 프로젝트 예시: 
    MacOS에서 gcc를 설치하려고 할 때 자동으로 다른 컴파일러(clang 등)로 대체해서 설치될 수 있다.
    이런 개발 환경에 의한 차이가 누적되었을 때 개발 환경의 차이로 인한 문제가 발생하면 어느 부분이 원인을 제공했는지 알기 매우 어려워진다.
    그런 불상사(비효율)와 고통을 방지하기 위해 편하게 같은 개발환경을 맞추는 것이다.
    사실 이 DS 프로젝트는 혼자 채워넣는 개인 프로젝트 성격이 강하다.
    하지만 앞으로 진행될 Malloc LAB, Proxy LAB에 이어서 Pintos까지 협업해야 하는 일들이 많다.
    그 때를 위해 사용할 세팅을 지금 미리 경험해보는데에 의의가 있다고 생각한다.

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 핵심은 "환경 통일"이다.
- 사람마다 운영체제와 도구 버전이 다를 수 있다.

</details>

### 질문 2. 이 프로젝트에서 Docker가 통일해 주는 것은 정확히 무엇인가?

한 줄 답: 개발환경이다.

설명:
    여기서 개발환경은 운영체제, 컴파일러 도구, 이외 개발 도구(vi, 디버깅용 gdb 툴(?)) 등의 개발환경 의미한다.

이 프로젝트 예시:
    Dockerfile을 보면 자세하게 나와있다.
    예를 들면 sudo, gdb, vim, curl, git, gcc 같은 도구들을 갖추고 있는 ubuntu 운영체제를 포함하는 개발 환경(컨테이너)를 통일된 결과로 제공해준다.

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 코드 그 자체보다, 코드가 실행되는 환경에 집중해 보자.
- gcc, gdb, 라이브러리, Linux 사용자 공간, VSCode 연결 설정을 떠올리면 좋다.

</details>

---

## 2. 핵심 용어 구분

### 질문 3. Docker Engine, Image, Container, DevContainer는 각각 무엇인가?

한 줄 답:
설명:
이 프로젝트 예시:
    Docker Engine은 도커 개발 환경을 어떻게 만들어달라는 명세(Image, Dockerfile)을 실제 환경으로 구현하는 서비스이다.
    Container는 Image를 Docker Engine을 통해 만들어낸 인스턴스이다.
    DevContainer는 VSC IDE가 도커가 만든 Container 안에서 VSC를 사용해 개발하게 해주고 그 때 필요한 설정을 명세하는 파일이다.
        실제 devcontainer.json 파일을 살펴보면 다음을 확인할 수 있다.
        - 같은 디렉토리에 있는 Dockerfile 이미지를 Container로 만든 작업 공간에서 작업한다.
        - jungle이라는 유저로 접근한다.
        - vscode로 접근해서 사용할 때 ide에 필요한 extension을 설치할 것을 명세한다.


헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Engine: 실행 바닥
- Image: 설계도
- Container: 실행 중인 환경
- DevContainer: VSCode 연결 규칙

</details>

### 질문 4. Image와 Container는 왜 같은 말이 아닌가?

한 줄 답: 질문 3에서 답변했다.


<details>
<summary>힌트 보기</summary>

- 설계도와 실행 중인 인스턴스의 차이를 떠올려 보자.

</details>

---

## 3. VM과 컨테이너

### 질문 5. VM과 컨테이너는 무엇이 같고, 무엇이 다른가?

한 줄 답: 
    VM(Virtual Machine)과 container의 공통점
        둘 다 어떤 개발 환경이든 제공할 수 있다.
    차이점
        VM은 실제 운영체제 위에서 돌아가는 가상의 컴퓨터로 개발 환경을 제공한다.
        컨테이너는 논리적으로 격리된 가상 환경에서 필요한 개발 환경이 설치된 환경을 제공한다. 필요하다면 컨테이너의 개발 환경을 위해 Docker Engine이 다른 OS를 실행할 수 있다.

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 둘 다 격리된 환경을 만든다.
- 하지만 커널을 어떻게 다루는지가 다르다.

</details>

### 질문 6. 왜 컨테이너는 보통 VM보다 가볍고 빠르다고 하는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 새 운영체제를 통째로 부팅하는지, 기존 커널 위에서 프로세스를 격리해 시작하는지 비교해 보자.

</details>

### 질문 7. "Docker는 가상머신이다"라는 말은 왜 정확하지 않은가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 비슷한 점은 "격리된 환경"을 만든다는 점이다.
- 하지만 방식은 다르다.

</details>

---

## 4. 컨테이너와 운영체제

### 질문 8. `FROM ubuntu:latest`는 정확히 무엇을 뜻하는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- "Ubuntu VM 하나를 띄운다"라고 바로 쓰면 위험하다.
- Ubuntu 사용자 공간이라는 표현을 떠올려 보자.

</details>

### 질문 9. 컨테이너는 어떻게 새 Linux 환경처럼 보이는데, 새 커널을 꼭 부팅하지 않아도 되는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 커널과 사용자 공간을 나눠 생각해 보자.
- 컨테이너는 사용자 입장에서 새 환경처럼 보이게 만든다.

</details>

### 질문 10. "컨테이너는 새 운영체제를 띄운다"라는 말이 왜 반쯤만 맞는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 사용자 경험으로는 새 환경처럼 느껴진다.
- 하지만 내부 동작은 별도 커널 부팅과 다를 수 있다.

</details>

---

## 5. Docker Engine이 하는 일

### 질문 11. Docker Engine은 무엇을 추상화해서 보여 주는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 프로세스 격리
- 자원 제한
- 파일 시스템
- 네트워크
- 실행 생명주기

</details>

### 질문 12. `namespace`와 `cgroup`을 초보자 눈높이로 설명하면 각각 무엇인가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- namespace: "보이는 세계를 나누는 칸막이"
- cgroup: "자원 사용량 관리 장치"

</details>

---

## 6. macOS / Windows / Linux 차이

### 질문 13. Linux에서는 컨테이너가 어떻게 돌아가고, macOS/Windows에서는 어떻게 달라지는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Linux에서는 호스트 커널 공유
- macOS/Windows에서는 Docker Desktop 뒤에 Linux VM

</details>

### 질문 14. "컨테이너는 VM 없이 돈다"라는 말은 언제 맞고, 언제는 틀린가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Linux 호스트와 macOS/Windows 호스트를 나눠서 써 보면 좋다.

</details>

---

## 7. 이 프로젝트 파일과 연결하기

### 질문 15. 이 저장소에서 개발 환경 자체를 정의하는 파일은 무엇인가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- `.devcontainer/Dockerfile`

</details>

### 질문 16. [Dockerfile](../../.devcontainer/Dockerfile)은 정확히 무엇을 준비하는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Ubuntu 기반 사용자 공간
- gcc, gdb, make, cmake, valgrind
- `jungle` 사용자

</details>

### 질문 17. [devcontainer.json](../../.devcontainer/devcontainer_for_vsc.json)은 VSCode에게 무엇을 알려 주는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 어떤 Dockerfile을 쓸지
- 어떤 사용자로 접속할지
- 어떤 확장을 설치할지
- 어떤 컴파일러 경로를 기본으로 볼지

</details>

### 질문 18. [tasks.json](../../.vscode/tasks.json)과 [launch.json](../../.vscode/launch.json)의 역할은 어떻게 다른가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 하나는 빌드
- 하나는 디버깅
- `preLaunchTask`도 같이 떠올려 보자

</details>

### 질문 19. `Reopen in Container`를 누른 뒤부터 `F5`를 누를 때까지 무슨 일이 순서대로 벌어지는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- VSCode가 설정을 읽는다
- Docker가 이미지를 준비한다
- 컨테이너가 실행된다
- VSCode가 붙는다
- gcc 빌드
- gdb 디버깅

</details>

### 질문 20. 내가 보는 화면은 VSCode인데, 실제 gcc와 gdb는 어디서 실행되는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 화면과 실행 장소를 분리해서 생각해 보자.

</details>

---

## 8. 문제 상황으로 확인하기

### 질문 21. 컨테이너를 지우면 소스코드는 어떻게 되는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 이 프로젝트의 DevContainer 흐름에서는 소스코드가 보통 호스트 작업 폴더와 연결되어 보인다.

</details>

### 질문 22. `Dockerfile`을 바꾸면 왜 `Rebuild Container`가 필요할 수 있는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Dockerfile은 이미지 재료를 정의한다.
- 이미 실행 중인 컨테이너는 자동으로 새 이미지로 바뀌지 않는다.

</details>

### 질문 23. 어떤 문제는 환경 문제이고, 어떤 문제는 코드 문제인지 어떻게 구분할 수 있는가?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Docker Desktop이 안 켜짐
- `Reopen in Container` 실패
- `gcc: command not found`
- C 컴파일 에러
- segmentation fault

</details>

---

## 9. 최종 정리

### 질문 24. 이 프로젝트를 한 문장으로 설명하면?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- Docker
- Ubuntu 기반 C 개발 환경
- DevContainer
- gcc/gdb

</details>

### 질문 25. "Docker, VM, Container"를 아직 모르는 사람에게 1분 안에 설명한다면?

한 줄 답:

설명:

이 프로젝트 예시:

헷갈리는 점:

<details>
<summary>힌트 보기</summary>

- 너무 많은 용어보다, 커널 공유와 개발 환경 통일에 집중해 보자.

</details>

---

## 스스로 점검 체크리스트

아래 질문에 `예 / 아니오`로 체크해 보자.

- [ ] 왜 이 프로젝트가 Docker를 쓰는지 내 말로 설명할 수 있다.
- [ ] Image와 Container의 차이를 설명할 수 있다.
- [ ] VM과 컨테이너의 차이를 커널 관점에서 설명할 수 있다.
- [ ] `ubuntu:latest`를 "Ubuntu 사용자 공간" 관점으로 설명할 수 있다.
- [ ] Docker Engine이 무엇을 추상화하는지 대략 설명할 수 있다.
- [ ] Linux와 macOS/Windows에서 컨테이너가 어떻게 다른 구조로 돌아가는지 설명할 수 있다.
- [ ] `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`의 역할을 구분할 수 있다.
- [ ] `Reopen in Container`부터 `F5`까지 흐름을 순서대로 말할 수 있다.
- [ ] 환경 문제와 코드 문제를 어느 정도 구분할 수 있다.

---

## 마지막 미션

아래 문장을 **안 보고** 직접 써 보자.

> 이 프로젝트는 ________________________________________________
>
> Docker는 ________________________________________________
>
> 컨테이너는 VM과 달리 ________________________________________________
>
> Docker Engine은 ________________________________________________
>
> DevContainer는 ________________________________________________

이 다섯 줄이 자연스럽게 써지면, 이해가 꽤 단단해진 것이다.
