# CLion Dev Container 접속 방법 및 필요한 플러그인 정리

작성일: 2026-04-04  
기준: 이 저장소의 현재 설정 + JetBrains CLion 2026.1 공식 문서

## 1. 이 문서의 목적

이 문서는 지금 이 프로젝트를 CLion으로 열어서 Dev Container에 접속하려는 상황을 기준으로,

1. CLion에서 컨테이너에 실제로 어떻게 접속하는지
2. 어떤 플러그인을 설치하거나 활성화해야 하는지
3. 접속이 안 될 때 어디를 먼저 봐야 하는지

만 집중해서 정리한 문서다.

---

## 2. 현재 저장소에서 확인한 상태

이 저장소는 이미 CLion용 Dev Container 설정이 일부 들어가 있다.

- `.devcontainer/devcontainer.json`에는 `customizations.jetbrains.backend = "CLion"` 이 들어 있다.
- 즉, Dev Container를 만들 때 CLion 백엔드를 쓰겠다는 방향은 이미 맞춰져 있다.
- `.devcontainer/Dockerfile`에는 `curl`, `git`, `gcc`, `gdb`, `cmake`, `make`, `valgrind` 등이 들어 있다.
- Mermaid가 들어 있는 Markdown 문서는 `docs/docker/` 아래 여러 개 있다.

현재 파일 기준 핵심 부분:

```json
{
  "name": "data-structures-clion",
  "build": {
    "dockerfile": "Dockerfile",
    "context": ".."
  },
  "remoteUser": "jungle",
  "containerUser": "jungle",
  "updateRemoteUserUID": true,
  "workspaceFolder": "/workspaces/${localWorkspaceFolderBasename}",
  "customizations": {
    "jetbrains": {
      "backend": "CLion"
    }
  }
}
```

즉, 이 프로젝트는 "CLion으로 Dev Container를 시작할 수 있는 최소 설정"은 이미 갖고 있다.

---

## 3. 가장 짧은 답

### 접속 방법

가장 쉬운 방법은 아래 순서다.

1. CLion에서 이 프로젝트 폴더를 연다.
2. `.devcontainer/devcontainer.json` 파일을 에디터에서 연다.
3. 왼쪽 gutter에 보이는 `Create Dev Container` 액션을 누른다.
4. `Create Dev Container and Mount Sources`를 고른다.
5. 백엔드 IDE로 `CLion`을 선택한다.
6. `Services` 창에서 빌드 진행을 확인한다.
7. 빌드가 끝나면 `Connect`를 누른다.
8. JetBrains Client가 열리면서 컨테이너 안 백엔드에 붙는다.

### 필요한 플러그인

필수에 가까운 것은 두 개다.

- `Docker` 플러그인
- `Mermaid` 플러그인

정확히 말하면:

- `Docker` 플러그인은 CLion에 기본 포함되어 있고 기본 활성화 상태다.
- Mermaid 렌더링은 기본 비활성화이며, Markdown 미리보기에서 Mermaid를 보려면 `Mermaid` 플러그인을 직접 설치해야 한다.

별도의 "Dev Containers 전용 플러그인"을 따로 설치하라는 공식 안내는 현재 CLion 문서에 없다.

---

## 4. CLion에서 컨테이너에 접속하는 정확한 방법

### 방법 A. 이미 로컬에 프로젝트가 있는 경우

이 저장소는 이미 `.devcontainer/devcontainer.json`이 있으므로 이 방식이 가장 맞다.

1. CLion으로 `/Users/sisu/Projects/jungle/data_structures_docker` 폴더를 연다.
2. 프로젝트 트리에서 `.devcontainer/devcontainer.json` 파일을 연다.
3. 파일 경로는 `/Users/sisu/Projects/jungle/data_structures_docker/.devcontainer/devcontainer.json` 이다.
4. 에디터 왼쪽 gutter에서 `Create Dev Container` 아이콘을 찾는다.
5. 그 메뉴에서 `Create Dev Container and Mount Sources`를 선택한다.
6. 백엔드 IDE 선택 화면이 나오면 `CLion`을 선택한다.
7. 빌드 진행은 `Services` 툴 윈도우에서 보인다.
8. 빌드가 완료되면 `Connect`를 누른다.
9. 이후 프로젝트는 JetBrains Client로 열린다.

이 방식에서 `Mount Sources`가 뜻하는 것은 다음과 같다.

- 내 로컬 프로젝트 폴더를 컨테이너에 마운트한다.
- 로컬 파일 수정과 컨테이너 내부 파일 변경이 서로 반영된다.
- 지금처럼 이미 로컬 저장소를 가지고 작업하는 경우에는 이 방식이 가장 자연스럽다.

이 프로젝트에서는 `Clone Sources`보다 `Mount Sources`가 더 맞다.

이유:

- 이미 로컬 워크스페이스가 있다.
- 기존 Git 상태와 작업 트리를 그대로 유지할 수 있다.
- 같은 파일을 CLion과 로컬 터미널에서 함께 보기 쉽다.

---

## 5. CLion Welcome Screen에서 접속하는 방법

