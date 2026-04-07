#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "Usage: $0 <problem_name> [case_name]" >&2
    exit 2
fi

repo_root="$(cd -- "$(dirname "$0")/.." && pwd)"
problem_name="$1"
selected_case="${2:-}"

source_file="$(find "$repo_root/Data-Structures" -name "$problem_name.c" -print -quit)"
if [[ -z "$source_file" ]]; then
    echo "ERROR: source file not found for problem: $problem_name" >&2
    exit 2
fi

topic_name="$(basename "$(dirname "$source_file")")"
problem_dir="$repo_root/tests/$topic_name/$problem_name"
cases_dir="$problem_dir/cases"
extractor="$problem_dir/extract.py"

if [[ ! -d "$problem_dir" ]]; then
    echo "ERROR: test problem directory not found: $problem_dir" >&2
    exit 2
fi

if [[ ! -d "$cases_dir" ]]; then
    echo "ERROR: cases directory not found: $cases_dir" >&2
    exit 2
fi

binary="${source_file%.c}"
output_root="$problem_dir/output"

echo "[1/4] Compiling $problem_name.c"
gcc -std=c11 -Wall -Wextra -Wpedantic -g -O0 "$source_file" -o "$binary"

case_paths=()

if [[ -n "$selected_case" ]]; then
    case_path="$cases_dir/$selected_case"
    if [[ ! -d "$case_path" ]]; then
        echo "ERROR: selected case directory not found: $case_path" >&2
        exit 2
    fi
    case_paths+=("$case_path")
else
    while IFS= read -r case_path; do
        case_paths+=("$case_path")
    done < <(find "$cases_dir" -mindepth 1 -maxdepth 1 -type d | sort)
fi

if [[ ${#case_paths[@]} -eq 0 ]]; then
    echo "ERROR: no test cases found under: $cases_dir" >&2
    exit 2
fi

echo "[2/4] Running ${#case_paths[@]} case(s) for $problem_name"

pass_count=0
fail_count=0

for case_path in "${case_paths[@]}"; do
    case_name="$(basename "$case_path")"
    input="$case_path/input.txt"
    expected="$case_path/trimmed_expected.txt"
    case_output_dir="$output_root/$case_name"
    raw_output="$case_output_dir/raw_output.txt"
    actual="$case_output_dir/actual.txt"

    if [[ ! -f "$input" ]]; then
        echo "ERROR: input file not found: $input" >&2
        exit 2
    fi

    if [[ ! -f "$expected" ]]; then
        echo "ERROR: expected file not found: $expected" >&2
        exit 2
    fi

    mkdir -p "$case_output_dir"

    echo
    echo "Case: $case_name"
    "$binary" < "$input" > "$raw_output"

    if [[ -f "$extractor" ]]; then
        python3 "$extractor" "$raw_output" "$actual"
    else
        cp "$raw_output" "$actual"
    fi

    if diff -u "$expected" "$actual"; then
        echo "PASS: $case_name"
        pass_count=$((pass_count + 1))
    else
        echo "FAIL: $case_name"
        fail_count=$((fail_count + 1))
    fi
done

echo
echo "[3/4] Output files written under $output_root"
echo "[4/4] Summary: $pass_count passed, $fail_count failed"

if [[ $fail_count -gt 0 ]]; then
    exit 1
fi
