# Data Structures 프로젝트용 GCC 학습 및 과제 분석 가이드

## 문서 목적

이 문서는 `krafton-jungle/data_structures_docker` 저장소를 기준으로 아래 4가지를 한 번에 정리하기 위해 작성했다.

1. 이번 주 해야 할 일의 실제 의미를 해석하기
2. 현재 저장소에 들어 있는 구현 과제를 구조적으로 분석하기
3. 이 프로젝트에서 `gcc`를 어떻게 써야 하는지 익히기
4. 오류를 줄이는 컴파일 옵션, 디버깅 옵션, 학습 키워드를 정리하기

즉, 단순히 "`gcc` 옵션 목록"만 적는 문서가 아니라, **이 과제를 잘 풀기 위해 무엇을 알고 있어야 하는지**를 프로젝트 맥락에 맞춰 정리한 문서다.

---

## 1. 이번 주 명세 상세 분석

사용자가 제공한 주간 명세를 이 저장소 기준으로 풀어 쓰면 다음과 같다.

### 1-1. 실습 환경 요구사항의 의미

- 기준 환경은 `Ubuntu 22.04 LTS (x86_64) 이상`
- 제공 저장소는 `Data-Structures` 본문 레포와 이를 위한 `data_structures_docker`
- 즉, 목표는 "내 컴퓨터마다 다른 환경"이 아니라 **같은 Linux 기반 C 개발 환경**에서 실습하는 것이다

이 저장소의 `.devcontainer/Dockerfile`은 실제로 `gcc`, `gdb`, `make`, `cmake`, `valgrind` 등을 설치한다. 따라서 이 프로젝트에서의 환경 세팅은 단순 편의 기능이 아니라, **C 과제를 Linux 기준으로 맞춰서 연습하게 하는 훈련의 일부**다.

### 1-2. "Linked List 까지는 모두 구현"의 의미

이번 주의 최소 완료 기준은 `Linked_List` 폴더의 문제를 모두 구현하는 것이다. 저장소 기준으로는 아래 7개다.

- `Data-Structures/Linked_List/Q1_A_LL.c`
- `Data-Structures/Linked_List/Q2_A_LL.c`
- `Data-Structures/Linked_List/Q3_A_LL.c`
- `Data-Structures/Linked_List/Q4_A_LL.c`
- `Data-Structures/Linked_List/Q5_A_LL.c`
- `Data-Structures/Linked_List/Q6_A_LL.c`
- `Data-Structures/Linked_List/Q7_A_LL.c`

즉, "연결 리스트를 공부한다"가 아니라, **연결 리스트의 삽입/삭제/재배치/분할/재귀 뒤집기까지 직접 손으로 구현한다**가 이번 주 핵심이다.

### 1-3. "팀원들과 합심하여 개념을 익힌다"의 의미

이 명세는 단순 분업형 과제가 아니다. 한 사람이 구현하고 나머지가 복사하는 방식보다 아래 질문을 서로 설명할 수 있어야 한다.

- 왜 `head` 포인터가 바뀌는가?
- 언제 `ListNode **` 같은 이중 포인터가 필요한가?
- 언제 새 노드를 만들어야 하고, 언제 기존 노드를 재연결만 해야 하는가?
- `malloc`으로 만든 메모리를 누가 `free`해야 하는가?
- `size` 필드를 언제 증가/감소해야 하는가?

이 과제는 "자료구조 사용"이 아니라 "자료구조 구현"이므로, 코드 한 줄 한 줄이 메모리 모델과 연결된다.

### 1-4. "기존에 작성된 코드를 수정해야 할 수도 있다"의 의미

이 저장소의 문제 파일은 학습용 프레임이다. 대부분은 공통 함수가 제공되지만, 때로는 아래 같은 일이 생길 수 있다.

- 빈 함수만 채우면 된다고 생각했지만, 템플릿 자체에 사소한 문제점이 있을 수 있음
- 컴파일 경고를 줄이기 위해 `main(void)` 등 작은 수정을 하고 싶어질 수 있음
- 디버깅을 위해 `printf`를 잠깐 넣거나 입력 흐름을 조정할 수 있음

예를 들어 `Data-Structures/Linked_List/Q5_A_LL.c`는 `int c, i;`만 선언하고 `c`를 초기화하지 않은 채 `while (c != 0)`에 들어간다. 이런 코드는 경고 옵션을 켜면 바로 잡히는 종류다.

### 1-5. 추천 학습 순서의 의미

명세의 추천 순서는 매우 실전적이다.

1. C 문법
2. Linux/gcc 사용법
3. 포인터(`&`, `*`)
4. `malloc/free`
5. 과제 구현

이 순서가 중요한 이유는, 자료구조 과제의 버그 대부분이 알고리즘 그 자체보다 아래에서 터지기 때문이다.

- 포인터가 잘못 연결되어 segmentation fault 발생
- `malloc` 안 하고 역참조해서 런타임 오류 발생
- `free`를 안 해서 메모리 누수 발생
- `size`를 안 맞춰서 논리 버그 발생
- 입력은 잘 받았는데 컴파일러 경고를 무시해서 미묘한 버그가 남음

