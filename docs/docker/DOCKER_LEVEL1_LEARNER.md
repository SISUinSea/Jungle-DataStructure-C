# Docker/DevContainer 수준 1 학습자용

  

## 이 문서의 목표

  

이 문서는 이 프로젝트를 처음 접하는 학습자가 Docker와 VSCode DevContainer를 이용해 **실제로 실습을 시작할 수 있는 수준**까지 빠르게 올라가도록 돕는 학습자용 자료다.

  

수준 1에서 목표는 딱 3가지다.

  

- 왜 이 프로젝트가 Docker를 쓰는지 말할 수 있다.

- VSCode에서 `Reopen in Container`를 실행할 수 있다.

- C 파일을 열고 `F5`로 빌드와 디버깅을 시작할 수 있다.

  

이 단계에서는 Docker를 깊게 공부하지 않아도 된다. 지금은 **개발 환경이 어떻게 맞춰지는지 감을 잡고, 직접 써 보는 것**이 더 중요하다.

  

---

  

## 이 문서를 가장 효율적으로 쓰는 방법

  

이 문서는 처음부터 끝까지 조용히 읽기보다, 아래 순서로 쓰는 것이 가장 효율적이다.

  

1. `수업 한 줄 요약`과 `빠른 구조 그림`만 먼저 본다.

2. 바로 `따라 하기` 단계로 가서 실제로 실행해 본다.

3. 끝나고 `확인 질문`에 자기 말로 답해 본다.

4. 마지막에 `체크리스트`로 스스로 수준 1 달성 여부를 확인한다.

  

즉, 이 문서는 읽기 자료이면서 동시에 실습 가이드다.

  

---

  

## 수업 한 줄 요약

  

이 프로젝트는 Docker로 Linux 기반 C 개발 환경을 준비해 두고, VSCode가 DevContainer를 통해 그 환경에 접속해서 코드를 빌드하고 디버깅하게 만든다.

  

---

  

## 먼저 알아야 할 핵심 3개

  

### 1. 왜 Docker를 쓰는가

  

사람마다 운영체제가 다르고, gcc나 gdb 설치 상태도 다르다. 그러면 같은 과제를 해도 환경 때문에 결과가 달라질 수 있다.
> [question] 무슨 말인지 모르겠어. gcc, gdb 설치 상태가 다른게 왜 과제를 해도 환경 때문에 결과가 달라진다는거야???
> 아니면 옛날에 다른 영상에서 본 게 있는데, '개발 환경이 달라서 A 개발자 컴퓨터에서는 되던 무언가가 B 개발자의 컴퓨터에서 안 되거나 서버 컴퓨터에서 안 되는 경우가 있었다. 그 이유 중 대부분은 개발 환경(설치된 라이브러리 버전이나 운영체제 등이 미묘하게 달라서)이 달라서 그랬던 거였다. 그런 문제를 해결하기 위해서 아주 초기에는 모든 컴퓨터의 개발 환경(운영체제, 라이브러리 버전)을 완전히 동일하게 맞추려고 했다. ... 그러다가 도커가 개발되었다.'
> 이거랑 관련이 있는 거 같아. 근데 정확하게 모르겠어. 근데 초창기 방식은 아주 웃기는 방식이엇을 것 같아. python 뭐 특정 라이브러리를 개인 컴퓨터에서 아무도 모르게 그냥 업데이트 하면 대형 사고가 날 수 있는거고, 그래서 항상 '저 python 라이브러리 3.10 에서 3.11로 업데이트 하라고 뜨는게 이거 해도 되나요??' 하는 등 뭐 하나 할때마다 호들갑을 팀 전체가 떨어야 하는 웃기는 상황이 있던거네
> 
> [answer] 맞아. 네가 떠올린 그 사례와 같은 이야기다. "환경 때문에 결과가 달라진다"는 말은 같은 코드를 써도 운영체제, 컴파일러 버전, 디버거, 라이브러리, CPU 아키텍처가 다르면 빌드 성공/실패, 경고 메시지, 실행 결과, 디버깅 가능 여부가 달라질 수 있다는 뜻이다.
> 예를 들어 어떤 사람은 Linux + gcc 13 환경이라서 바로 빌드되는데, 다른 사람은 macOS 또는 Windows라서 설정이 다르거나 gdb가 바로 안 붙을 수 있다. 또 gcc 버전이 다르면 한쪽에서는 그냥 넘어가는 코드가 다른 쪽에서는 경고나 에러가 날 수 있다.
> 네가 적은 "누가 라이브러리를 업데이트하면 팀 전체가 흔들릴 수 있다"는 감각도 정확히 연결된다. Docker는 프로젝트가 사용할 운영체제와 도구 버전을 통째로 묶어 두어서, 각자 개인 컴퓨터 상태와 상관없이 같은 개발 환경에서 과제를 하게 만든다.
  

