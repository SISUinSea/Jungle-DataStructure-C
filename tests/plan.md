# Multi-Case Test Runner Plan

## Goal

현재 `Q1_A_LL` 테스트 검증 서비스는 한 문제당 `input.txt` 1개와 `trimmed_expected.txt` 1개만 처리한다.

다음 단계 목표는:

- 한 문제 안에서 여러 입력 케이스를 순차적으로 실행할 수 있게 만들기
- 각 케이스마다 `PASS` 또는 `FAIL`을 독립적으로 보여주기
- 실패한 케이스만 빠르게 확인할 수 있게 출력 파일을 분리해서 남기기
- 이후 `Q2_A_LL`, `Q3_A_LL` 등 다른 문제에도 같은 구조를 재사용할 수 있게 만들기

## Current State

현재 구조는 다음과 같다.

- 공통 러너: `/Users/sisu/Projects/jungle/data_structures_docker/scripts/run_case.sh`
- 문제별 데이터: `/Users/sisu/Projects/jungle/data_structures_docker/tests/Linked_List/Q1_A_LL/`
- 입력 파일: `input.txt`
- 기대 출력 파일: `trimmed_expected.txt`
- 출력 정리기: `extract.py`
- 산출물 디렉터리: `output/`

이 구조는 시작점으로는 좋지만, 한 문제에 테스트 케이스가 많아지면 아래 한계가 생긴다.

- 입력과 기대 출력이 1세트뿐이라 케이스 확장이 어렵다.
- `actual.txt`, `raw_output.txt`가 항상 같은 이름이라 케이스별 결과를 비교하기 어렵다.
- 하나의 문제에서 정상 입력, 중복 입력, 경계값 입력 등을 동시에 검증하기 어렵다.

## Recommended Target Structure

문제별 테스트 디렉터리 아래에 `cases/` 폴더를 두고, 각 케이스를 하위 디렉터리로 분리한다.

예시:

```text
tests/
  Linked_List/
    Q1_A_LL/
      extract.py
      cases/
        basic_insert/
          input.txt
          trimmed_expected.txt
        duplicate_insert/
          input.txt
          trimmed_expected.txt
        empty_then_print/
          input.txt
          trimmed_expected.txt
      output/
        basic_insert/
          raw_output.txt
          actual.txt
        duplicate_insert/
          raw_output.txt
          actual.txt
        empty_then_print/
          raw_output.txt
          actual.txt
```

이 구조의 장점:

- 문제마다 케이스를 얼마든지 추가할 수 있다.
- 각 케이스 실패 원인을 독립적으로 확인할 수 있다.
- 공통 러너는 그대로 재사용하고, 문제별로 달라지는 것은 `cases/*` 내용뿐이다.

## Script Changes Needed

`run_case.sh`를 아래 방향으로 바꾼다.

### 1. 입력 파일 단건 가정 제거

현재:

- `tests/Linked_List/Q1_A_LL/input.txt`
- `tests/Linked_List/Q1_A_LL/trimmed_expected.txt`

변경 후:

- `tests/Linked_List/Q1_A_LL/cases/*/input.txt`
- `tests/Linked_List/Q1_A_LL/cases/*/trimmed_expected.txt`

즉, `run_case.sh Q1_A_LL`를 실행하면 `cases/` 아래 모든 케이스를 순회해야 한다.

### 2. 케이스 순회 로직 추가

러너는 다음 순서로 동작한다.

1. 소스 파일을 한 번만 컴파일한다.
2. `cases/` 아래 케이스 디렉터리를 찾는다.
3. 각 케이스마다:
   - `input.txt` 읽기
   - 실행
   - `raw_output.txt` 저장
   - `extract.py` 적용
   - `trimmed_expected.txt`와 비교
4. 전체 결과를 요약한다.

### 3. 산출물 경로를 케이스별로 분리

현재는:

- `output/raw_output.txt`
- `output/actual.txt`

변경 후:

- `output/<case_name>/raw_output.txt`
- `output/<case_name>/actual.txt`

이렇게 해야 여러 케이스 결과가 서로 덮어써지지 않는다.

### 4. 종료 코드 정책 정의

권장 정책:

