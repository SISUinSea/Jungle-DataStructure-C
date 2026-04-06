# Q1 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c`

참조 명세:

- `Data-Structures/Stack_and_Queue/Stack and Queues Questions.pdf`
  - `(createQueueFromLinkedList)` 설명과 샘플 세션

이번 리뷰에서 사용한 검증:

- `bash Data-Structures/Stack_and_Queue/run_q1_c_sq_test.sh`
  - 현재 결과: PDF 샘플 케이스 1 / 1 통과
- `gcc -std=c11 -Wall -Wextra -Wpedantic Data-Structures/Stack_and_Queue/Q1_C_SQ.c`
  - 현재 결과: 경고 2개
  - `int main()`의 prototype 경고
  - `removeOddValues(Queue *q)`의 unused parameter 경고
- `gcc -std=c11 -Wall -Wextra -Wpedantic -fsanitize=address,undefined -g -O0 Data-Structures/Stack_and_Queue/Q1_C_SQ.c`
  - `1 2 3 4 5 -> create queue -> quit` 흐름에서 ASan/UBSan 이상 없음

이번 리뷰의 초점:

- `createQueueFromLinkedList()`가 명세대로 구현되었는지
- 이전에 문제였던 double free 가능성이 남아 있는지
- Q1 파일 전체 기준으로 남아 있는 눈에 띄는 리스크가 있는지

---

## 발견 사항

### 1. [Medium] `removeOddValues()`가 비어 있어서 메뉴 3의 실제 동작이 명세와 다르다

위치:

- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:93-98`
- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:129-132`

왜 문제인가:

- 메뉴 설명은 option 3이 "Remove odd numbers from the queue"라고 안내한다
- 그런데 `removeOddValues()` 본문이 비어 있어서 큐가 전혀 바뀌지 않는다
- 즉, 사용자는 "홀수 제거"를 기대하지만 실제로는 그대로 출력된다

현재 영향:

- `createQueueFromLinkedList()` 자체의 정합성을 깨지는 않는다
- 하지만 Q1 프로그램 전체 기준으로 보면 아직 미완성 상태다

리뷰 판단:

- 이 파일을 Q1 전체 제출물로 본다면, 남아 있는 가장 큰 기능 이슈다

### 2. [Low] `insertNode()`의 인덱스 상한 검사가 실제 계약보다 1 크게 열려 있다

위치:

- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:227`

현재 코드:

```c
if (ll == NULL || index < 0 || index > ll->size + 1)
    return -1;
```

왜 아쉬운가:

- 일반적인 연결 리스트 삽입에서 유효 인덱스는 `0 ~ ll->size`다
- 그런데 현재 조건은 `index == ll->size + 1`도 일단 통과시킨다
- 이후에는 `findNode()`가 실패하면서 결국 삽입이 되지 않지만, 함수 입구에서 허용 범위를 느슨하게 열어 둔 셈이다

현재 영향:

- 현재 Q1 코드 경로에서는 `enqueue()`가 항상 `q->ll.size` 위치에만 삽입하므로 실제 오동작으로 이어지지 않는다
- 다만 helper 함수 품질과 가독성 측면에서는 분명히 아쉽다

리뷰 판단:

- correctness bug라기보다는 계약 표현이 덜 정확한 helper 품질 이슈에 가깝다

### 3. [Low] 현재 파일은 경고 없이 깔끔하게 컴파일되지는 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:51`
- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:129`

관찰 결과:

- `int main()` 때문에 prototype 경고가 난다
- `removeOddValues(Queue *q)`는 아직 파라미터를 사용하지 않아 unused parameter 경고가 난다

왜 언급할 가치가 있는가:

- 지금 당장 프로그램을 깨뜨리는 오류는 아니다
- 하지만 실습 제출 코드나 복습용 코드 기준에서는 "경고 없이 빌드되는 상태"가 유지보수와 디버깅에 훨씬 유리하다

현재 영향:

- 핵심 기능 오답은 아니다
- 다만 파일 완성도는 조금 떨어진다

---

## `createQueueFromLinkedList()` 판정

검토 대상 위치:

- `Data-Structures/Stack_and_Queue/Q1_C_SQ.c:117-127`

결론부터 말하면, **현재 `createQueueFromLinkedList()` 구현 자체는 명세에 맞고, 이전 double free 원인도 제거되어 있다.**

그 이유는 다음과 같다:

- 먼저 `removeAllItems(&(q->ll));`로 기존 큐를 비운다
- 그 다음 `ll->head`부터 끝까지 순회한다
- 각 노드의 `item`만 `enqueue(q, cur->item)`로 새 큐 노드에 복사한다
- 따라서 연결 리스트와 큐가 같은 노드를 공유하지 않는다

이 구현이 중요한 이유:

- 이전의 얕은 복사 방식처럼 `head` 포인터를 공유하지 않으므로
- 프로그램 종료 시 `removeAllItemsFromQueue(&q)`와 `removeAllItems(&ll)`가 같은 노드를 중복 해제하지 않는다

이번 리뷰에서 직접 확인한 사실:

- PDF 샘플 케이스는 통과했다
- `1 2 3 4 5`를 만든 뒤 queue를 생성하고 종료하는 흐름에서 sanitizer 경고가 나오지 않았다
- 메뉴 2를 기준으로 보면, 현재 구현은 명세의 "큐를 먼저 비우고, 연결 리스트 원소를 순서대로 enqueue" 요구를 만족한다

즉, 이번 요청의 핵심 질문이 "`createQueueFromLinkedList()`가 지금 맞느냐"라면 답은 **맞다** 쪽이다.

---

## 열어 둔 가정

- 현재 평가는 `main()`이 항상 유효한 `LinkedList *`와 `Queue *`를 전달한다는 전제 위에서 했다
- 과제 구조상 이 전제는 자연스럽고, 이번 리뷰에서도 그 범위를 기준으로 판단했다

---

## 최종 판정

- `createQueueFromLinkedList()` 자체: **명세 충족**
- 이전 double free 이슈: **현재 구현 기준으로 재현되지 않음**
- 파일 전체 기준: `removeOddValues()` 미구현으로 인해 **Q1 전체는 아직 완료 상태가 아님**

