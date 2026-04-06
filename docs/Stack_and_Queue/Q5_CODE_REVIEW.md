# Q5 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c`

참조 명세:

- `Data-Structures/Stack_and_Queue/Stack and Queues Questions.pdf`
  - Q5 `recursiveReverse` 문제

이번 리뷰에서 사용한 검증:

- `bash Data-Structures/Stack_and_Queue/run_q5_c_sq_test.sh`
  - 결과: 공개 케이스 `pdf_recursive_reverse_queue` 1 / 1 통과
- `gcc -std=c11 -Wall -Wextra -Wpedantic Data-Structures/Stack_and_Queue/Q5_C_SQ.c`
  - 결과: `int main()` strict prototype 경고 1건
- `gcc -std=c11 -Wall -Wextra -Wpedantic -fsanitize=address,undefined -g -O0 Data-Structures/Stack_and_Queue/Q5_C_SQ.c`
  - 입력: `10 20 30 -> reverse`
  - 결과: ASan/UBSan 런타임 오류 재현 없음
- `clang --analyze Data-Structures/Stack_and_Queue/Q5_C_SQ.c`
  - 결과: 진단 없음
- 수동 실행
  - 빈 queue에서 `reverse` 실행
  - `1 2 -> reverse -> insert 3`
  - `-1 5 -> reverse`

이번 리뷰의 초점:

- `recursiveReverse()` 자체가 명세대로 queue를 뒤집는지
- 파일 전체 기준으로 남아 있는 기능 리스크가 있는지
- helper 함수 계약과 경계 조건이 얼마나 견고한지

---

## 발견 사항

### 1. [Medium] 메뉴 2 실행 직후 queue를 비워 버려 역순 결과가 다음 명령까지 유지되지 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:87-92`

문제가 되는 코드:

```c
case 2:
    recursiveReverse(&q);
    printf("The resulting reversed queue is: ");
    printList(&(q.ll));
    removeAllItemsFromQueue(&q);
    removeAllItems(&ll);
    break;
```

왜 문제인가:

- 메뉴 설명만 보면 option 2는 "현재 queue를 뒤집는다"는 동작으로 읽힌다.
- 그런데 출력 직후 `removeAllItemsFromQueue(&q)`를 호출해서 queue를 바로 비운다.
- 그래서 사용자는 방금 뒤집힌 queue를 이어서 조작할 수 없다.

재현:

```text
1
1
1
2
2
1
3
0
```

실제 관찰 결과:

- `1 2`를 넣고 reverse를 실행하면 출력은 `2 1`로 맞다.
- 하지만 그 다음 `3`을 삽입했을 때 queue가 `2 1 3`이 아니라 그냥 `3`이 된다.

영향:

- 현재 공개 테스트는 "역순 출력 한 줄"만 비교하므로 이 문제가 드러나지 않는다.
- 하지만 인터랙티브 프로그램 전체 동작 기준으로 보면 queue 상태를 보존하지 못해 사용 경험과 메뉴 의미가 어긋난다.

리뷰 판단:

- `recursiveReverse()`의 코어 알고리즘 문제는 아니고, 호출부 흐름의 동작 버그에 가깝다.

### 2. [Low] `insertNode()`의 인덱스 검사가 실제 계약보다 느슨해서 빈 리스트에서 잘못된 위치 삽입이 성공한다

위치:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:210-228`

현재 코드:

```c
if (ll == NULL || index < 0 || index > ll->size + 1)
    return -1;

if (ll->head == NULL || index == 0){
    ...
}
```

왜 문제인가:

- 일반적인 단일 연결 리스트 삽입의 유효 인덱스는 `0 ~ ll->size`다.
- 그런데 현재 조건은 `index == ll->size + 1`도 함수 입구에서 통과시킨다.
- 특히 빈 리스트에서는 `ll->head == NULL` 분기가 먼저 실행돼서 `insertNode(ll, 1, value)` 같은 잘못된 호출도 head 삽입으로 성공한다.

예:

- `ll->size == 0`일 때 `insertNode(ll, 1, 42)`가 실패하지 않고 첫 노드 삽입으로 처리된다.

현재 영향:

- Q5의 실제 호출 경로에서는 `enqueue()`가 항상 `q->ll.size` 위치에만 삽입하므로 오동작이 직접 드러나지 않는다.
- 다만 helper 함수 계약이 느슨해서, 이후 다른 문제나 테스트 하니스에서 재사용할 때 caller bug를 숨길 수 있다.

리뷰 판단:

- 현재 Q5 핵심 로직을 깨는 bug는 아니지만, helper 품질 관점에서는 정리해 둘 가치가 있다.

### 3. [Low] `dequeue()`의 빈 queue 반환값 `-1`은 실제 데이터와 구분되지 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:155-163`

현재 코드:

```c
int dequeue(Queue *q) {
    int item;

    if (!isEmptyQueue(q)) {
        item = ((q->ll).head)->item;
        removeNode(&(q->ll), 0);
        return item;
    }
    return -1;
}
```

왜 문제인가:

- 이 프로그램은 음수도 정상 데이터로 입력받는다.
- 실제로 `-1`을 넣은 뒤 reverse를 해도 현재 로직은 잘 동작한다.
- 하지만 helper API 관점에서는 "빈 queue였다"와 "실제로 -1을 꺼냈다"를 반환값만으로 구분할 수 없다.

현재 영향:

- `recursiveReverse()`는 시작 시 `isEmptyQueue()`로 먼저 비었는지 확인하므로 이 sentinel 충돌에 걸리지 않는다.
- 그러나 다른 호출자가 empty-check 없이 `dequeue()` 결과만 믿는 순간 모호한 동작을 만들 수 있다.