프로젝트를 아직 열지 않았거나, 이미 등록된 Dev Container 목록에서 다시 시작하고 싶으면 Welcome Screen에서도 가능하다.

순서:

1. CLion Welcome Screen으로 간다.
2. `Remote Development`를 누른다.
3. 오른쪽에서 `Create Dev Container`를 누른다.
4. CLion이 로컬 Docker 연결을 자동으로 찾는지 확인한다.
5. `Path to devcontainer.json`에 이 프로젝트의 `devcontainer.json` 경로를 지정한다.
6. 백엔드 IDE가 `CLion`인지 확인한다.
7. `Build Container and Continue`를 누른다.
8. 빌드가 끝나면 JetBrains Client로 열린다.

이 경로는 특히 아래 상황에서 유용하다.

- 프로젝트를 아직 안 연 상태
- 컨테이너가 목록에만 있고 다시 붙는 흐름이 헷갈릴 때
- CLion이 현재 Docker를 제대로 보는지 먼저 확인하고 싶을 때

---

## 6. 이미 등록된 Dev Container를 다시 찾는 방법

공식 문서 기준으로 최근 Dev Container는 Welcome Screen의 `Dev Containers` 노드 아래에 표시된다.

여기서 할 수 있는 것:

- 최근 Dev Container 목록 확인
- `rebuild`
- `stop`
- `delete`
- 로그 수집

즉, "이미 등록은 된 것 같은데 지금 어디서 다시 보지?" 상태라면 먼저 Welcome Screen의 `Dev Containers` 노드를 보면 된다.

또는 `.devcontainer/devcontainer.json` 파일의 gutter 메뉴에서 `Show Dev Containers`를 열어 현재 상태를 확인할 수 있다.

---

## 7. 어떤 플러그인을 설치해야 하는가

CLion에서는 VSCode의 "extension" 대신 보통 "plugin"이라고 부른다.

### 7-1. 반드시 확인할 플러그인

#### 1. Docker

용도:

- CLion이 로컬 Docker Engine과 통신
- Dev Container 생성/시작/상태 확인
- Services 창에서 컨테이너 빌드 상태 확인

상태:

- CLion에 기본 포함
- 기본 활성화

확인 방법:

1. `Ctrl+Alt+S`
2. `Plugins`
3. `Installed`
4. `Docker` 체크 여부 확인

추가 확인:

- `Settings > Build, Execution, Deployment > Docker`에서 Docker 연결이 잡히는지 확인
- macOS에서는 보통 `Docker for Mac`
- Linux에서는 보통 `Unix socket`
- Windows에서는 보통 `Docker for Windows`

중요:

- Dev Container 관련 기능은 결국 Docker 연결이 살아 있어야 작동한다.
- 공식 문서에서도 Docker 플러그인이 비활성화돼 있으면 먼저 켜라고 안내한다.

#### 2. Mermaid

용도:

- Markdown preview에서 Mermaid 다이어그램 렌더링

상태:

- 기본 비활성화
- 직접 설치 필요

설치 방법:

1. `Ctrl+Alt+S`
2. `Plugins`
3. `Marketplace`
4. `Mermaid` 검색
5. 설치
6. CLion 재시작 또는 플러그인 활성화 확인

주의:

- Mermaid는 "Markdown 파일 안의 미리보기"에서 보이는 기능이다.
- 텍스트 에디터 원문 자체가 Mermaid 그림으로 바뀌는 것은 아니다.
- Markdown preview pane을 같이 열어야 렌더링이 보인다.

### 7-2. 이미 있는 기능

#### Markdown 지원

별도 설치 없이 기본적으로 Markdown 파일을 열고 preview pane을 볼 수 있다.

즉, Mermaid를 보기 위해 필요한 구조는 아래처럼 이해하면 된다.

- Markdown 편집/미리보기 기반: CLion 기본 기능
- Mermaid 렌더링 추가: `Mermaid` 플러그인 설치 필요

### 7-3. 지금 이 프로젝트 기준 결론

지금 당장 확인할 것은 아래 두 가지면 된다.

1. `Docker` 플러그인이 켜져 있는가
2. `Mermaid` 플러그인을 설치했는가

이 둘 외에 "반드시 깔아야 하는 추가 플러그인"은 공식 문서 기준으로 보이지 않았다.

---

## 8. Mermaid를 프로젝트 단위로 고정하고 싶을 때

Mermaid 플러그인을 매번 수동 설치하고 싶지 않다면, JetBrains 공식 문서 기준으로 `devcontainer.json` 안의 `customizations.jetbrains.plugins`에 플러그인을 넣을 수 있다.

절차:

1. JetBrains Marketplace에서 Mermaid 플러그인 페이지를 연다.
2. 플러그인 페이지의 Additional information 섹션에서 plugin ID를 복사한다.
3. `.devcontainer/devcontainer.json`의 `customizations.jetbrains.plugins`에 넣는다.

형태 예시:

```json
{
  "customizations": {
    "jetbrains": {
      "backend": "CLion",
      "plugins": [
        "<Mermaid plugin ID>"
      ]
    }
  }
}
```