- 모든 케이스가 통과하면 exit code `0`
- 하나라도 실패하면 exit code `1`
- 잘못된 디렉터리 구조 또는 파일 누락은 exit code `2`

이 정책을 정해 두면 이후 CI에 붙이기 쉽다.

### 5. 요약 출력 추가

러너 마지막에 아래 형태의 요약을 제공하는 것이 좋다.

```text
PASS: basic_insert
PASS: duplicate_insert
FAIL: empty_then_print

Summary: 2 passed, 1 failed
```

이 요약은 케이스 수가 늘어날수록 중요해진다.

## Extractor Strategy

현재 `extract.py`는 문제별로 1개 두는 방식이 적절하다.

이유:

- 같은 문제 안에서는 출력 패턴이 거의 같다.
- 케이스마다 다른 것은 입력과 기대 결과이지, 출력 문장 구조는 대체로 동일하다.

따라서 당장은 아래 정책을 유지하는 것이 좋다.

- 문제별 `extract.py` 1개
- 케이스별 `input.txt` / `trimmed_expected.txt`

나중에 정말 필요할 때만 케이스별 extractor를 도입한다.

## Suggested Migration Steps

### Phase 1. 구조 전환

- `tests/Linked_List/Q1_A_LL/input.txt`를 `tests/Linked_List/Q1_A_LL/cases/basic_insert/input.txt`로 이동
- `tests/Linked_List/Q1_A_LL/trimmed_expected.txt`를 `tests/Linked_List/Q1_A_LL/cases/basic_insert/trimmed_expected.txt`로 이동
- `extract.py`는 그대로 유지

### Phase 2. 러너 일반화

- `scripts/run_case.sh`를 케이스 순회 방식으로 수정
- 컴파일은 한 번만 수행하도록 유지
- 각 케이스별 출력 파일을 `output/<case_name>/`에 저장하도록 수정

### Phase 3. 보고 형식 개선

- 케이스별 PASS/FAIL 출력
- 마지막에 전체 요약 출력
- 실패 시 `diff` 결과가 어느 케이스에서 났는지 명확히 표시

### Phase 4. Q1에 추가 케이스 도입

예시 후보:

- `basic_insert`
- `duplicate_insert`
- `single_value`
- `already_sorted`
- `reverse_order_insert`

이 단계에서 구조가 충분히 편한지 확인한다.

### Phase 5. 다른 문제로 확장

- `Q2_A_LL`
- `Q3_A_LL`
- `Q1_C_SQ`

처럼 출력 패턴이 비교적 단순한 문제부터 같은 구조로 확장한다.

## What Should Not Be Done Yet

지금 단계에서는 아래 작업은 보류하는 것이 좋다.

- `main()`과 로직을 전면 분리하는 대규모 리팩터링
- 모든 문제를 함수 단위 테스트로 바꾸는 작업
- 문제별 extractor를 너무 일찍 복잡하게 추상화하는 작업

이유는 현재 목표가 "빠르게 여러 입출력 케이스를 자동 비교할 수 있는 구조"를 만드는 것이기 때문이다.

## Acceptance Criteria

이 구조 변경이 완료되었다고 볼 기준은 아래와 같다.

- `./scripts/run_case.sh Q1_A_LL` 실행 시 여러 케이스를 한 번에 돈다.
- 각 케이스마다 `PASS` 또는 `FAIL`이 출력된다.
- `tests/Linked_List/Q1_A_LL/output/<case_name>/` 아래에 결과 파일이 남는다.
- 하나의 케이스만 실패해도 전체 종료 코드는 실패가 된다.
- 새 케이스 추가 시 필요한 작업이 `cases/<name>/input.txt`, `trimmed_expected.txt` 추가 정도로 단순하다.

## Recommendation

다음 구현은 `Q1_A_LL` 하나만 대상으로 아래 순서로 진행하는 것이 가장 좋다.

1. `cases/basic_insert/` 구조로 기존 단일 케이스를 옮긴다.
2. `run_case.sh`를 multi-case 러너로 바꾼다.
3. `duplicate_insert` 같은 두 번째 케이스를 추가해 구조가 실제로 편한지 검증한다.

이 방식이 통과하면, 그 다음부터는 다른 문제를 같은 패턴으로 복제하면 된다.
