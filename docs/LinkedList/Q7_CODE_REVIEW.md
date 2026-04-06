# Q7 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Linked_List/Q7_A_LL.c`

참조 문서:

- `docs/GCC_DATA_STRUCTURES_STUDY_GUIDE.md`
  - Q7 `RecursiveReverse` 항목

이번 리뷰에서 사용한 검증:

- `bash Data-Structures/Linked_List/run_q7_a_ll_test.sh`
  - 현재 결과: PDF 샘플 케이스 1 / 1 통과
- 수동 실행
  - `1 -> reverse`
  - `1 2 -> reverse`
  - `10 20 30 40 -> reverse`
- sanitizer 빌드 후 수동 실행
  - `gcc -std=c11 -Wall -Wextra -Wpedantic -fsanitize=address,undefined -g -O0 Data-Structures/Linked_List/Q7_A_LL.c -o /tmp/q7_a_ll_asan`
  - 비어 있지 않은 리스트 역전 케이스에서는 ASan/UBSan 이상 없음

리뷰 요청에서 제외한 범위:

- 빈 입력, 잘못된 입력 등 경계 조건의 완전성 검증

---

## 발견 사항

### 1. [Low] `insertNode()`의 인덱스 상한 검사가 실제 계약보다 1 크게 열려 있다

위치:

- `Data-Structures/Linked_List/Q7_A_LL.c:151`

현재 코드:

```c
if (ll == NULL || index < 0 || index > ll->size + 1)
    return -1;
```

왜 아쉬운가:

- 일반적인 단일 연결 리스트 삽입에서 유효 인덱스는 `0 ~ ll->size`다
- 그런데 현재 조건은 `index == ll->size + 1`도 일단 통과시킨다
- 이후 `findNode(ll, index - 1)`가 실패하면서 결국 `-1`을 반환하므로 결과적으로 삽입은 되지 않지만
- 함수 입구의 계약 검사가 헐거워서 코드 읽는 사람 입장에서는 “여기서 허용하는 건가?”라는 혼선을 만든다

현재 영향:

- `main()`에서는 항상 `insertNode(&ll, ll.size, i)`만 호출하므로 실제 동작에는 영향이 없다
- 즉, 현재 Q7의 핵심 요구사항인 재귀 역전의 정합성을 깨는 문제는 아니다

리뷰 판단:

- correctness bug라기보다는 helper 함수 품질 이슈에 가깝다

### 2. [Low] 삽입 성공 여부를 저장만 하고 확인하지 않아 컴파일 경고가 남고, 실패 경로도 사실상 무시된다

위치:

- `Data-Structures/Linked_List/Q7_A_LL.c:41`
- `Data-Structures/Linked_List/Q7_A_LL.c:44`
- `Data-Structures/Linked_List/Q7_A_LL.c:65`

관찰 결과:

- `main()`은 `int main()`으로 선언되어 `-Wstrict-prototypes` 경고가 난다
- `j = insertNode(...)`의 반환값을 저장하지만 사용하지 않아 `-Wunused-but-set-variable` 경고가 난다

왜 아쉬운가:

- 현재 코드의 실행 경로에서는 삽입이 정상적으로 되므로 큰 문제는 드러나지 않는다
- 하지만 실패 시 `j`를 확인하지 않기 때문에, 함수가 `-1`을 반환해도 사용자에게는 그냥 “현재 리스트”를 출력하고 넘어가게 된다
- 즉, 에러 경로가 설계상 존재하지만 호출부가 그 계약을 활용하지 않는다

현재 영향:

- 정상적인 실습 입력에서는 거의 드러나지 않는다
- 다만 “경고 없이 깔끔하게 컴파일되는 코드”라는 품질 기준에서는 아쉽다

리뷰 판단:

- 핵심 로직 오답은 아니지만 제출 코드 완성도는 조금 떨어뜨린다

---

## 핵심 로직 판정

결론부터 말하면, **비어 있지 않은 연결 리스트를 재귀적으로 뒤집는 핵심 로직 자체는 정상적으로 동작한다.**

이번 리뷰에서 직접 확인한 사실:

- PDF 샘플 세션은 자동화 테스트를 통과했다
- 원소가 1개인 리스트는 그대로 유지된다
- 원소가 2개인 리스트는 정확히 순서가 뒤집힌다
- 원소가 4개, 5개인 리스트도 기대한 역순으로 출력된다
- sanitizer 실행에서도 비어 있지 않은 케이스에서는 use-after-free, double free, cycle로 인한 비정상 접근이 관찰되지 않았다