Docker는 이 차이를 줄여 준다. 이 프로젝트에서는 **같은 Linux 기반 C 개발 환경**을 모두가 쓰게 만드는 역할을 한다.

  

### 2. DevContainer는 무엇을 하는가

  

DevContainer는 VSCode가 Docker 컨테이너를 **개발 환경처럼 사용**하게 해 주는 기능이다.
> [Question] 컨테이너라는건 뭐고, DevContainer는 또 뭐야?? 개발환경처럼 쓴다는 건 뭐야??
> [answer] 컨테이너는 Image를 실제로 실행한 "작은 Linux 작업실"이라고 생각하면 된다. 그 안에는 운영체제, gcc, gdb, 필요한 설정이 들어 있다.
> DevContainer는 VSCode가 그 작업실에 접속해서, 그 안을 내 개발 컴퓨터처럼 쓰게 해 주는 기능과 설정 묶음이다.
> 그래서 "개발환경처럼 쓴다"는 말은 내가 VSCode에서 파일을 열고, 터미널을 열고, `F5`를 눌러도 실제 작업은 컨테이너 안의 gcc와 gdb가 수행한다는 뜻이다. 화면은 VSCode지만, 도구가 돌아가는 장소는 컨테이너다.

  

즉, 단순히 컨테이너를 띄우는 데서 끝나는 것이 아니라, VSCode가 그 안에서 파일을 열고, 빌드하고, 디버깅할 수 있게 연결해 준다.

  

### 3. 내 코드는 어디서 실행되는가

  

지금 내가 보는 편집기는 VSCode지만, 실제로 gcc와 gdb가 동작하는 곳은 **컨테이너 안의 Linux 환경**이다.

  

이 감각 하나를 잡는 것이 수준 1의 핵심이다.

  

---

  

## 빠른 구조 그림

  

아래 그림에서 "내 컴퓨터 위의 VSCode와 Docker가, 컨테이너 안의 Linux 개발 환경을 사용하게 만든다"는 흐름만 이해하면 된다.

  

```mermaid
flowchart LR
User["학습자"] --> VSCode["VSCode"]
VSCode -->|"Reopen in Container"| Docker["Docker Desktop"]
Docker -->|"컨테이너 실행"| Container["Linux 컨테이너"]
VSCode -->|"컨테이너에 접속"| Container
Container --> Tools["gcc / gdb"]
Tools --> Result["C 코드 빌드/디버깅"]
```

  

이 그림을 보고 아래 두 문장을 말할 수 있으면 충분하다.

  

- VSCode는 Docker 컨테이너에 접속해서 개발한다.

- 실제 컴파일과 디버깅은 컨테이너 안에서 일어난다.

  > [comment]  정확하게 어떻게 일어나는건지는 모르겠는데, 일단 이 그림을 보고 말할 수 있어.
  > 1. VSC에서 컨테이너에 접속해서 실행한다.
  > [answer] 수준 1에서는 이 정도로 말할 수 있으면 충분하다. 다만 표현만 조금 더 정확하게 하면 "VSCode가 컨테이너에 접속하고, 컨테이너 안의 gcc/gdb로 빌드와 디버깅을 실행한다"가 가장 좋다.
  > VSCode 자체가 통째로 컨테이너 안에서 도는 것이라기보다, VSCode가 컨테이너 안 도구를 쓰도록 연결된다고 이해하면 된다.

---

  

## 아주 짧게 보는 용어

  

