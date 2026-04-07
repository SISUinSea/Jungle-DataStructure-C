#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd -- "$(dirname "$0")" && pwd)"
repo_root="$(cd -- "$script_dir/../.." && pwd)"

"$repo_root/scripts/run_case.sh" Q5_E_BT "$@"
