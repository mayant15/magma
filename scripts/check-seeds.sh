#!/usr/bin/env -S bash -e

# AI disclosure: written by Claude Code (agent harness) using the Sonnet 5
# model (claude-sonnet-5).

## Check that every seed in targets/<library>/corpus/default carries the
## 4-byte driver-selector prefix added by scripts/prepend.sh (2 fixed magic
## bytes followed by 2 random bytes). Merged harnesses built by
## scripts/merge.sh dispatch on the first 4 bytes of each input, so a seed
## missing this prefix has its real content clipped by the selector instead.
##
## Usage: ./check-seeds.sh <library>

usage() {
    echo "Usage: $0 <library>" >&2
    exit 1
}

[ $# -eq 1 ] || usage
library=$1

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)
corpus_dir="$script_dir/../targets/$library/corpus/default"

[ -d "$corpus_dir" ] || { echo "error: corpus directory '$corpus_dir' does not exist" >&2; exit 1; }

magic_bytes=face

status=0
checked=0
while IFS= read -r -d '' f; do
    checked=$((checked + 1))
    name=$(basename "$f")
    first_bytes=$(od -An -tx1 -N2 "$f" | tr -d ' \n')
    if [ "$first_bytes" = "$magic_bytes" ]; then
        echo "PASS $name: has dispatcher prefix"
    else
        echo "FAIL $name: missing dispatcher prefix (got ${first_bytes:-<empty>})"
        status=1
    fi
done < <(find "$corpus_dir" -maxdepth 1 -type f -print0)

if [ "$checked" -eq 0 ]; then
    echo "FAIL no seeds found in $corpus_dir"
    status=1
fi

exit "$status"
