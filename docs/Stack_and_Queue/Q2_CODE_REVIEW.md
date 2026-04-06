# Q2 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c`

참조 명세:

- `Data-Structures/Stack_and_Queue/Stack and Queues Questions.pdf`
  - `(createStackFromLinkedList)`와 `removeEvenValues` 문제

이번 리뷰에서 사용한 검증:

- `bash Data-Structures/Stack_and_Queue/run_q2_c_sq_test.sh`
  - 현재 결과: PDF 샘플 케이스 1 / 1 통과
- `gcc -std=c11 -Wall -Wextra -Wpedantic Data-Structures/Stack_and_Queue/Q2_C_SQ.c`
  - 현재 결과: 경고 2개
  - `int main()`의 prototype 경고
  - `removeEvenValues(Stack *s)`의 unused parameter 경고
- 수동 실행
  - `1 3 5 6 7 -> create stack`
  - 결과: `7 6 5 3 1`
- 수동 실행
  - `1 3 5 6 7 -> create stack -> create stack`
  - 결과: `7 6 5 3 1 7 6 5 3 1`
- `gcc -std=c11 -Wall -Wextra -Wpedantic -fsanitize=address,undefined -g -O0 Data-Structures/Stack_and_Queue/Q2_C_SQ.c`
  - 샘플 흐름과 반복 생성 흐름에서 ASan/UBSan 이상 없음

이번 리뷰의 초점:

- `createStackFromLinkedList()`가 명세대로 동작하는지
- 스택을 다시 생성할 때 기존 데이터를 제대로 비우는지
- Q2 파일 전체 기준으로 남는 기능 이슈가 있는지

---

## 발견 사항

### 1. [High] `createStackFromLinkedList()`가 기존 스택을 비우지 않아 명세와 다른 결과를 만든다

위치:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:114-122`

현재 코드:

```c
void createStackFromLinkedList(LinkedList *ll, Stack *s)
{
    ListNode * cur = ll->head;
    while (cur != NULL) {
        push(s, cur->item);

        cur = cur->next;
    }
}
```

왜 문제인가:

- 이 문제 계열의 create 함수는 기존 자료구조가 비어 있지 않으면 먼저 비우고 다시 만들어야 한다
- 그런데 현재 구현은 기존 스택을 비우지 않고 새 원소를 계속 `push()`만 한다
- 그래서 메뉴 2를 두 번 호출하면 스택이 새로 생성되는 것이 아니라, 기존 스택 위에 한 번 더 쌓인다

재현:

- 연결 리스트: `1 3 5 6 7`
- 첫 번째 create 결과: `7 6 5 3 1`
- 두 번째 create 결과: `7 6 5 3 1 7 6 5 3 1`

왜 명세 위반인가:

- 기대 동작은 두 번째 create 이후에도 동일하게 `7 6 5 3 1`이어야 한다
- 현재 구현은 같은 입력에 대해 호출 횟수에 따라 결과가 달라진다

리뷰 판단:

- 샘플 1회 실행은 통과하지만, 명세의 "재생성" 의미를 기준으로 보면 현재 구현은 불완전하다

### 2. [Medium] `removeEvenValues()`가 비어 있어서 Q2 전체 기능은 아직 완성되지 않았다

위치:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:90-95`
- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:124-127`

왜 문제인가:

- 메뉴 3은 "Remove even numbers from the stack"를 수행해야 한다
- 하지만 함수 본문이 비어 있어서, 사용자가 option 3을 골라도 스택 내용이 바뀌지 않는다

현재 영향:

- `createStackFromLinkedList()`만 따로 보면 샘플 방향은 맞다
- 하지만 Q2 파일 전체를 제출물로 본다면 아직 미완성이다

리뷰 판단:

- 전체 문제 완성도 기준에서는 반드시 남겨야 하는 기능 이슈다

### 3. [Low] `insertNode()`의 인덱스 상한 검사가 실제 계약보다 1 크게 열려 있다

위치:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:229`

현재 코드:

```c
if (ll == NULL || index < 0 || index > ll->size + 1)
    return -1;
```

왜 아쉬운가:

- 일반적인 삽입 유효 범위는 `0 ~ ll->size`다
- 현재 조건은 `index == ll->size + 1`도 함수 입구에서 통과시킨다
- 이후에는 `findNode()`가 실패해 삽입이 되지 않지만, 계약 표현이 느슨하다

현재 영향:

- 이번 Q2의 `push()`는 항상 `0`에 삽입하므로 실제 오동작으로 이어지지는 않는다
- 다만 helper 함수 품질과 읽기 명확성 측면에서는 좋지 않다

### 4. [Low] 파일은 경고 없이 깔끔하게 컴파일되지는 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:51`
- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:124`

관찰 결과:

- `int main()` 때문에 prototype 경고가 난다
- `removeEvenValues(Stack *s)`는 아직 파라미터를 사용하지 않아 unused parameter 경고가 난다

현재 영향:

- 즉시 오동작을 만드는 문제는 아니다
- 하지만 디버깅과 제출 품질 관점에서는 정리할 가치가 있다

---

## `createStackFromLinkedList()` 판정

검토 대상 위치:

- `Data-Structures/Stack_and_Queue/Q2_C_SQ.c:114-122`

좋은 점부터 말하면, **현재 구현은 비어 있는 스택에 대해 한 번만 호출하는 경우에는 샘플 기대 방향과 맞게 동작한다.**

직접 확인한 사실:

- 연결 리스트가 `1 3 5 6 7`일 때
- `push()`가 head 삽입이므로
- 결과 스택이 `7 6 5 3 1`이 된다
- PDF 샘플 테스트도 이 기준에서는 통과했다

하지만 명세 충족 여부를 따질 때는 여기서 끝나지 않는다.

현재 구현의 핵심 한계:

- 생성 전에 기존 스택을 비우지 않는다
- 따라서 "기존 스택을 새로 만든다"가 아니라 "기존 스택 위에 같은 내용을 다시 쌓는다"가 된다

즉, `createStackFromLinkedList()`는 **샘플 단일 실행은 맞지만, 명세 전체 기준으로는 아직 완전히 맞다고 보긴 어렵다.**

---

## 열어 둔 가정

- 이번 평가는 `main()`이 유효한 `LinkedList *`와 `Stack *`를 전달한다는 전제 위에서 했다
- 과제 구조상 이 전제는 자연스럽고, 리뷰도 그 범위를 기준으로 했다

---

## 최종 판정

- `createStackFromLinkedList()`의 샘플 1회 실행 결과: **맞음**
- `createStackFromLinkedList()`의 재생성 동작: **명세 위반 가능성 높음**
- Q2 파일 전체 기준: `removeEvenValues()` 미구현으로 인해 **아직 완료 상태가 아님**

