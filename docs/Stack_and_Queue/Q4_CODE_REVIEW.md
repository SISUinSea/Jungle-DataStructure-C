# Q4 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c`

참조 명세:

- `Data-Structures/Stack_and_Queue/Stack and Queues Questions.pdf`
  - Q4 reverse queue 문제

이번 리뷰에서 사용한 검증:

- `bash Data-Structures/Stack_and_Queue/run_q4_c_sq_test.sh`
  - 결과: 공개 케이스 `pdf_reverse_queue` 실행 중 `Abort trap: 6`
- `clang --analyze Data-Structures/Stack_and_Queue/Q4_C_SQ.c`
  - 결과: 초기화되지 않은 값 사용 관련 warning 2건
- `clang -std=c11 -Wall -Wextra -Wpedantic Data-Structures/Stack_and_Queue/Q4_C_SQ.c`
  - 결과: `int main()` strict prototype 경고 1건
- 수동 재현
  - 입력: `1 1 1 2 1 3 1 4 1 5 2 0`
  - 결과: option 2 진입 직후 프로그램 중단

## 발견 사항

### 1. [High] `reverse()`가 보조 stack `s`를 초기화하지 않아 첫 호출에서 바로 undefined behavior가 난다

위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:115-125`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:149-150`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:217-238`

왜 문제인가:

- `Stack s;`는 지역 변수인데 `head`, `tail`, `size`를 하나도 초기화하지 않았다.
- 그 상태에서 첫 `push(&s, item)`은 `insertNode(&(s->ll), 0, item)`을 호출하고, `insertNode()`는 `ll->head`와 `ll->size`를 읽는다.
- 이어지는 `while (!isEmptyStack(&s))`도 초기화되지 않은 `size`를 조건식에서 다시 읽는다.
- 즉 `queue -> stack -> queue`라는 알고리즘 선택은 맞지만, 실제 구현은 첫 reverse에서 메모리 쓰레기 값을 자료구조 상태로 사용한다.

재현:

```text
1
1
1
2
1
3
1
4
1
5
2
0
```

- 공개 테스트 스크립트와 수동 실행 모두 option 2에서 중단됐다.
- `clang --analyze`도 `Q4_C_SQ.c:150`에서 `The left operand of '==' is a garbage value`를 보고했다.

영향:

- 공개 PDF 예제조차 완료하지 못한다.
- 결과가 "가끔 틀림"이 아니라 런타임 중단이라서 blocking bug다.

제안:

- `reverse()` 시작 직후 `s.ll.head = NULL; s.ll.tail = NULL; s.ll.size = 0;`로 명시적으로 초기화해야 한다.
- 가능하면 `Stack s = {0};` 같은 초기화 방식이 더 단순하다.

### 2. [Medium] `dequeue()`와 `peek()`는 빈 자료구조에서 `head`를 바로 역참조한다

위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:145-146`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:159-163`

왜 문제인가:

- `peek()`는 빈 stack 검사 없이 `((s->ll).head)->item`을 읽는다.
- `dequeue()`도 빈 queue 검사 없이 `q->ll.head->item`을 읽는다.
- 현재 `reverse()` 흐름에서는 loop 조건이 있어서 운 좋게 피해 갈 수 있지만, helper 함수 자체는 empty input에서 즉시 NULL dereference가 난다.
- 같은 파일의 `pop()`은 빈 stack일 때 `INT_MIN`을 반환하므로, 스택/큐 API끼리도 방어 수준이 일관되지 않다.

영향:

- 현재 메뉴 흐름에선 당장 드러나지 않더라도, 함수 재사용이나 별도 테스트 하니스에서 빈 자료구조를 넣으면 크래시한다.
- 특히 `peek()`는 호출 전 precondition이 코드에 드러나지 않아 실수하기 쉽다.

제안:

- `isEmptyStack()/isEmptyQueue()` 검사 후 실패 코드를 반환하거나, 성공 여부를 별도 반환하는 인터페이스로 바꾸는 편이 안전하다.
- 최소한 주석으로 precondition을 명확히 해 두는 것이 좋다.

### 3. [Low] `insertNode()`의 인덱스 상한 검사가 1 크게 열려 있고, 빈 리스트에서는 잘못된 인덱스를 정상 삽입으로 받아들인다

위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:217-227`

현재 코드:

```c
if (ll == NULL || index < 0 || index > ll->size + 1)
    return -1;

if (ll->head == NULL || index == 0) {
    ...
}
```

왜 문제인가:

- 일반적인 삽입 유효 범위는 `0 ~ ll->size`다.
- 그런데 현재 조건은 `index == ll->size + 1`도 통과시킨다.
- 더 나쁜 점은 리스트가 비어 있으면 `ll->head == NULL` 분기 때문에 `index == 1` 같은 잘못된 위치도 그냥 head 삽입으로 성공해 버린다.

예:

- `ll->size == 0`일 때 `insertNode(ll, 1, 42)`는 실패가 아니라 첫 노드 삽입으로 처리된다.

영향:

- 현재 Q4의 `enqueue()`와 `push()`는 안전한 인덱스만 넘겨서 당장 오답으로 이어지지는 않는다.
- 하지만 helper contract가 느슨해 caller bug를 숨기고, 재사용 시 디버깅을 어렵게 만든다.

제안:

- 상한 검사를 `index > ll->size`로 바꾸고, empty-list 분기도 `index == 0`인 경우에만 허용하는 편이 맞다.

### 4. [Low] `LinkedList.tail` 메타데이터가 전혀 유지되지 않아 리스트 상태가 일관되지 않다

위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:221-227`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:233-239`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:255-275`
- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:281-293`

왜 문제인가:

- `LinkedList` 구조체는 `tail`을 갖고 있고, `main()`도 `q.ll.tail = NULL`로 초기화한다.
- 하지만 `insertNode()`, `removeNode()`, `removeAllItems()` 어디에서도 `tail`을 갱신하지 않는다.
- 그 결과 첫 삽입 직후부터 `tail`은 틀린 값을 가리키고, 전체 삭제 후에는 dangling pointer가 남을 수도 있다.

현재 영향:

- 이 파일은 실제 큐 연산을 `tail` 없이 구현해서 지금 당장 그 필드가 읽히지는 않는다.
- 다만 자료구조 정의상 유지되어야 할 불변식이 깨져 있어서, 나중에 tail 기반 최적화나 다른 helper를 추가하면 즉시 문제로 번질 수 있다.

제안:

- 빈 리스트에 첫 삽입하면 `head`와 `tail`을 모두 새 노드로 설정하고,
- 마지막 노드 제거와 전체 삭제에서는 `tail = NULL`을 보장하고,
- 끝 삽입과 끝 삭제 시에는 새 tail을 정확히 반영하는 편이 좋다.

### 5. [Low] 컴파일 경고가 1개 남아 있다

위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:62`

관찰 결과:

- `int main()` 때문에 strict prototype 경고가 발생한다.

제안:

- `int main(void)`로 바꾸면 된다.

## `reverse()` 구현 자체에 대한 판정

검토 대상 위치:

- `Data-Structures/Stack_and_Queue/Q4_C_SQ.c:113-127`

알고리즘 방향 자체는 맞다.

- queue에서 하나씩 `dequeue()`
- stack에 `push()`
- stack에서 다시 `pop()`
- queue에 `enqueue()`

이렇게 하면 FIFO 순서가 정확히 뒤집힌다. 즉 아이디어는 정석이다.

문제는 구현 안정성이다.

- 현재는 보조 stack 초기화 누락 때문에 알고리즘이 실행되기 전에 구조체 상태가 이미 깨진다.
- 따라서 이 함수는 "접근 방식은 정답인데 구현은 현재 오답"에 가깝다.

즉, Q4의 핵심 로직은 거의 맞는데 초기화 3줄이 빠져 있어서 전체 제출물 기준으로는 통과할 수 없는 상태다.

## 권장 테스트

현재 버그를 수정한 뒤에는 아래 케이스를 자동화 테스트로 남기는 것이 좋다.

- 빈 queue에서 `reverse()` 호출
  - 기대 결과: `Empty`, 크래시 없음
- 원소 1개 queue
  - 입력과 출력이 동일해야 함
- 원소 여러 개 queue
  - `1 2 3 4 5` -> `5 4 3 2 1`
- `reverse()`를 두 번 연속 호출
  - 원래 순서로 복원되어야 함
- 빈 queue에서 `peek()`와 `dequeue()`, 빈 stack에서 `peek()` 호출
  - 현재 API 계약을 유지할지, 안전하게 바꿀지 먼저 정한 뒤 그 정책대로 테스트를 두는 편이 좋다

## 최종 판정

현재 `Q4_C_SQ.c`는 `reverse()` 알고리즘 선택은 적절하지만, 구현상 가장 중요한 초기화가 빠져 있어 공개 샘플 케이스에서도 런타임 중단이 발생한다. 가장 먼저 `reverse()`의 보조 stack 초기화를 고치고, 그 다음 helper 함수의 empty-check와 `insertNode()` 계약을 정리해야 이 파일을 안정적인 정답으로 볼 수 있다.