즉, 이번 주의 진짜 학습 목표는 "리스트 문제 7개 풀기"보다 더 넓다. **C의 메모리 모델과 컴파일-디버깅 루프를 몸에 익히는 것**이 핵심이다.

### 1-6. "별도 테스트케이스가 없다"의 의미

이 문장은 매우 중요하다. 이번 주는 자동 채점만 기다리는 주가 아니라, 직접 테스트를 설계해야 한다.

해야 하는 일은 아래와 같다.

- 정상 케이스 테스트
- 빈 리스트 테스트
- 노드 1개만 있는 케이스 테스트
- 모두 홀수/모두 짝수 같은 편향 케이스 테스트
- 중복값, 최대값, 맨 앞/맨 뒤 노드 관련 테스트
- 연산 뒤 메모리 누수 여부 확인

즉, "정답 코드 작성"과 함께 **테스트 설계 능력**도 이번 주 요구사항에 포함된다.

### 1-7. 이번 주 Done의 현실적인 정의

이번 주를 제대로 끝냈다고 말하려면 최소한 아래 조건을 충족해야 한다.

- `Linked_List` 7문제를 모두 구현했다
- 각 파일이 컴파일된다
- 직접 만든 테스트 입력으로 결과를 확인했다
- `gdb` 또는 VSCode 디버거로 최소 1~2개 문제를 추적해 봤다
- 메모리 관련 사고를 설명할 수 있다
- `gcc` 경고 옵션이 왜 필요한지 알고 있다

---

## 2. 저장소 구조 분석

루트 기준으로 중요한 경로는 아래와 같다.

- `README.md`
- `.devcontainer/Dockerfile`
- `.devcontainer/devcontainer.json`
- `.vscode/tasks.json`
- `.vscode/launch.json`
- `Data-Structures/README.md`
- `Data-Structures/Linked_List/*.c`
- `Data-Structures/Stack_and_Queue/*.c`
- `Data-Structures/Binary_Tree/*.c`
- `Data-Structures/Binary_Search_Tree/*.c`

### 2-1. 각 파일의 역할

#### 루트 `README.md`

- Docker와 DevContainer 사용 이유 설명
- VSCode에서 컨테이너로 여는 방법 설명
- F5 디버깅 흐름 설명
- 실습 폴더 구조 설명

#### `.devcontainer/Dockerfile`

- Ubuntu 기반 C 실습 환경 정의
- `gcc`, `gdb`, `make`, `cmake`, `valgrind` 설치
- 즉, 이 저장소가 원하는 "표준 실습실" 정의

#### `.devcontainer/devcontainer.json`

- VSCode가 어떤 컨테이너 설정으로 붙을지 정의
- 기본 컴파일러를 `/usr/bin/gcc`로 잡음
- C/C++ 확장 설치

#### `.vscode/tasks.json`

현재 활성 파일을 아래 방식으로 빌드한다.

```bash
/usr/bin/gcc -g ${file} -o ${fileDirname}/${fileBasenameNoExtension}
```

즉, 기본 설정은 "디버깅 심볼 포함 빌드"만 하고 있으며, 경고 옵션은 켜져 있지 않다.

#### `.vscode/launch.json`

- F5를 누르면 먼저 빌드
- 그 다음 `gdb`로 실행
- 실행 파일은 현재 열려 있는 C 파일 이름과 같은 바이너리

### 2-2. 이 저장소의 과제 구조 패턴

`Data-Structures/README.md`에 적혀 있듯이, 각 문제 파일은 "메인 프레임 제공 + 핵심 함수만 비워 둠" 구조다.

즉, 학생이 해야 할 일은 보통 아래 둘 중 하나다.

- 기존 노드를 재배치하는 알고리즘 작성
- 제공된 보조 함수들을 조합하여 원하는 자료구조 연산 작성

이 구조는 초심자에게는 진입 장벽을 낮추지만, 동시에 **무심코 제공 함수만 쓰다가 포인터 구조를 제대로 이해하지 못하고 지나갈 위험**도 있다.

---

## 3. 현재 프로젝트 구현 과제 분석

이 저장소에는 총 4개 단원이 있다.

1. `Linked_List`
2. `Stack_and_Queue`
3. `Binary_Tree`
4. `Binary_Search_Tree`

이번 주 최소 범위는 1번이지만, 현재 프로젝트 전체 구조를 보면 이후 학습이 어떻게 이어질지도 미리 보인다.

### 3-1. 공통 설계 특징

대부분 문제 파일은 다음 특징을 가진다.

- 자료구조 정의는 수정 금지
- 문제별 핵심 함수 프로토타입은 수정 금지
- `main()`에서 입력을 받아 즉시 동작 확인
- `printList`, `removeAllItems`, `insertNode`, `removeNode` 같은 기본 함수 제공
- 학생은 알고리즘의 핵심 부분만 구현

이 구조는 "자료구조 ADT를 직접 처음부터 설계"하는 과제는 아니다. 대신 **기존 자료구조 위에서 필요한 조작을 구현하는 훈련**에 가깝다.

---

## 4. Linked List 과제 아주 상세한 분석

