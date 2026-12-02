#!/usr/bin/env -S bash -e

# AI disclosure: written by Claude Code (agent harness) using the Sonnet 5
# model (claude-sonnet-5).

## Run the full checklist of sanity checks against a
## magma/aflplusplus/<library>:latest image.
##
## Usage: ./check.sh <library>
##
## Each check is its own scripts/check-*.sh script, invoked with <library>
## as its only argument. To add a check, drop a new check-*.sh script next
## to this one and add it to the `checks` list below.

usage() {
    echo "Usage: $0 <library>" >&2
    exit 1
}

[ $# -eq 1 ] || usage
library=$1

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)

checks=(
    check-core-pattern.sh
    check-instrumentation.sh
    check-seeds.sh
)

failed=()
for check in "${checks[@]}"; do
    echo "=== $check $library ==="
    if "$script_dir/$check" "$library"; then
        echo "=== $check: PASS ==="
    else
        echo "=== $check: FAIL ==="
        failed+=("$check")
    fi
    echo
done

echo "Summary for $library:"
for check in "${checks[@]}"; do
    if [[ " ${failed[*]} " == *" $check "* ]]; then
        echo "  FAIL  $check"
    else
        echo "  PASS  $check"
    fi
done

[ "${#failed[@]}" -eq 0 ]