즉, 이번 요청 범위인 “코어 로직이 맞는지” 기준으로 보면 `RecursiveReverse()`는 합격으로 봐도 된다.

---

## `RecursiveReverse()` 상세 분석

대상 코드:

```c
void RecursiveReverse(ListNode **ptrHead)
{
    ListNode* cur = *ptrHead;
    ListNode* next = cur->next;
    if (next == NULL) {
        return;
    }
    *ptrHead = next;
    RecursiveReverse(ptrHead);
    next->next = cur;
    cur->next = NULL;
}
```

### 1. 이 함수가 잡고 있는 핵심 아이디어

이 구현은 “현재 head를 한 칸씩 앞으로 민 다음, 재귀가 끝나고 돌아오면서 링크를 뒤집는 방식”이다.

많이 보는 정석 구현은 보통:

- `rest = head->next`
- `RecursiveReverse(&rest)` 또는 `RecursiveReverse(&(head->next))`
- 복귀하면서 `head->next->next = head`
- `head->next = NULL`

처럼 보이는데, 지금 코드는 그걸 조금 다른 방식으로 풀었다.

현재 구현의 핵심은 다음 두 줄이다:

```c
*ptrHead = next;
RecursiveReverse(ptrHead);
```

이 두 줄이 의미하는 바는:

- 호출자가 들고 있는 `head` 자체를 원래의 두 번째 노드로 한 칸 전진시킨다
- 그 상태로 다시 재귀 호출한다
- 결국 가장 깊은 호출에 도달했을 때 `*ptrHead`는 원래 리스트의 마지막 노드를 가리키게 된다

즉, 이 구현은 **재귀를 타고 내려가면서 `head`를 tail까지 밀어 놓고**, **올라오면서 링크를 뒤집는 구조**다.

### 2. base case는 왜 맞는가

```c
if (next == NULL) {
    return;
}
```

여기서 `next == NULL`이라는 뜻은:

- 현재 `cur`가 마지막 노드라는 뜻이다

마지막 노드는 뒤집고 나면 새 head가 되어야 하므로, 이 시점에서는 더 할 일이 없다.

중요한 점은:

- 바로 직전에 상위 호출이 `*ptrHead = next;`를 수행해 두었기 때문에
- 이 base case에 도달한 순간 `*ptrHead`는 이미 “원래 tail”을 가리키고 있다

그래서 이 함수는 base case에서 굳이 head를 다시 세팅하지 않아도 된다.

### 3. 복귀 단계에서 왜 올바르게 뒤집히는가

재귀가 끝나고 올라오면 이 두 줄이 실행된다:

```c
next->next = cur;
cur->next = NULL;
```

의미는 다음과 같다:

- 원래 `cur -> next`였던 링크를 반대로 만들어서 `next -> cur`로 바꾼다
- 그리고 `cur`가 아직 예전 방향을 붙잡고 있지 않도록 `cur->next = NULL`로 끊는다

이 두 번째 줄이 특히 중요하다.

이 줄이 없으면:

- 예전의 forward link가 남아
- `1 -> 2`, `2 -> 1` 같은 cycle이 생길 수 있다

현재 구현은 복귀 단계마다 `cur->next = NULL`을 해 주기 때문에, 이미 뒤집힌 suffix 뒤에 현재 노드를 안전하게 붙이고 이전 방향은 끊는다.

### 4. 실제 예제로 따라가 보기: `1 -> 2 -> 3 -> 4`

처음 상태:

- `head = 1`

첫 번째 호출:

- `cur = 1`
- `next = 2`
- `*ptrHead = 2`
- 재귀 호출

두 번째 호출:

- `cur = 2`
- `next = 3`
- `*ptrHead = 3`
- 재귀 호출

세 번째 호출:

- `cur = 3`
- `next = 4`
- `*ptrHead = 4`
- 재귀 호출

네 번째 호출:

- `cur = 4`
- `next = NULL`
- base case이므로 return

이제 복귀한다.

세 번째 호출로 복귀:

- `next`는 4를 가리키고 있다
- `next->next = cur` 실행
- 즉 `4->next = 3`
- `cur->next = NULL`
- 즉 `3->next = NULL`

현재 구조:

- `4 -> 3 -> NULL`

두 번째 호출로 복귀:

- 이 호출의 `next`는 3
- `3->next = 2`
- `2->next = NULL`