이번 주 핵심 범위다.

### 4-1. Linked List 공통 골격

모든 Linked List 문제는 거의 같은 자료형을 공유한다.

```c
typedef struct _listnode{
    int item;
    struct _listnode *next;
} ListNode;

typedef struct _linkedlist{
    int size;
    ListNode *head;
} LinkedList;
```

여기서 꼭 이해해야 할 점:

- `head`는 첫 노드의 주소를 가리킨다
- 빈 리스트는 `head == NULL`
- `size`는 노드 개수
- 노드를 추가/삭제할 때 `size`를 맞춰야 한다
- 첫 노드를 바꾸는 연산은 `head` 수정이 핵심이다

### 4-2. 제공되는 공통 보조 함수의 의미

대부분 문제에서 아래 함수들이 제공된다.

- `findNode(LinkedList *ll, int index)`
- `insertNode(LinkedList *ll, int index, int value)`
- `removeNode(LinkedList *ll, int index)`
- `removeAllItems(LinkedList *ll)`
- `printList(LinkedList *ll)`

이 함수들이 이미 있다는 것은 다음을 뜻한다.

- "기본 연결 리스트 삽입/삭제"는 제공됨
- 학생은 그 위에서 문제별 알고리즘을 구현해야 함
- 하지만 포인터 재연결을 이해하지 못해도 된다는 뜻은 아님

오히려 이런 보조 함수가 있을 때일수록 아래를 더 신경 써야 한다.

- 이 문제가 노드 재배치 문제인지
- 값만 옮기는 문제인지
- 새 메모리를 만들지 않고 기존 노드를 재연결해야 더 자연스러운지
- 함수 사용 시 시간복잡도가 커지지 않는지

### 4-3. 문제별 상세 분석

#### Q1. `insertSortedLL`

파일:

- `Data-Structures/Linked_List/Q1_A_LL.c`

구현 대상 함수:

```c
int insertSortedLL(LinkedList *ll, int item);
```

핵심 목표:

- 정렬된 리스트에 새로운 정수를 넣되, 정렬 상태를 유지해야 한다
- 반환값은 "삽입된 index"다

실제로 연습하는 개념:

- 앞/중간/뒤 삽입 분기
- head 변경이 필요한 상황 처리
- 정렬 순서를 깨지 않는 탐색
- 삽입 후 index 계산

자주 나는 실수:

- 빈 리스트 처리 누락
- 가장 작은 값 삽입 시 head 갱신 누락
- 가장 큰 값 삽입 시 마지막 노드 뒤 연결 누락
- 중복값 정책을 일관되게 처리하지 않음
- 삽입 위치는 맞지만 반환 index를 잘못 계산함

직접 만들어볼 테스트:

- 빈 리스트에 `5`
- `1 3 7`에 `0`
- `1 3 7`에 `4`
- `1 3 7`에 `9`
- `1 3 3 7`에 `3`

#### Q2. `alternateMergeLinkedList`

파일:

- `Data-Structures/Linked_List/Q2_A_LL.c`

구현 대상 함수:

```c
void alternateMergeLinkedList(LinkedList *ll1, LinkedList *ll2);
```

핵심 목표:

- 두 리스트를 번갈아 가며 합친다
- 함수 호출 후 `ll1`, `ll2`의 상태를 둘 다 출력하므로, 두 리스트의 최종 상태를 의식해야 한다

실제로 연습하는 개념:

- 두 포인터를 동시에 움직이기
- 한 리스트가 먼저 끝나는 경우 처리
- 남은 노드 처리
- 리스트 간 노드 이동 또는 값 복사 전략 선택

자주 나는 실수:

- `ll1`만 수정하고 `ll2`의 상태를 정리하지 않음
- 마지막 노드 연결에서 `next`를 잘못 이어 사이클 생성
- 크기가 다른 리스트를 처리하지 못함
- 노드를 재사용할지 새로 만들지 일관성이 없음

직접 만들어볼 테스트:

- `ll1 = 1 3 5`, `ll2 = 2 4 6`
- `ll1 = 1 3`, `ll2 = 2 4 6 8`
- `ll1 = Empty`, `ll2 = 2 4`
- `ll1 = 1 3`, `ll2 = Empty`

#### Q3. `moveOddItemsToBack`

파일:

- `Data-Structures/Linked_List/Q3_A_LL.c`

구현 대상 함수:

```c
void moveOddItemsToBack(LinkedList *ll);
```

핵심 목표:

- 홀수 값을 가진 노드들을 리스트 뒤로 이동
- 상대 순서를 유지하는지 여부를 문제 의도에 맞게 확인해야 함

실제로 연습하는 개념:

- 순회하면서 조건에 맞는 노드만 떼어내기
- 순회 중 리스트 구조가 바뀔 때 현재/이전 포인터 관리
- tail 역할을 직접 만들어 쓰는 사고

자주 나는 실수:

- 이동한 노드를 다시 순회해서 무한 루프 발생
- 현재 노드를 뒤로 붙인 뒤 `next` 갱신을 잘못함
- head가 홀수일 때 삭제-재연결 순서 꼬임
- 모두 홀수 또는 모두 짝수일 때 예외 처리 누락

