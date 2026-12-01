#!/usr/bin/env -S bash -e

## Prepend a 4-byte driver-selector tag to every seed in
## targets/<library>/corpus/default, so seeds are ready for the 4-byte
## selector prefix that scripts/merge.sh's merged harnesses expect (see
## merge.sh's dispatch on the first 4 bytes of each input).
##
## The tag is 2 fixed magic bytes followed by 2 random bytes:
##   - The magic bytes mark a seed as already prepared, so re-running this
##     script on a corpus is a no-op for seeds it already touched.
##   - The 2 random bytes give ~65K combinations, which is plenty of
##     entropy to spread seeds roughly evenly across drivers via
##     `driverIndex % driver_count` even though the magic bytes are fixed --
##     no library here merges anywhere near 100 drivers.
##
## Usage: ./prepend.sh <library>

## Generated with Claude Code running Sonnet 5

usage() {
    echo "Usage: $0 <library>" >&2
    exit 1
}

[ $# -eq 1 ] || usage
library=$1

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
corpus_dir="$script_dir/../targets/$library/corpus/default"

[ -d "$corpus_dir" ] || { echo "error: corpus directory '$corpus_dir' does not exist" >&2; exit 1; }

magic_bytes=face

prepared=0
skipped=0
while IFS= read -r -d '' f; do
    first_bytes=$(od -An -tx1 -N2 "$f" | tr -d ' \n')
    if [ "$first_bytes" = "$magic_bytes" ]; then
        skipped=$((skipped + 1))
        continue
    fi

    tmp=$(mktemp "${f}.XXXXXX")
    printf '\x'"${magic_bytes:0:2}"'\x'"${magic_bytes:2:2}" > "$tmp"
    head -c 2 /dev/urandom >> "$tmp"
    cat "$f" >> "$tmp"
    mv "$tmp" "$f"
    prepared=$((prepared + 1))
done < <(find "$corpus_dir" -maxdepth 1 -type f -print0)

echo "Prepended ${prepared} seed(s) in $corpus_dir (${skipped} already prepared)"
