# Q2 코드 리뷰

## 범위

검토 대상 파일:

- `Data-Structures/Linked_List/Q2_A_LL.c`

참조 명세:

- `Data-Structures/Linked_List/Linked Lists Questions.pdf`
  - Q2 명세와 샘플 세션은 2-3페이지에 있음

리뷰 중 사용한 검증:

- `./scripts/run_case.sh Q2_A_LL`
  - 현재 결과: PDF 샘플 케이스 2 / 2 통과
- Q2 메타데이터 검증용 임시 하니스 추가 실행
  - merge 후 관찰값: `ll1.size=3 actual=6`, `ll2.size=4 actual=1`

## 발견 사항

### 1. [High] 두 연결 리스트의 `size` 메타데이터를 잘못된 상태로 남긴다

위치:

- `Data-Structures/Linked_List/Q2_A_LL.c:107-124`

명세가 요구하는 것:

- `alternateMergeLinkedList()`는 `ll2`의 노드들을 `ll1`의 교차 위치에 병합해야 한다
- 함수 호출이 끝난 뒤에도 `ll1`, `ll2`는 둘 다 유효한 연결 리스트를 나타내야 한다
- PDF 3페이지의 샘플 출력도 함수 호출 이후 두 리스트의 결과 상태를 의미 있는 값으로 보여준다

현재 코드가 하는 일:

- `next` 포인터만 다시 연결한다
- `ll1->size`는 전혀 갱신하지 않는다
- `ll2->size`도 전혀 갱신하지 않는다

왜 이게 실제 correctness 문제인지:

- 이 프로젝트의 헬퍼 함수들은 `size`를 연결 리스트 상태의 일부로 취급한다
  - `findNode()`는 `index >= ll->size`를 검사한다
  - `insertNode()`, `removeNode()`도 `ll->size`에 의존한다
- merge 이후에는 실제 노드 체인과 메타데이터가 서로 어긋난다
- 즉, 리스트 출력은 맞게 보일 수 있지만 리스트 객체 자체는 내부적으로 일관성이 깨진 상태가 된다

구체적인 근거:

- 샘플 스타일 케이스 `ll1 = 1 2 3`, `ll2 = 4 5 6 7`에 대해
- `alternateMergeLinkedList()` 호출 후
  - 실제 노드 개수는 `ll1 = 6`, `ll2 = 1`
  - 기록된 메타데이터는 여전히 `ll1.size = 3`, `ll2.size = 4`

영향:

- 이후 코드가 merge된 리스트에 대해 `findNode`, `insertNode`, `removeNode`를 사용하면 동작이 잘못될 수 있다
- 현재 `main()`은 리스트를 출력만 하고 바로 free하기 때문에 이 문제를 가린다
- 즉, 이 구현은 샘플 출력에는 맞지만 연결 리스트 연산으로서 완전히 올바르지는 않다

리뷰 판단:

- `Q2_A_LL.c`는 **명세를 완전히 충족했다고 보기 어렵다**
- PDF에 보이는 예시는 맞추지만, 자료구조를 유효한 최종 상태로 남기지 못한다

## 명세 부합 여부

확인된 장점:

- `ll2`가 더 길 때 남는 노드가 `ll2`에 유지된다
- PDF 예시처럼 `ll1`이 더 길 때는 `ll2`가 비게 된다
- 현재 자동화 러너 기준으로 PDF 예시 2개는 통과한다

확인된 한계:

- 논리적인 출력 결과는 맞지만, `LinkedList`의 내부 bookkeeping은 맞지 않는다

## 블로킹은 아니지만 남는 메모

- `main()`이 `int main()`으로 작성되어 있어서 여전히 컴파일 경고가 난다. `int main(void)`가 더 적절하다
- `main()` 안에 사용되지 않는 지역 변수 `j`가 남아 있다
- 이 문제들은 명세 충족 여부를 바꾸지는 않지만, 정리할 가치가 있다

## 최종 판정

- PDF 샘플 동작: 통과
- 연결 리스트 전체 correctness: merge 후 `size` 메타데이터가 stale해서 실패
- 판정: **완전히 올바르다고 부르기 전에 수정이 필요함**