직접 만들어볼 테스트:

- `1 2 3 4 5`
- `2 4 6`
- `1 3 5`
- `1`
- `2`
- `Empty`

#### Q4. `moveEvenItemsToBack`

파일:

- `Data-Structures/Linked_List/Q4_A_LL.c`

구현 대상 함수:

```c
void moveEvenItemsToBack(LinkedList *ll);
```

핵심 목표:

- Q3의 짝수 버전

실제로 연습하는 개념:

- 조건만 바뀌었을 뿐, 포인터 재배치 전략이 재사용 가능함
- 같은 패턴을 일반화하는 연습이 됨

자주 나는 실수:

- Q3 코드를 복사한 뒤 조건만 바꾸고 head/tail 처리 누락
- 마지막 원소가 짝수일 때 끝 처리 미흡

직접 만들어볼 테스트:

- `1 2 3 4 5`
- `1 3 5`
- `2 4 6`
- `2`
- `Empty`

#### Q5. `frontBackSplitLinkedList`

파일:

- `Data-Structures/Linked_List/Q5_A_LL.c`

구현 대상 함수:

```c
void frontBackSplitLinkedList(LinkedList *ll,
                              LinkedList *resultFrontList,
                              LinkedList *resultBackList);
```

핵심 목표:

- 하나의 리스트를 앞부분과 뒷부분으로 나눈다
- 앞 리스트와 뒤 리스트를 각각 별도 결과 리스트로 만든다

실제로 연습하는 개념:

- 전체 길이를 기준으로 중앙 분할
- 홀수 길이에서 어느 쪽이 하나 더 가져갈지 처리
- 원본 리스트를 분해하거나, 결과 리스트에 복사하는 전략 선택
- 결과 리스트 둘 다 `head`, `size`를 올바르게 관리

자주 나는 실수:

- 길이가 홀수일 때 분할 기준이 흔들림
- 원본 리스트를 끊었지만 결과 리스트 `size`를 안 맞춤
- 빈 리스트/1개 리스트 처리 누락

템플릿에서 눈에 띄는 점:

- `main()` 안의 `c`가 초기화되지 않아 경고 옵션에서 잡힌다
- 이 파일은 `gcc -Wall -Wextra -Wpedantic -std=c11 -fsyntax-only` 기준으로 "사용되지 않은 매개변수" 말고도 "초기화되지 않은 변수 사용" 경고가 난다

직접 만들어볼 테스트:

- `1 2 3 4`
- `1 2 3 4 5`
- `1`
- `1 2`
- `Empty`

#### Q6. `moveMaxToFront`

파일:

- `Data-Structures/Linked_List/Q6_A_LL.c`

구현 대상 함수:

```c
int moveMaxToFront(ListNode **ptrHead);
```

핵심 목표:

- 최대값 노드를 리스트 맨 앞으로 이동
- 함수 인자가 `LinkedList *`가 아니라 `ListNode **`라는 점이 핵심이다

실제로 연습하는 개념:

- head 자체를 바꿔야 할 때 왜 이중 포인터가 필요한가
- 최대값 탐색
- 최대값 노드가 이미 맨 앞일 때 처리
- 최대값이 여러 개일 때 어느 노드를 옮길지 정책 결정

자주 나는 실수:

- 최대값 노드의 이전 노드를 추적하지 않음
- head를 바꿔야 하는데 지역 포인터만 바꾸고 끝냄
- 최대값이 첫 노드일 때 불필요한 재연결 수행

직접 만들어볼 테스트:

- `1 5 3 2`
- `9 1 2`
- `1 2 3 9`
- `4 4 1`
- `Empty`

#### Q7. `RecursiveReverse`

파일:

- `Data-Structures/Linked_List/Q7_A_LL.c`

구현 대상 함수:

```c
void RecursiveReverse(ListNode **ptrHead);
```

핵심 목표:

- 연결 리스트를 재귀적으로 뒤집는다

실제로 연습하는 개념:

- 재귀의 base case
- 재귀가 끝난 뒤 링크 방향을 반대로 돌리는 사고
- 마지막 노드를 새 head로 만들기
- 원래 head의 `next = NULL` 처리

자주 나는 실수:

- 종료 조건 누락으로 segmentation fault
- 뒤집은 뒤 tail 처리 누락
- 재귀 복귀 과정에서 `next`를 제대로 끊지 않아 사이클 생성

직접 만들어볼 테스트:

- `1 2 3 4`
- `1`
- `1 2`
- `Empty`

### 4-4. Linked List 단원에서 반복해서 익혀야 할 핵심 포인트

- `head`가 바뀌는 상황을 두려워하지 않기
- 순회 중 노드를 떼고 붙일 때 `prev`, `cur`, `next`를 구분하기
- 삽입/삭제 후 `size`를 맞추기
- 재연결만으로 해결 가능한 문제에서 불필요한 `malloc`을 남발하지 않기
- 함수 인자에 `LinkedList *`가 필요한지, `ListNode **`가 필요한지 구분하기

---

## 5. 이후 단원까지 포함한 전체 과제 지도

