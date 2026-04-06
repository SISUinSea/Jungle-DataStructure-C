# Docker 필수 8문항 압축 가이드

## 왜 이 파일이 필요한가

기존 [DOCKER_UNDERSTANDING_SELF_CHECK_TEMPLATE.md](./DOCKER_UNDERSTANDING_SELF_CHECK_TEMPLATE.md)는 아주 좋지만, 질문이 25개라서 짧은 시간 안에 전체를 다 답하기에는 부담이 될 수 있다.

이 파일은 그중에서 **이 프로젝트를 이해하는 데 꼭 필요한 질문 8개만 뽑은 압축판**이다.

이 8개만 자기 말로 설명할 수 있으면, 아래 핵심이 대부분 잡힌다.

- 왜 Docker를 쓰는가
- Docker의 핵심 용어가 무엇인가
- VM과 컨테이너는 어떻게 다른가
- 이 프로젝트에서 DevContainer와 VSCode는 어떻게 동작하는가
- 문제가 생겼을 때 환경 문제와 코드 문제를 어떻게 나눌 것인가

---

## 사용 방법

추천 순서:

1. 먼저 [README.md](../../README.md), [DOCKER_DEVCONTAINER_READING_GUIDE.md](./DOCKER_DEVCONTAINER_READING_GUIDE.md), [DOCKER_VM_ENGINE_CONTAINER_GUIDE.md](./DOCKER_VM_ENGINE_CONTAINER_GUIDE.md)를 읽는다.
2. 아래 8개 질문에 `한 줄 답`과 `설명`을 직접 써 본다.
3. 시간이 남으면 원본 [DOCKER_UNDERSTANDING_SELF_CHECK_TEMPLATE.md](./DOCKER_UNDERSTANDING_SELF_CHECK_TEMPLATE.md)로 확장한다.

추천 답변 형식:

```md
### 질문

한 줄 답:

설명:

이 프로젝트 예시:
```

---

## 필수 8문항

### 1. 왜 그냥 로컬 설치 대신 Docker를 쓰는가?

이 질문으로 확인하는 것:

- Docker를 쓰는 목적이 `코드 통일`이 아니라 `환경 통일`인지
- 운영체제, 툴체인, 라이브러리 차이가 왜 문제인지

써 볼 질문:

> 이 프로젝트는 왜 그냥 내 컴퓨터에 gcc를 설치하는 대신 Docker를 쓰는가?

---

### 2. Docker가 정확히 무엇을 통일해 주는가?

이 질문으로 확인하는 것:

- `개발환경`이라는 말을 너무 크게 뭉뚱그리지 않고 설명할 수 있는지
- 운영체제 사용자 공간, `gcc/gdb`, 패키지, 사용자/작업 환경, VSCode 연결 설정까지 떠올릴 수 있는지

써 볼 질문:

> 이 프로젝트에서 Docker가 통일해 주는 것은 정확히 무엇인가?

---

### 3. Docker Engine, Image, Container, DevContainer는 각각 무엇인가?

이 질문으로 확인하는 것:

- 핵심 용어 4개를 서로 섞지 않고 따로 설명할 수 있는지
- `Dockerfile -> Image -> Container` 흐름을 설명할 수 있는지

써 볼 질문:

> Docker Engine, Image, Container, DevContainer는 각각 무엇인가?

---

### 4. Image와 Container는 왜 같은 말이 아닌가?

이 질문으로 확인하는 것:

- 설계도와 실행 중인 인스턴스를 정확히 구분하는지
- Docker를 파일과 실행 상태로 나눠서 생각할 수 있는지

써 볼 질문:

> Image와 Container는 왜 같은 말이 아닌가?

---

### 5. VM과 컨테이너는 무엇이 같고, 무엇이 다른가?

이 질문으로 확인하는 것:

- 둘 다 격리된 실행 환경이라는 공통점을 아는지
- VM은 보통 자기 커널을 가진 별도 OS, 컨테이너는 보통 같은 Linux 커널 공유라는 차이를 설명할 수 있는지

써 볼 질문:

> VM과 컨테이너는 무엇이 같고, 무엇이 다른가?

---

### 6. `FROM ubuntu:latest`는 무엇을 뜻하는가, 컨테이너는 왜 새 Linux처럼 보이는가?

이 질문으로 확인하는 것:

- `ubuntu:latest`를 곧바로 `Ubuntu VM`으로 오해하지 않는지
- 컨테이너가 사용자 공간과 실행 환경을 분리해서 보여 준다는 점을 이해하는지

써 볼 질문:

> `FROM ubuntu:latest`는 정확히 무엇을 뜻하는가?

또는

> 컨테이너는 어떻게 새 Linux 환경처럼 보이는데, 새 커널을 꼭 부팅하지 않아도 되는가?

둘 중 하나만 제대로 답해도 좋고, 여유가 있으면 둘 다 답해도 좋다.

---

### 7. `Reopen in Container`부터 `F5`까지 무슨 일이 벌어지는가?

이 질문으로 확인하는 것:

- 이 프로젝트의 실제 동작 흐름을 설명할 수 있는지
- `Dockerfile`, `devcontainer.json`, `tasks.json`, `launch.json`의 역할을 연결할 수 있는지

써 볼 질문:

> `Reopen in Container`를 누른 뒤부터 `F5`를 누를 때까지 무슨 일이 순서대로 벌어지는가?

---

### 8. 환경 문제와 코드 문제를 어떻게 구분하는가?

이 질문으로 확인하는 것:

- Docker Desktop 문제, 컨테이너 문제, VSCode 연결 문제, 빌드/디버깅 설정 문제, C 코드 문제를 어느 정도 나눌 수 있는지
- 실제 실습에서 당황하지 않고 어디를 먼저 봐야 할지 판단할 수 있는지

써 볼 질문:

> 어떤 문제는 환경 문제이고, 어떤 문제는 코드 문제인지 어떻게 구분할 수 있는가?

---

## 시간이 더 없을 때의 최소 6문항

정말 시간이 부족하면 아래 6개만 먼저 해도 된다.

1. 왜 Docker를 쓰는가
2. Docker Engine, Image, Container, DevContainer는 각각 무엇인가
3. Image와 Container는 왜 다른가
4. VM과 컨테이너는 무엇이 다른가
5. `Reopen in Container`부터 `F5`까지 무슨 일이 벌어지는가
6. 환경 문제와 코드 문제를 어떻게 구분하는가

---

## 이 8개가 중요한 이유

이 8개는 딱 네 축을 모두 덮는다.

- `왜 쓰는가`: 질문 1, 2
- `핵심 용어`: 질문 3, 4
- `VM/컨테이너 본질`: 질문 5, 6
- `이 프로젝트에서 실제로 어떻게 동작하는가`: 질문 7, 8

즉, 이 8개를 설명할 수 있으면 **이 저장소에서 필요한 Docker 감각의 대부분**을 갖춘 셈이다.

---

## 마지막 점검

아래 다섯 줄을 안 보고 써 볼 수 있으면 거의 충분하다.

> 이 프로젝트는 왜 Docker를 쓰는가?  
> Docker가 통일하는 것은 무엇인가?  
> Image와 Container는 어떻게 다른가?  
> VM과 컨테이너는 커널 관점에서 어떻게 다른가?  
> VSCode는 이 프로젝트에서 컨테이너를 어떻게 개발 환경처럼 사용하는가?
