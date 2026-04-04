# Q5 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Linked_List/Q5_A_LL.c`

참조 명세:

- `Data-Structures/Linked_List/Linked Lists Questions.pdf`
  - Q5 명세와 샘플 세션은 4-5페이지에 있음

리뷰 중 사용한 검증:

- `./scripts/run_case.sh Q5_A_LL`
  - 현재 결과: PDF 샘플 케이스 1 / 1 통과
- 추가 임시 하니스
  - 홀수 길이 메타데이터 검증: `front.size=2 actual=3`, `back.size=2 actual=2`
  - 짝수 길이 분할 검증: `front: 2 3 5`, `back: 6`, `front.size=2 back.size=2`
  - 빈 리스트 분할 검증: `EXIT:139`

## 발견 사항

### 1. [High] 짝수 길이 리스트에서 front/back 분할 위치가 잘못된다

위치:

- `Data-Structures/Linked_List/Q5_A_LL.c:106-116`

명세가 요구하는 것:

- 연결 리스트를 front half와 back half로 나눠야 한다
- 원소 수가 홀수면 extra element는 front list로 가야 한다
- 따라서 짝수 길이 리스트는 정확히 반반으로 갈라져야 한다

현재 코드가 하는 일:

- `ll1_size`를 아래와 같이 계산한다
  - `int ll1_size = (int) ((ll->size / 2) + 0.5);`
- 그 뒤 `findNode(ll, ll1_size)`를 front list의 tail처럼 사용한다

문제가 되는 이유:

- `ll->size / 2`는 정수 나눗셈이므로 이미 소수점이 버려진다
- 그 상태에서 `+ 0.5`를 해도 홀수 길이 올림 계산이 되지 않는다
- 게다가 `findNode(ll, ll1_size)`는 `ll1_size`번째 노드 자체를 가리키므로, 실제 split 지점도 한 칸 뒤로 밀린다

재현 근거:

- 리스트 `2 3 5 6`에 대해 하니스로 확인한 결과
  - 기대: front = `2 3`, back = `5 6`
  - 실제: front = `2 3 5`, back = `6`

영향:

- PDF에 있는 홀수 길이 샘플 하나만 보면 통과할 수 있지만
- 일반적인 짝수 길이 입력에서는 명세와 다른 결과를 만든다

리뷰 판단:

- 이 문제 하나만으로도 `frontBackSplitLinkedList()`는 일반 케이스에서 명세를 충족하지 못한다

### 2. [High] 빈 리스트를 분할하면 널 포인터 역참조로 크래시한다

위치:

- `Data-Structures/Linked_List/Q5_A_LL.c:114-116`

문제가 되는 코드 흐름:

- 빈 리스트이면 `ll->size == 0`
- `findNode(ll, ll1_size)`는 `NULL`을 반환한다
- 그런데 바로 다음 줄에서 `ll1_tail->next`를 읽는다

재현 근거:

- 빈 리스트에 대해 `frontBackSplitLinkedList()`만 호출하는 하니스 실행 결과 `EXIT:139`

영향:

- 프로그램 흐름상 사용자가 아무 값도 넣지 않은 채 바로 split을 선택할 수 있다
- 즉, 현재 `main()`에서 실제로 도달 가능한 크래시다

리뷰 판단:

- 빈 입력 경계 조건을 처리하지 못하는 명확한 correctness bug다

### 3. [Medium] 홀수 길이 샘플은 출력이 맞아 보여도 `size` 메타데이터가 틀리다

위치:

- `Data-Structures/Linked_List/Q5_A_LL.c:106-110`

문제가 되는 이유:

- 홀수 길이 5에 대해 front list는 3개, back list는 2개가 되어야 한다
- 하지만 현재 코드의 `ll1_size` 계산은 2가 된다
- 출력이 맞는 이유는 split 지점이 우연히 한 칸 뒤로 가면서 체인 자체는 `3 + 2`로 갈리기 때문이다
- 즉, 노드 체인과 `size` 메타데이터가 서로 다른 상태가 된다

재현 근거:

- 샘플 리스트 `2 3 5 6 7`에 대해 하니스로 확인한 결과
  - `front.size=2 actual=3`
  - `back.size=2 actual=2`

영향:

- 현재 출력 함수는 `size`를 보지 않아서 샘플 출력은 맞게 보인다
- 하지만 이후 `findNode`, `insertNode`, `removeNode` 같은 헬퍼를 쓰면 잘못된 동작을 낼 수 있다

리뷰 판단:

- PDF 샘플 통과만으로는 구현이 올바르다고 볼 수 없고
- 내부 자료구조 상태까지 보면 아직 불완전하다

## 명세 부합 여부

확인된 장점:

- PDF에 있는 샘플 세션 하나는 현재 자동화 테스트에서 통과한다
- front/back 분할을 새 노드 복사 없이 포인터 재연결로 처리하려는 방향 자체는 가능하다

확인된 한계:

- 짝수 길이 입력에서 분할 위치가 틀린다
- 빈 리스트 입력에서 크래시한다
- 홀수 길이 입력에서는 출력이 맞아도 `size` 메타데이터가 틀리다

결론:

- **현재 구현은 PDF 샘플 하나는 통과하지만, 문제 명세 전체를 충족한다고 보기 어렵다**

## 블로킹은 아니지만 남는 메모

### A. 메모리 소유권 정리가 불명확하다

위치:

- `Data-Structures/Linked_List/Q5_A_LL.c:83-90`

관찰:

- split 이후 `removeAllItems(&ll)`만 호출한다
- `resultFrontList`, `resultBackList`에 대한 해제 코드는 주석 처리되어 있다

왜 찜찜한지:

- 현재 구현은 원래 노드를 재사용하므로 front/back/ll이 서로 얽힌다
- 그 상태에서 어느 리스트가 어떤 노드를 소유하는지 코드만 보고 바로 명확하지 않다
- 지금은 double free를 피하려고 주석 처리한 흔적에 가깝다

현재 영향:

- 샘플 출력 직후 종료하는 흐름에서는 크게 드러나지 않는다
- 하지만 메모리 관리 설계가 깔끔하게 정리된 상태는 아니다

### B. `main()` 초기 상태가 다소 어색하다

위치:

- `Data-Structures/Linked_List/Q5_A_LL.c:41-42`

관찰:

- `c = 3;`으로 시작한다

의미:

- while 진입 자체를 보장하기 위한 값으로 보이지만
- 문제 메뉴에는 `3`이 없고, 의도가 코드에서 바로 읽히지는 않는다

심각도:

- correctness bug는 아니지만 가독성은 떨어진다

### C. 컴파일 경고는 남아 있다

관찰:

- `main()`이 `int main()`으로 작성되어 있다

심각도:

- 명세 충족 여부를 바꾸지는 않지만 정리할 가치가 있다

## 최종 판정

- PDF 샘플 동작: 통과
- 일반 입력에 대한 correctness: 실패
- 빈 리스트 경계 조건: 실패
- 메타데이터 일관성: 실패
- 판정: **현재 구현은 문제 명세를 완전히 해결하지 못함**