이번 주는 Linked List까지지만, 현재 프로젝트 전체 구조를 보면 앞으로 무엇을 배우게 되는지 미리 알 수 있다.

### 5-1. Stack and Queue 단원

파일 수:

- 총 7문제

핵심 문제들:

- `Q1_C_SQ.c`: `createQueueFromLinkedList`, `removeOddValues`
- `Q2_C_SQ.c`: `createStackFromLinkedList`, `removeEvenValues`
- `Q3_C_SQ.c`: `isStackPairwiseConsecutive`
- `Q4_C_SQ.c`: `reverse` for queue
- `Q5_C_SQ.c`: `recursiveReverse` for queue
- `Q6_C_SQ.c`: `removeUntil`
- `Q7_C_SQ.c`: `balanced`

여기서 강화되는 개념:

- linked list 기반 stack/queue 구현
- 추상 자료구조 연산 조합
- 괄호 매칭 같은 전형 문제
- 재귀와 반복 기반 자료구조 조작

### 5-2. Binary Tree 단원

파일 수:

- 총 8문제

핵심 문제들:

- `identical`
- `maxHeight`
- `countOneChildNodes`
- `sumOfOddNodes`
- `mirrorTree`
- `printSmallerValues`
- `smallestValue`
- `hasGreatGrandchild`

여기서 강화되는 개념:

- 재귀 순회
- 트리 높이와 구조적 성질 계산
- 조건 기반 탐색
- 서브트리 사고

### 5-3. Binary Search Tree 단원

파일 수:

- 총 5문제

핵심 문제들:

- `levelOrderTraversal`
- `inOrderTraversal`
- `preOrderIterative`
- `postOrderIterativeS1`
- `postOrderIterativeS2`
- `removeNodeFromTree`

여기서 강화되는 개념:

- BST 삽입 규칙
- 순회 알고리즘
- 스택/큐를 이용한 iterative traversal
- BST 삭제

### 5-4. 전체 프로젝트가 실제로 훈련시키는 것

단원 순서를 보면 이 프로젝트는 아래 능력을 단계적으로 올리도록 설계돼 있다.

1. 포인터와 동적 메모리
2. 연결 기반 선형 자료구조
3. 추상 자료구조 연산
4. 재귀적 구조
5. 탐색 규칙이 있는 트리
6. iterative vs recursive 구현 비교

즉, 단순히 자료구조 지식을 암기하는 프로젝트가 아니라, **C에서 자료구조를 구현하는 근육**을 만들도록 되어 있다.

---

## 6. 이 프로젝트에서 GCC를 어떻게 이해해야 하는가

### 6-1. 먼저 아주 중요한 환경 구분

이 저장소가 의도하는 실습 환경은 아래다.

- Ubuntu 22.04 이상의 Linux 환경
- DevContainer 안의 `/usr/bin/gcc`

하지만 macOS에서 로컬 터미널로 `gcc --version`을 치면 실제로는 `Apple clang`이 나올 수 있다. 즉, "명령 이름이 gcc"라고 해서 항상 GNU GCC인 것은 아니다.

이 문서에서 말하는 실전 사용법은 **가능하면 DevContainer 안의 GNU GCC 기준**으로 이해하는 것이 좋다.

정리:

- 저장소가 의도한 환경: Linux 컨테이너 안의 GNU GCC
- macOS 호스트에서 `gcc`: 보통 Apple clang 래퍼
- 옵션 이름은 많이 비슷하지만 진단 메시지와 세부 동작은 다를 수 있음

### 6-2. GCC가 하는 일

`gcc`는 보통 "컴파일러"라고 부르지만 실제로는 여러 단계를 조율하는 드라이버다.

1. 전처리(Preprocessing)
2. 컴파일(Compilation)
3. 어셈블(Assembly)
4. 링크(Linking)

이 과정을 분리해서 보는 옵션:

- `-E`: 전처리 결과만 보기
- `-S`: 어셈블리 파일까지 만들기
- `-c`: 오브젝트 파일까지만 만들기
- 링크까지 하면 실행 파일 생성

예시:

```bash
gcc -E Q1_A_LL.c -o Q1_A_LL.i
gcc -S Q1_A_LL.c -o Q1_A_LL.s
gcc -c Q1_A_LL.c -o Q1_A_LL.o
gcc Q1_A_LL.o -o Q1_A_LL
```

이걸 아는 이유:

- 전처리 문제인지
- C 문법 문제인지
- 링크 문제인지

를 구분할 수 있기 때문이다.

### 6-3. 이 저장소의 기본 빌드 방식

VSCode 기본 설정은 사실상 아래와 같다.

```bash
/usr/bin/gcc -g 파일이름.c -o 실행파일
```

장점:

- 디버깅 심볼이 들어가서 `gdb` 추적 가능

단점:

- 경고 옵션이 거의 없다
- 표준 버전 지정이 없다
- 버그를 조기에 잡는 옵션이 빠져 있다

