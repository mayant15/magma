#!/usr/bin/env -S bash -e

# AI disclosure: written by Claude Code (agent harness) using the Sonnet 5
# model (claude-sonnet-5).

## Check that the fuzz-target binaries baked into a
## magma/aflplusplus/<library>:latest image are instrumented with ASAN,
## UBSAN, and AFL++ coverage instrumentation.
##
## Usage: ./check-instrumentation.sh <library>
##
## Looks under $OUT/afl and $OUT/cmplog inside the image (the two variants
## produced by fuzzers/aflplusplus/instrument_harness.sh) for non-object ELF
## binaries, and inspects each with `nm` for:
##   - ASAN:  __asan_init
##   - UBSAN: __ubsan_handle_*
##   - AFL++: __afl_area_ptr (coverage shared-map pointer)

usage() {
    echo "Usage: $0 <library>" >&2
    exit 1
}

[ $# -eq 1 ] || usage
library=$1

image="magma/aflplusplus/${library}:latest"

docker image inspect "$image" >/dev/null 2>&1 || {
    echo "error: image '$image' not found locally; build it first" >&2
    exit 1
}

echo "Checking $image ..."

status=0
while IFS= read -r line; do
    echo "$line"
    case "$line" in
    FAIL*) status=1 ;;
    esac
done < <(docker run --rm -i --entrypoint bash "$image" -s <<'INNER'
set -e

found_any=0
for variant in afl cmplog; do
    dir="$OUT/$variant"
    [ -d "$dir" ] || continue

    for f in "$dir"/*; do
        [ -f "$f" ] || continue
        case "$f" in
        *.o | *.log) continue ;;
        esac

        kind=$(file -b "$f")
        case "$kind" in
        ELF*executable* | ELF*'shared object'*) ;;
        *) continue ;;
        esac

        found_any=1
        name="$variant/$(basename "$f")"

        if ! syms=$(nm "$f" 2>/dev/null); then
            echo "FAIL $name: nm could not read symbols (stripped binary?)"
            continue
        fi

        ok=1
        echo "$syms" | grep -qw '__asan_init' ||
            { echo "FAIL $name: missing ASAN instrumentation"; ok=0; }
        echo "$syms" | grep -q '__ubsan_handle_' ||
            { echo "FAIL $name: missing UBSAN instrumentation"; ok=0; }
        echo "$syms" | grep -qw '__afl_area_ptr' ||
            { echo "FAIL $name: missing AFL++ coverage instrumentation"; ok=0; }

        [ "$ok" -eq 1 ] &&
            echo "PASS $name: ASAN + UBSAN + AFL++ coverage instrumentation present"
    done
done

[ "$found_any" -eq 1 ] ||
    echo 'FAIL no binaries found under $OUT/afl or $OUT/cmplog'
INNER
)

exit "$status"