수준 1에서는 아래 3개만 구분하면 된다.

  

- Docker Image: 개발 환경 설계도

- Docker Container: 실제로 실행 중인 개발 환경

- DevContainer: VSCode가 그 컨테이너를 개발 환경처럼 쓰게 해 주는 방식

  

외워야 할 것은 많지 않다. 지금은 "Image는 설계도, Container는 실행 중인 환경" 정도만 기억해도 충분하다.

  

---

  

## 바로 따라 하기

  

아래 순서를 실제로 해 보자.

  

1. Docker Desktop을 설치하고 실행한다.

2. 이 프로젝트 폴더를 VSCode에서 연다.

3. 명령 팔레트에서 `Dev Containers: Reopen in Container`를 실행한다.

4. 컨테이너가 준비될 때까지 기다린다.

5. C 파일 하나를 연다.

6. `F5`를 눌러 빌드와 디버깅을 시작한다.

  

처음 컨테이너를 준비할 때는 시간이 걸릴 수 있다. 이건 오류가 아니라, 개발 환경을 처음 만드는 과정이다.

  > [Question]했는데 아주 이상한 결과가 나왔어. 그냥 hello world 를 출력하는 프로그램인데 결과가 
   > ```  
=thread-group-added,id="i1"

GNU gdb (Ubuntu 15.1-1ubuntu1~24.04.1) 15.1

Copyright (C) 2024 Free Software Foundation, Inc.

License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>

This is free software: you are free to change and redistribute it.

There is NO WARRANTY, to the extent permitted by law.

Type "show copying" and "show warranty" for details.

This GDB was configured as "aarch64-linux-gnu".

Type "show configuration" for configuration details.

For bug reporting instructions, please see:

<https://www.gnu.org/software/gdb/bugs/>.

Find the GDB manual and other documentation resources online at:

<http://www.gnu.org/software/gdb/documentation/>.

For help, type "help".

Type "apropos word" to search for commands related to "word".

Warning: Debuggee TargetArchitecture not detected, assuming x86_64.

=cmd-param-changed,param="pagination",value="off"

Downloading separate debug info for system-supplied DSO at 0xffff9239b000...

Stopped due to shared library event (no libraries added or removed)

Loaded '/lib/ld-linux-aarch64.so.1'. Symbols loaded.

[Thread debugging using libthread_db enabled]

Using host libthread_db library "/lib/aarch64-linux-gnu/libthread_db.so.1".

Breakpoint 1, main () at /workspaces/data_structures_docker/test.c:5

5 printf("Hello, World!\n");

Loaded '/lib/aarch64-linux-gnu/libc.so.6'. Symbols loaded.

[Inferior 1 (process 609) exited normally]

The program '/workspaces/data_structures_docker/test' has exited with code 0 (0x00000000).
  > ``` 
  > 이렇게 나왔어.
  > [answer] 이건 이상한 게 아니라, `F5`로 "실행"이 아니라 "디버깅 시작"을 했기 때문에 보이는 GDB 로그다.
  > 중요한 부분만 읽으면 된다. `GNU gdb ...`는 디버거가 켜졌다는 뜻이고, `Breakpoint 1, main () ...`은 `main` 함수 근처에서 멈춰 디버깅을 시작했다는 뜻이며, `exited normally`는 프로그램이 정상 종료되었다는 뜻이다.
  > 즉, 빌드와 디버깅은 정상적으로 된 것이다. `Hello, World!` 문자열은 Debug Console 대신 Terminal 쪽에 보이거나, 디버거 로그에 묻혀 눈에 덜 띌 수 있다.
  > 순수하게 프로그램 출력만 보고 싶다면 터미널에서 `./test`를 실행하거나 `Run Without Debugging`으로 실행해 보면 된다.
  > 중간의 `TargetArchitecture not detected` 같은 문구는 디버거가 아키텍처를 추정하면서 남긴 메시지인데, 마지막에 정상 종료가 떴다면 지금 단계에서는 큰 문제로 보지 않아도 된다.

---

  

## 따라 하기 그림

  

실습 순서는 아래처럼 이해하면 된다.

  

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

  