따라서 학습용으로는 아래처럼 조금 더 강한 명령을 직접 쓰는 것이 좋다.

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q1_A_LL.c -o Q1_A_LL
```

---

## 7. GCC 옵션 분류별 정리

### 7-1. 가장 기본이 되는 옵션

- `-o 파일명`
  - 출력 파일 이름 지정
- `-g`
  - 디버깅 심볼 포함
- `-O0`
  - 최적화 끄기, 디버깅에 유리
- `-Og`
  - 디버깅 친화적인 최적화
- `-O1`, `-O2`, `-O3`
  - 최적화 수준 증가
- `-std=c11`
  - C 표준 버전 명시

실습 기본 예시:

```bash
gcc -std=c11 -g -O0 Q1_A_LL.c -o Q1_A_LL
```

### 7-2. 꼭 알아야 하는 경고 옵션

초심자에게 가장 중요한 영역이다.

- `-Wall`
  - 기본적으로 중요한 경고 묶음
- `-Wextra`
  - `-Wall`보다 더 넓은 경고
- `-Wpedantic`
  - 표준에 더 엄격한 경고
- `-Werror`
  - 경고를 에러로 취급
- `-Werror=return-type`
  - 반환형 함수에서 return 누락을 에러로
- `-Wshadow`
  - 변수 이름 가리기 경고
- `-Wconversion`
  - 암묵적 형변환 경고
- `-Wsign-conversion`
  - signed/unsigned 변환 경고
- `-Wstrict-prototypes`
  - `int main()` 대신 `int main(void)`를 요구하는 식의 경고
- `-Wmissing-prototypes`
  - 선언 없이 정의된 전역 함수 경고
- `-Wformat=2`
  - `printf/scanf` 포맷 검사 강화
- `-Wundef`
  - 정의되지 않은 매크로 사용 경고

권장 단계별 사용:

#### 입문 단계

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q1_A_LL.c -o Q1_A_LL
```

#### 익숙해진 뒤

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -Wshadow -Wformat=2 -Wstrict-prototypes -g -O0 Q1_A_LL.c -o Q1_A_LL
```

#### 코드가 안정화된 뒤

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -Wshadow -Wformat=2 -Werror -g -O0 Q1_A_LL.c -o Q1_A_LL
```

주의:

- `-Werror`는 좋은 습관이지만, 과제 초반에는 학습 흐름을 끊을 수 있다
- 처음에는 `-Wall -Wextra -Wpedantic`부터 시작하는 것이 현실적이다

### 7-3. 디버깅에 직접 연결되는 옵션

- `-g`
  - 소스코드 라인 정보를 넣어서 `gdb` 추적 가능
- `-g3`
  - 더 풍부한 디버그 정보
- `-ggdb`
  - `gdb` 친화적인 디버그 정보
- `-fno-omit-frame-pointer`
  - 콜스택 추적을 더 읽기 좋게 만드는 데 도움
- `-O0`
  - 디버깅 시 코드 재배치 최소화
- `-Og`
  - 최적화를 조금 하면서도 디버깅 친화적

실전 예시:

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g3 -O0 -fno-omit-frame-pointer Q7_A_LL.c -o Q7_A_LL
```

### 7-4. 메모리/런타임 오류를 잡는 옵션

자료구조 과제에서는 매우 중요하다.

- `-fsanitize=address`
  - 범위 밖 접근, use-after-free, double free 등 탐지
- `-fsanitize=undefined`
  - 정의되지 않은 동작 탐지
- `-fsanitize=leak`
  - 메모리 누수 탐지

보통 아래처럼 쓴다.

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer \
    Q5_A_LL.c -o Q5_A_LL_asan
```

주의:

- ASan과 Valgrind는 목적이 겹치는 면이 있으므로 보통 둘을 동시에 쓰지 않는다
- Sanitizer는 디버그용 빌드에서 쓰고, 제출/최종 빌드에서는 빼는 편이 일반적이다

### 7-5. 정적 분석 관련 옵션

- `-fanalyzer`
  - GCC 정적 분석 기능

이 옵션은 컴파일 전에 코드 흐름을 분석해서 다음 같은 문제를 잡는 데 도움을 줄 수 있다.

- NULL 역참조 가능성
- free 이후 사용 가능성
- 특정 분기에서 초기화 누락 가능성

예시:

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -fanalyzer Q5_A_LL.c -o /tmp/q5_check
```

### 7-6. 전처리/헤더 관련 옵션

- `-I경로`
  - 헤더 파일 탐색 경로 추가
- `-D이름=값`
  - 매크로 정의
- `-U이름`
  - 매크로 정의 해제

현재 과제에서는 크게 필요하지 않지만, 이후 프로젝트에서 많이 쓴다.

예시:

```bash
gcc -DDEBUG=1 -I./include main.c -o main
```

### 7-7. 최적화 옵션

- `-O0`
  - 최적화 없음, 디버깅용
- `-Og`
  - 디버깅 친화적
- `-O1`
  - 가벼운 최적화
- `-O2`
  - 일반적인 릴리즈 기본값
- `-O3`
  - 더 공격적인 최적화
- `-Os`
  - 크기 줄이기 위주 최적화

이번 프로젝트에서는 권장 우선순위:

1. `-O0`
2. `-Og`
3. 필요하면 나중에 `-O2`

자료구조 입문 과제에서는 성능보다 **정확성과 디버깅 가능성**이 우선이다.

---

## 8. 이 프로젝트에 바로 적용 가능한 추천 컴파일 명령

### 8-1. 가장 추천하는 일상용 명령

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q1_A_LL.c -o Q1_A_LL
```

