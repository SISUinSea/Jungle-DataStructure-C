# Q3 코드 리뷰

## 발견 사항

### 1. [High] `INT_MIN` 값이 정상 데이터여도 empty-stack 오류로 오인된다

위치:

- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:113-119`
- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:139-146`

왜 문제인가:

- `pop()`은 빈 스택일 때 `INT_MIN`을 반환합니다.
- 그런데 `isStackPairwiseConsecutive()`는 `pop()` 결과가 `INT_MIN`이면 무조건 실패로 처리합니다.
- 이 프로그램은 `scanf("%d", &value)`로 일반적인 `int` 입력을 그대로 받기 때문에, `INT_MIN` 자체도 정상 데이터가 될 수 있습니다.

재현:

```text
1
-2147483648
1
-2147483647
2
0
```

관찰 결과:

- 스택 top-to-bottom은 `-2147483647, -2147483648`이므로 pairwise consecutive가 맞습니다.
- 하지만 실제 출력은 `The stack is not pairwise consecutive.` 입니다.

영향:

- 유효한 `int` 입력에서 오답이 발생합니다.
- 공개 테스트가 통과해도 숨은 케이스에서 틀릴 수 있습니다.

제안:

- `pop()`의 오류 신호를 데이터 값과 같은 정수로 표현하지 않는 편이 좋습니다.
- 예를 들어 성공 여부를 별도 반환하거나, 호출 전에 `isEmptyStack()`으로 개수를 관리해 sentinel 의존을 없애는 방식이 안전합니다.

### 2. [High] `a - b` 비교는 극단값 입력에서 signed overflow를 일으킨다

위치:

- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:122-123`

왜 문제인가:

- 현재 구현은 두 수가 연속인지 확인하려고 `int diff = a - b;`를 계산합니다.
- 하지만 `a=2147483647`, `b=-1` 같은 입력에서는 `a - b`가 `int` 범위를 넘어서며, C에서는 이것이 undefined behavior입니다.

재현:

```text
1
-1
1
2147483647
2
0
```

UBSan 관찰 결과:

```text
runtime error: signed integer overflow: 2147483647 - -1 cannot be represented in type 'int'
```

영향:

- 결과가 단순히 "틀릴 수 있음" 수준이 아니라, 컴파일러/옵션에 따라 동작이 달라질 수 있는 UB입니다.

제안:

- 뺄셈 전에 더 넓은 타입으로 승격해서 비교하거나, overflow를 피하는 형태로 연속성 판별식을 바꾸는 편이 좋습니다.

### 3. [Medium] 검사 함수가 스택을 비워 버려 재사용할 수 없게 만든다

위치:

- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:111-129`

왜 문제인가:

- `isStackPairwiseConsecutive()`는 검사 과정에서 `pop()`을 반복 호출하고, 끝난 뒤 원소를 복구하지 않습니다.
- 함수 이름은 boolean predicate처럼 보이는데 실제 동작은 destructive check입니다.

직접 확인:

- 별도 하니스로 `5 4 2 1` 스택을 만든 뒤 함수를 호출했더니 `result=1 size=0`이었고, 이후 출력은 `Empty`였습니다.

영향:

- 현재 `main()`은 검사 직후 `removeAllItems()`를 호출해서 이 부작용이 겉으로 드러나지 않습니다.
- 하지만 함수를 재사용하거나 채점 코드가 "검사 후에도 스택 유지"를 기대하면 바로 계약 불일치가 됩니다.

제안:

- 보조 스택이나 큐를 이용해 검사 후 원래 순서를 복원하는 방식이 더 안전합니다.
- 만약 의도적으로 파괴적 함수라면 이름이나 주석으로 그 계약을 분명히 하는 편이 좋습니다.

### 4. [Low] `insertNode()`는 메모리 할당 실패를 처리하지 않는다

위치:

- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:210-213`
- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:222-225`

왜 문제인가:

- `malloc()` 결과를 바로 역참조합니다.
- 할당이 실패하면 `NULL` 역참조로 크래시가 발생할 수 있습니다.

영향:

- 학습용 과제에서는 흔하지 않지만, helper 함수 품질 관점에서는 분명한 방어 부족입니다.

제안:

- 임시 포인터에 할당한 뒤 `NULL` 여부를 확인하고 실패 시 `-1`을 반환하는 편이 안전합니다.

### 5. [Low] 컴파일 경고가 1개 남아 있다

위치:

- `Data-Structures/Stack_and_Queue/Q3_C_SQ.c:50`

관찰 결과:

- `int main()` 때문에 strict prototype 경고가 발생합니다.

제안:

- `int main(void)`로 바꾸면 경고를 없앨 수 있습니다.

## 검증

- `bash Data-Structures/Stack_and_Queue/run_q3_c_sq_test.sh`
  - 결과: 공개 테스트 3 / 3 통과
- `gcc -Wall -Wextra -pedantic -std=c11 Data-Structures/Stack_and_Queue/Q3_C_SQ.c`
  - 결과: `main()` prototype 경고 1개
- 수동 재현 1
  - `INT_MIN`, `INT_MIN + 1` 입력에서 false negative 확인
- 수동 재현 2
  - UBSan으로 `2147483647`, `-1` 입력 시 signed overflow 확인
- 별도 하니스 확인
  - 함수 호출 후 스택 크기가 `0`이 되어 원소가 보존되지 않음을 확인

## 최종 판단

공개 PDF 예제 기준으로는 통과하지만, 현재 구현을 "안전한 정답"으로 보기는 어렵습니다. 특히 `INT_MIN` sentinel 충돌과 `a - b` overflow는 둘 다 정상적인 `int` 입력만으로 재현되는 correctness 문제라서, 이 두 가지를 가장 먼저 수정해야 합니다.