여기서 중요한 건 세부 내부 동작이 아니라 아래 두 가지다.

  

- `Reopen in Container`는 개발 환경에 들어가는 단계다.

- `F5`는 그 환경 안에서 빌드와 디버깅을 시작하는 단계다.

  

---

  

## 실습하면서 꼭 기억할 문장

  

### 문장 1

  

Docker는 코드를 맞추는 도구가 아니라, 코드를 실행하는 환경을 맞추는 도구다.

  

### 문장 2

  

이 프로젝트에서 Docker를 쓰는 이유는 배포가 아니라 학습용 개발 환경 통일이다.

  

### 문장 3

  

VSCode 화면에서 작업하지만, 실제 컴파일러와 디버거는 컨테이너 안에 있다.

  

---

  

## 혼자서 답해 보는 확인 질문

  

아래 4개에 자기 말로 답해 보자.

  

1. 왜 이 프로젝트는 그냥 로컬 설치 대신 Docker를 쓸까?
	1. 개발 환경을 완벽하게 동일하게 세팅해야 환경 차이에 의한 의도치 않은 버그/오류를 예방할 수 있음.
	2. 그걸 편하게 하기 위해서 Docker라는 툴을 씀

2. DevContainer는 정확히 무엇을 도와줄까?
	1. 도커 컨테이너에 접속해서 개발할 수 있는 '창문'같은거?

3. 내가 C 파일을 `F5`로 실행할 때, 실제 gcc와 gdb는 어디서 동작할까?
	1. 도커 컨테이너에서 동작한 결과가 VSC 콘솔등에 나타남.

4. Docker Image와 Container의 차이는 무엇일까?
	1. 이미지는 어떤 개발 환경을 구성해주세용 이라고 말하는 설계도이고,
	2. Container는 어떤 개발 환경을 실제로 만든 건물 같은거다.

  

이 질문에 막힘 없이 답할 수 있으면 수준 1 이해는 충분하다.

  

---

  

## 자주 하는 오해

  

### 오해 1

  

"Docker를 쓰면 코드 버그도 자동으로 해결된다."

  

아니다. Docker는 환경을 맞춘다. 코드 오류는 직접 고쳐야 한다.

  

### 오해 2

  

"VSCode에서 보는 파일은 모두 내 컴퓨터에서만 실행된다."

  

이 프로젝트에서는 컴파일과 디버깅이 컨테이너 안에서 일어난다.

  

### 오해 3

  

"수준 1을 이해하려면 Docker 명령어를 많이 알아야 한다."

  

아니다. 이 저장소에서는 VSCode가 많은 작업을 대신해 준다. 지금은 개념과 흐름을 이해하는 것이 더 중요하다.

  

---

  

## 수준 1 완료 체크리스트

  

아래 체크가 되면 수준 1은 완료다.

  

- Docker Desktop을 켰다.

- VSCode에서 프로젝트를 열었다.

- `Reopen in Container`를 실행했다.

- C 파일을 열고 `F5`를 눌렀다.

- 왜 Docker를 쓰는지 설명할 수 있다.

- DevContainer의 역할을 한 문장으로 설명할 수 있다.

- 내 코드가 어디서 빌드/디버깅되는지 설명할 수 있다.

  

---

  

## 여기까지 이해하면 충분한 것

  

수준 1에서는 아래까지만 이해하면 된다.

  

- Docker는 환경을 맞춘다.

- DevContainer는 VSCode가 그 환경을 쓰게 만든다.

- 이 프로젝트에서는 C 코드가 컨테이너 안에서 빌드되고 디버깅된다.

  

그 이상은 지금 당장 몰라도 괜찮다.

  

---

  

## 다음 단계

  

다음 단계에서는 아래를 이해하면 된다.

  

- `Dockerfile`은 실제로 무엇을 설치하는가

- `devcontainer.json`은 VSCode 동작을 어떻게 바꾸는가

- `tasks.json`과 `launch.json`은 `F5` 흐름을 어떻게 연결하는가

  

이 단계는 [DOCKER_LEVEL2_LECTURE.md](./DOCKER_LEVEL2_LECTURE.md)와 [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md)에서 더 자세히 볼 수 있다.