### 8-2. 조금 더 엄격한 명령

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -Wshadow -Wformat=2 -Wstrict-prototypes -g -O0 Q1_A_LL.c -o Q1_A_LL
```

### 8-3. 메모리 버그 추적용 명령

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer \
    Q1_A_LL.c -o Q1_A_LL_asan
```

### 8-4. 정적 분석 시도용 명령

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -fanalyzer Q1_A_LL.c -o Q1_A_LL
```

### 8-5. 프로젝트 기본 설정과 비교

VSCode 기본:

```bash
/usr/bin/gcc -g Q1_A_LL.c -o Q1_A_LL
```

학습 추천:

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q1_A_LL.c -o Q1_A_LL
```

차이:

- 표준 버전 명시
- 경고 활성화
- 최적화 수준 명시

---

## 9. 디버깅 도구와 함께 쓰는 방법

### 9-1. gdb 기본 흐름

빌드:

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q6_A_LL.c -o Q6_A_LL
```

실행:

```bash
gdb ./Q6_A_LL
```

자주 쓰는 명령:

- `break main`
- `break moveMaxToFront`
- `run`
- `next`
- `step`
- `print *ptrHead`
- `print cur->item`
- `backtrace`
- `watch some_pointer`

자료구조 과제에서 특히 좋은 지점:

- `head`가 바뀌기 직전
- 노드를 끊기 직전
- `free` 직전
- 재귀 함수 진입/복귀 지점

### 9-2. Valgrind

이 저장소의 DevContainer에는 `valgrind`가 설치되도록 되어 있다.

기본 예시:

```bash
valgrind --leak-check=full --show-leak-kinds=all ./Q7_A_LL
```

Valgrind로 보기 좋은 것:

- 메모리 누수
- 해제 후 접근
- 잘못된 read/write

주의:

- macOS 호스트에서는 Valgrind 사용이 제한적일 수 있다
- 이 저장소 의도대로라면 Linux DevContainer 안에서 실행하는 것이 맞다

### 9-3. VSCode F5 디버깅

이 프로젝트는 `launch.json`과 `tasks.json` 덕분에 F5로 다음 흐름이 된다.

1. 현재 파일 빌드
2. 빌드된 실행 파일 실행
3. `gdb` 세션 진입

다만 기본 빌드 옵션이 약하므로, 실제 학습용으로는 `tasks.json`에 경고 옵션을 추가해서 쓰는 것이 더 좋다.

예시로 강화하고 싶다면 다음 수준을 고려할 수 있다.

```json
"args": [
  "-std=c11",
  "-Wall",
  "-Wextra",
  "-Wpedantic",
  "-g",
  "${file}",
  "-o",
  "${fileDirname}/${fileBasenameNoExtension}"
]
```

---

## 10. 오류가 없는 C 코드를 쓰기 위해 꼭 알아야 할 것

### 10-1. 경고를 무시하지 않기

이 프로젝트는 실제로 경고 옵션을 켜면 얻는 것이 크다.

예시:

- `Q5_A_LL.c`
  - `c` 초기화 누락
- 여러 파일의 `int main()`
  - `-Wstrict-prototypes` 관점에서 `int main(void)` 권장
- 미구현 상태의 함수들
  - unused parameter, return 누락 경고 발생

즉, 경고는 귀찮은 메시지가 아니라 **버그 후보 목록**이다.

### 10-2. 자료구조 코드는 "값"보다 "연결"을 먼저 생각하기

연결 리스트 문제에서 핵심은 값이 아니라 포인터 연결이다.

항상 아래 순서로 생각하면 좋다.

1. 지금 노드는 어디를 가리키는가?
2. 이 노드를 떼면 이전 노드는 누구와 연결되어야 하는가?
3. head가 바뀌는가?
4. 마지막 노드의 `next`는 NULL인가?
5. size는 맞는가?

### 10-3. 입력 테스트를 작게 시작하기

처음부터 긴 입력으로 테스트하면 디버깅이 어렵다.

추천 순서:

1. 빈 구조
2. 원소 1개
3. 원소 2개
4. 경계값
5. 일반 케이스
6. 긴 케이스

### 10-4. 메모리 규칙을 명확히 하기

- `malloc`한 것은 반드시 언젠가 `free`
- 이미 `free`한 포인터는 다시 쓰지 않기
- 새 노드를 만들지 않아도 되는 문제에서 불필요하게 할당하지 않기
- 함수 호출 전후에 누가 메모리 소유권을 가지는지 생각하기

### 10-5. 포인터 변수 이름을 구체적으로 쓰기

연결 리스트를 다룰 때 좋은 이름:

- `prev`
- `cur`
- `next`
- `maxNode`
- `maxPrev`

이름이 명확하면 버그가 줄어든다.

---

## 11. 이 저장소에서 특히 눈여겨볼 경고/버그 포인트

### 11-1. `Q5_A_LL.c`의 초기화되지 않은 변수

`c`가 초기화되지 않은 상태로 `while (c != 0)`에 들어갈 수 있다. 이런 버그는 운이 나쁘면 그냥 지나가고, 운이 좋으면 경고로 먼저 잡힌다.

학습 포인트:

- 경고 옵션은 "나중에"가 아니라 "처음부터" 켜는 것이 좋다

### 11-2. `main` 프로토타입

여러 파일이 `int main()` 형태를 쓰고 있다. 현대 C에서는 `int main(void)`가 더 명시적이다.

학습 포인트:

- 함수 프로토타입과 C 표준 문법에 민감해질수록 코드 품질이 좋아진다

### 11-3. 미구현 함수에서의 경고

빈 함수는 당연히 아래 경고를 발생시킬 수 있다.

- unused parameter
- non-void function does not return a value

이건 구현 전에는 자연스러운 경고다. 하지만 구현 후에도 남아 있다면 실제 문제일 수 있다.

### 11-4. VSCode 기본 빌드가 너무 약함

기본 `-g`만으로는 런타임 디버깅은 가능하지만, 정적 수준의 많은 실수를 놓친다.

학습 포인트:

- "빌드가 된다"와 "좋은 코드다"는 다르다

---

## 12. 추천 학습 루프

이 프로젝트에서 가장 효율적인 루프는 아래와 같다.

1. 문제 파일의 `main()`을 읽어 입출력 흐름 파악
2. 구현 대상 함수 프로토타입 확인
3. 제공된 보조 함수 읽기
4. 종이에 포인터 변화 그리기
5. `gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 ...`로 컴파일
6. 작은 테스트 입력으로 실행
7. 이상하면 `gdb` 또는 F5로 추적
8. 메모리 의심 시 `valgrind` 또는 sanitizer 사용
9. 최종적으로 경고 없는 상태에 가깝게 다듬기

---

## 13. 꼭 공부해야 할 키워드 목록

### 13-1. C 기초

- C storage duration
- stack memory vs heap memory
- pointer arithmetic
- address-of operator
- dereference operator
- NULL pointer
- function prototype
- undefined behavior
- segmentation fault

### 13-2. 동적 메모리

- `malloc`
- `calloc`
- `realloc`
- `free`
- memory leak
- dangling pointer
- double free
- use after free

### 13-3. 연결 리스트

- singly linked list
- head pointer
- tail pointer
- node insertion
- node deletion
- pointer relinking
- dummy node
- recursive reverse
- split list
- stable partition

### 13-4. Stack / Queue

- LIFO
- FIFO
- push
- pop
- enqueue
- dequeue
- linked-list-based stack
- linked-list-based queue

### 13-5. Tree / BST

- tree traversal
- pre-order
- in-order
- post-order
- level-order
- recursion tree
- tree height
- BST insertion
- BST deletion

### 13-6. GCC / 빌드

- preprocessing
- compilation
- assembly
- linking
- object file
- executable
- symbol
- debug symbol
- static analysis
- sanitizer

### 13-7. 디버깅

- gdb breakpoint
- watchpoint
- backtrace
- stack frame
- core dump
- valgrind memcheck
- address sanitizer
- undefined behavior sanitizer

---

## 14. 추천 명령어 치트시트

### 현재 파일 빌드

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 Q1_A_LL.c -o Q1_A_LL
```