이 방식의 장점:

- 새로 컨테이너를 만들 때 필요한 플러그인을 같이 맞출 수 있다.
- 나중에 다른 JetBrains IDE 사용자도 같은 설정을 재현하기 쉽다.

다만 현재 이 저장소에는 아직 Mermaid 플러그인 ID가 적혀 있지 않다.

---

## 9. 접속 전에 꼭 확인할 체크리스트

### 호스트 머신 쪽

- Docker Desktop 또는 Docker Engine이 실제로 실행 중인가
- CLion의 `Docker` 플러그인이 활성화돼 있는가
- CLion이 Docker 연결을 정상 인식하는가
- 프로젝트 루트에 `.devcontainer/devcontainer.json`이 있는가

### 저장소 설정 쪽

- `.devcontainer/devcontainer.json`이 열리는가
- `customizations.jetbrains.backend`가 `CLion`으로 되어 있는가

현재 이 저장소는 이 부분은 이미 충족한다.

### 컨테이너 OS 쪽

JetBrains 공식 문서에는 Dev Container가 시작되지 않을 때 확인할 추가 의존성 목록이 있다.

- `curl`
- `unzip`
- `ps`
- `libxext`
- `libxrender`
- `libxtst`
- `libxi`
- `freetype`
- `procps`
- `gcompat`

현재 이 저장소의 `.devcontainer/Dockerfile`에는 `curl`은 있지만, 위 목록 전체가 다 들어 있지는 않다.

즉:

- 지금 설정만으로도 바로 붙을 수는 있다.
- 하지만 JetBrains 백엔드가 뜨지 않거나 Dev Container 시작이 실패하면, 가장 먼저 Dockerfile 의존성 부족을 의심해야 한다.

---

## 10. 접속이 안 될 때 바로 볼 것

### 증상 1. `Create Dev Container` 버튼이 안 보인다

먼저 확인:

- 정말 `.devcontainer/devcontainer.json` 파일을 에디터로 열었는가
- CLion 버전이 너무 오래되지 않았는가
- Docker 플러그인이 꺼져 있지 않은가

### 증상 2. 빌드 창이 비거나 비활성화된다

JetBrains 공식 troubleshooting 문서에서는 먼저 Docker를 점검하고, 멈춘 것 같으면 Docker를 재시작하라고 안내한다.

### 증상 3. 컨테이너는 떴는데 Mermaid가 안 보인다

확인:

- `Mermaid` 플러그인이 설치되어 있는가
- Markdown preview pane을 실제로 열었는가
- Mermaid 블록이 있는 `.md` 파일을 열고 있는가

### 증상 4. "등록은 된 것 같은데 어디서 다시 여는지 모르겠다"

확인 위치:

- CLion Welcome Screen의 `Dev Containers`
- `devcontainer.json` gutter 메뉴의 `Show Dev Containers`

---

## 11. 이 프로젝트에 대한 실전 추천

지금 이 저장소 기준으로는 아래 순서가 가장 안전하다.

1. CLion에서 프로젝트를 연다.
2. `.devcontainer/devcontainer.json`을 연다.
3. `Create Dev Container and Mount Sources`로 먼저 붙어 본다.
4. `Docker` 플러그인이 켜져 있는지 확인한다.
5. `Mermaid` 플러그인을 설치한다.
6. `docs/docker/DOCKER_LEVEL1_LECTURE.md` 같은 Mermaid 포함 문서를 열고 preview를 확인한다.
7. 연결 실패 시 `.devcontainer/Dockerfile` 의존성 부족 여부를 본다.

즉, 현재 기준으로는 "Docker 플러그인 확인 + Mermaid 플러그인 설치 + Mount Sources로 접속" 이 세 가지가 핵심이다.

---

## 12. 참고한 로컬 파일

- `.devcontainer/devcontainer.json`
- `.devcontainer/Dockerfile`
- `.devcontainer/devcontainer_for_vsc.json`

---

## 13. 참고한 공식 문서

- JetBrains CLion: [Start Dev Container inside IDE](https://www.jetbrains.com/help/clion/start-dev-container-inside-ide.html)
- JetBrains CLion: [Start Dev Container from the IDE welcome screen](https://www.jetbrains.com/help/clion/start-dev-container-from-welcome-screen.html)
- JetBrains CLion: [Recent Dev Containers](https://www.jetbrains.com/help/clion/recent-dev-containers.html)
- JetBrains CLion: [Prerequisites for Dev Containers](https://www.jetbrains.com/help/clion/prerequisites-for-dev-containers.html)
- JetBrains CLion: [Docker connection settings](https://www.jetbrains.com/help/clion/settings-docker.html)
- JetBrains CLion: [Markdown](https://www.jetbrains.com/help/clion/markdown.html)
- JetBrains CLion: [Customizing various Dev Container settings](https://www.jetbrains.com/help/clion/customizing-devcontainer-json-file.html)
- JetBrains CLion: [Troubleshooting Dev Container issues](https://www.jetbrains.com/help/clion/troubleshooting-dev-containers.html)