현재 구조:

- `4 -> 3 -> 2 -> NULL`

첫 번째 호출로 복귀:

- 이 호출의 `next`는 2
- `2->next = 1`
- `1->next = NULL`

최종 구조:

- `4 -> 3 -> 2 -> 1 -> NULL`

그리고 `head`는 이미 재귀를 타고 내려가는 동안 4를 가리키게 되었으므로, 새 head도 정확하다.

### 5. 이 구현에서 특히 잘된 점

#### A. 새 노드를 만들지 않는다

- reverse를 위해 추가 `malloc()`을 하지 않는다
- 기존 노드의 포인터만 재배치한다
- linked list reverse 문제의 의도에 잘 맞다

#### B. `size` 메타데이터를 건드리지 않는다

- reverse는 노드 수를 바꾸는 연산이 아니므로 `size`는 그대로여야 한다
- 현재 구현은 포인터만 바꾸므로 이 점에서 자연스럽게 맞다

#### C. tail 정리가 정확하다

- 복귀할 때마다 `cur->next = NULL`을 수행한다
- 마지막에 원래 head가 새 tail이 되며 `NULL`로 깔끔하게 끝난다

### 6. 이 구현의 약점 또는 읽기 어려운 부분

#### A. `head`를 재귀 중간에 직접 움직이는 방식이라 직관성이 낮다

- 동작은 맞지만, 처음 읽는 사람 입장에서는 꽤 헷갈린다
- 특히 “왜 base case에서 head를 안 바꾸는데도 마지막 노드가 새 head가 되지?”가 바로 보이지 않는다
- 그래서 유지보수성은 정석 패턴보다 다소 떨어진다

#### B. 널 가드가 없다

- 이번 리뷰 요청에서는 빈 입력 검증을 제외했지만
- 함수 자체만 놓고 보면 `cur == NULL` 검사 없이 `cur->next`를 바로 읽는다
- 즉, 이 함수는 “반드시 non-empty list에서만 호출된다”는 전제에 기대고 있다

이건 현재 요청 범위의 핵심 로직 오답과는 다르지만, 함수의 견고함 측면에서는 약점이다.

---

## 복잡도 평가

- 시간 복잡도: `O(n)`
  - 각 노드를 한 번씩만 방문한다
- 추가 힙 메모리: `O(1)`
  - 새 노드를 만들지 않는다
- 재귀 호출 스택: `O(n)`
  - 노드 수만큼 호출 프레임이 쌓인다

일반적인 재귀 reverse 구현과 같은 수준이다.

---

## 품질 총평

좋은 점:

- 핵심 요구사항인 재귀 역전은 맞게 구현했다
- 포인터 재연결만으로 reverse를 처리했다
- 비어 있지 않은 입력에서는 결과가 안정적으로 나온다

아쉬운 점:

- helper 함수 경계 조건이 약간 느슨하다
- 컴파일 경고가 남아 있다
- 구현이 맞기는 하지만 읽는 난이도가 높다

즉, **정답성은 괜찮고, 코드 완성도는 “제출 가능하지만 조금 더 다듬으면 훨씬 좋아지는 상태”**에 가깝다.

---

## 요청 범위 밖이지만 남겨둘 메모

이번 리뷰 요청에서는 빈 입력 검증을 본론에서 제외했지만, 참고용으로는 남겨둘 가치가 있다.

현재 `RecursiveReverse()`는 빈 리스트에서 호출되면:

- `cur = *ptrHead`에서 `cur == NULL`
- 바로 다음 줄 `cur->next`에서 널 포인터 역참조가 발생한다

즉, 함수 단독 안정성까지 보강하려면 가장 먼저 `if (ptrHead == NULL || *ptrHead == NULL) return;` 형태의 가드가 필요하다.

이건 이번 요청의 “코어 로직이 맞는가” 판정을 뒤집지는 않지만, 나중에 견고성 보강을 할 때 가장 먼저 손볼 부분이다.

---

## 최종 판정

- PDF 샘플 동작: 통과
- 비어 있지 않은 일반 입력에 대한 재귀 역전: 정상
- 메모리 재연결 안정성: 정상
- 코드 품질: 낮은 심각도의 정리 포인트 존재

최종 결론:

- **이번 요청 범위 기준으로는 `RecursiveReverse()`의 코어 로직은 올바르게 동작한다**
- **다만 helper 경계 조건과 컴파일 경고는 정리해 두는 편이 좋다**