### 실행

```bash
./Q1_A_LL
```

### gdb 실행

```bash
gdb ./Q1_A_LL
```

### valgrind 실행

```bash
valgrind --leak-check=full --show-leak-kinds=all ./Q1_A_LL
```

### sanitizer 빌드

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer \
    Q1_A_LL.c -o Q1_A_LL_asan
```

### 전처리 결과 보기

```bash
gcc -E Q1_A_LL.c -o Q1_A_LL.i
```

### 어셈블리 보기

```bash
gcc -S Q1_A_LL.c -o Q1_A_LL.s
```

### 오브젝트 파일만 만들기

```bash
gcc -c Q1_A_LL.c -o Q1_A_LL.o
```

---

## 15. 결론

이번 주 과제의 핵심은 "Linked List 구현 7문제"이지만, 실제 학습 주제는 더 넓다.

- C 포인터
- 동적 메모리
- Linux 기반 개발 흐름
- `gcc` 경고/디버그 옵션
- 스스로 테스트를 만드는 습관

이 저장소는 그 연습을 하기에 꽤 잘 짜여 있지만, 기본 VSCode 빌드 옵션은 다소 약하다. 따라서 실제로는 아래 한 줄을 기본 습관으로 삼는 것이 좋다.

```bash
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 파일명.c -o 실행파일명
```

그리고 자료구조 문제를 풀 때는 항상 이렇게 생각하면 된다.

- 컴파일 경고는 없는가?
- head는 올바른가?
- next 연결은 올바른가?
- size는 맞는가?
- free는 누락되지 않았는가?
- 빈 구조와 경계 케이스를 테스트했는가?

이 질문들에 자연스럽게 답할 수 있게 되면, 이번 주 목표를 제대로 달성한 것이다.