리뷰 판단:

- 당장 현재 문제의 정답 여부를 바꾸지는 않지만, API 설계상은 분명히 애매하다.

### 4. [Low] 파일은 경고 없이 깔끔하게 빌드되지 않고, `main()` 안의 보조 리스트 변수도 실질적으로 쓰이지 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:51-65`
- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:91-96`

관찰:

- `int main()` 때문에 `-Wstrict-prototypes` 경고가 발생한다.
- `LinkedList ll;`는 초기화 후 실제 데이터 저장에는 전혀 쓰이지 않고, `removeAllItems(&ll)`를 호출하는 용도로만 남아 있다.

왜 아쉬운가:

- correctness bug는 아니지만, 자료구조 소유권을 읽는 사람 입장에서는 `ll`이 실제 로직에 관여하는 것처럼 보이게 만든다.
- 특히 Q5의 핵심 자료구조는 `Queue q` 하나인데, 비어 있는 별도 리스트를 같이 관리하는 흐름은 코드 이해를 불필요하게 어렵게 한다.

리뷰 판단:

- 제출 코드 완성도와 가독성 측면의 정리성 이슈다.

---

## `recursiveReverse()` 자체 판정

검토 대상 위치:

- `Data-Structures/Stack_and_Queue/Q5_C_SQ.c:110-119`

결론부터 말하면, **`recursiveReverse()` 자체는 현재 명세를 제대로 만족하는 구현으로 보인다.**

현재 함수가 하는 일:

1. queue가 비어 있으면 바로 종료한다.
2. front 원소 하나를 `dequeue()`로 꺼낸다.
3. 나머지 queue를 재귀적으로 뒤집는다.
4. 아까 꺼낸 원소를 `enqueue()`로 맨 뒤에 붙인다.

이 방식이 맞는 이유:

- 원래 맨 앞 원소는 재귀가 모두 끝난 뒤 맨 뒤로 간다.
- 그보다 뒤에 있던 원소들도 같은 방식으로 한 칸씩 뒤로 밀리기 때문에 최종 순서가 정확히 역전된다.

직접 확인한 사실:

- 공개 PDF 케이스 `1 2 3 4 5 -> reverse`는 자동화 테스트를 통과했다.
- 빈 queue에서 호출해도 `Empty`를 출력하고 크래시하지 않았다.
- 단순 다원소 입력 `10 20 30`은 `30 20 10`으로 뒤집혔다.
- 음수 입력 `-1 5`도 `5 -1`로 정확히 뒤집혔다.
- sanitizer 실행에서도 use-after-free, double free, invalid access는 관찰되지 않았다.

즉, 이번 리뷰에서 본 핵심 결론은 다음과 같다.

- **코어 로직은 정답에 가깝다.**
- 다만 **호출부의 상태 관리와 helper 계약이 아직 덜 다듬어져 있다.**

---

## 세부 분석

### 재귀 base case

```c
if (isEmptyQueue(q)) {
    return;
}
```

- 남은 queue가 비었으면 더 뒤집을 원소가 없으므로 종료한다.
- 이 base case 덕분에 빈 queue 입력에서도 안전하다.

### 재귀 전 단계

```c
int item = dequeue(q);
recursiveReverse(q);
```

- 현재 front를 하나 제거한 뒤 더 짧아진 queue를 재귀적으로 뒤집는다.
- 각 재귀 프레임은 "내가 맡은 첫 원소 하나"를 임시로 들고 있는 셈이다.

### 재귀 복귀 단계

```c
enqueue(q, item);
```

- 가장 깊은 호출부터 돌아오면서, 앞에서 꺼냈던 원소를 뒤에 차례대로 붙인다.
- 그 결과 원래 앞쪽 원소일수록 더 나중에 enqueue되어 뒤쪽으로 밀린다.

### 시간 복잡도 메모

- `dequeue()`는 head 삭제라서 사실상 `O(1)`이다.
- 하지만 `enqueue()`는 `insertNode(..., q->ll.size, item)`를 거치고, 내부에서 tail 직전 노드를 찾기 위해 순회한다.
- 그래서 `recursiveReverse()` 전체는 현재 구현 기준으로 `O(n^2)` 시간에 가깝다.
- 과제 규모에서는 큰 문제 아닐 수 있지만, queue 길이가 커지면 비효율이 눈에 띌 수 있다.

---

## 권장 테스트

회귀 방지를 위해 아래 케이스를 자동화 테스트에 추가해 두는 편이 좋다.

- 빈 queue에서 `reverse`
  - 기대 결과: `Empty`
- 원소 1개 queue에서 `reverse`
  - 기대 결과: 입력과 동일
- 음수 포함 queue에서 `reverse`
  - 기대 결과: 값 손실 없이 역순 유지
- `1 2 -> reverse -> insert 3`
  - 현재처럼 queue를 비울지, 상태를 유지할지 정책을 먼저 정하고 그 정책대로 검증
- `reverse`를 두 번 연속 실행
  - 상태를 유지하는 설계라면 원래 순서로 복원되어야 함

---

## 최종 판정

- `recursiveReverse()` 핵심 알고리즘: **정상 동작**
- 공개 샘플 테스트: **통과**
- 메모리 안정성: **현재 확인 범위에서는 문제 없음**
- 파일 전체 기준 남는 이슈:
  - reverse 직후 queue를 비워 버리는 호출부 동작
  - helper 함수 계약의 느슨함
  - 경고와 불필요한 보조 변수

정리하면, **Q5의 핵심 재귀 뒤집기 로직은 맞지만, 파일 전체를 제출 품질 기준으로 보면 주변 코드에 손볼 부분이 남아 있다.**
