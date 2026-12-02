#!/usr/bin/env -S bash -e

## Merge a directory of libFuzzer-style fuzz drivers (each defining
## `LLVMFuzzerTestOneInput`) into a single dispatch driver, built from
## separately-compiled objects (see targets/*/build_harness.sh, which
## compiles each driver in <out-dir>/<name>/ on its own and links them
## together with the entry point).
##
## The generated entry point is itself an `LLVMFuzzerTestOneInput`, meant to
## be linked against a driver that provides `main` (e.g. AFL++'s
## libAFLDriver.a, already linked in by fuzzers/aflplusplus/instrument_harness.sh).
## That driver owns the input buffer and calls any `LLVMFuzzerInitialize`
## once up front; see its utils/aflpp_driver/aflpp_driver.c for exactly how
## (shared-memory persistent loop when run under afl-fuzz's forkserver, or a
## single read() into a fixed buffer for standalone/`-`-arg invocation).
##
## Usage: ./merge.sh <in-dir> <out-dir> <name>
##
## Produces:
##   <out-dir>/<name>.c|cpp   -- entry point with the dispatch LLVMFuzzerTestOneInput
##   <out-dir>/<name>/        -- copies of the input drivers, each with its
##                               LLVMFuzzerTestOneInput renamed to
##                               LLVMFuzzerTestOneInput_<index> so they can be
##                               compiled separately and linked together
##                               without symbol clashes.

## Generated with Claude Code running Sonnet 5.5

usage() {
    echo "Usage: $0 <in-dir> <out-dir> <name>" >&2
    exit 1
}

[ $# -eq 3 ] || usage

in_dir=$1
out_dir=$2
name=$3

[ -d "$in_dir" ] || { echo "error: input directory '$in_dir' does not exist" >&2; exit 1; }
[ -n "$name" ] || usage

# Collect candidate driver files: *.c / *.cpp that actually define
# LLVMFuzzerTestOneInput (not just headers/support files sitting in the dir).
c_drivers=()
cpp_drivers=()
while IFS= read -r -d '' f; do
    c_drivers+=("$f")
done < <(find "$in_dir" -maxdepth 1 -type f -name '*.c' -exec grep -lZ 'LLVMFuzzerTestOneInput[[:space:]]*(' {} + 2>/dev/null)
while IFS= read -r -d '' f; do
    cpp_drivers+=("$f")
done < <(find "$in_dir" -maxdepth 1 -type f \( -name '*.cpp' -o -name '*.cc' -o -name '*.cxx' \) -exec grep -lZ 'LLVMFuzzerTestOneInput[[:space:]]*(' {} + 2>/dev/null)

if [ "${#c_drivers[@]}" -gt 0 ] && [ "${#cpp_drivers[@]}" -gt 0 ]; then
    echo "error: found both .c and .cpp drivers in '$in_dir'; drivers must be a single language" >&2
    exit 1
fi

if [ "${#cpp_drivers[@]}" -gt 0 ]; then
    is_cpp=1
    ext=cpp
    drivers=("${cpp_drivers[@]}")
else
    is_cpp=0
    ext=c
    drivers=("${c_drivers[@]}")
fi

if [ "${#drivers[@]}" -eq 0 ]; then
    echo "error: no fuzz drivers (defining LLVMFuzzerTestOneInput) found in '$in_dir'" >&2
    exit 1
fi

# Deterministic ordering.
IFS=$'\n' drivers=($(sort <<<"${drivers[*]}")); unset IFS

driver_count=${#drivers[@]}

mkdir -p "$out_dir"
copy_dir="$out_dir/$name"
rm -rf "$copy_dir"
mkdir -p "$copy_dir"

entry_file="$out_dir/$name.$ext"

extern_prefix=""
[ "$is_cpp" -eq 1 ] && extern_prefix='extern "C" '

# libFuzzer hooks that may only exist once per binary. If more than one
# driver defines one, keep the first definition found and rename the rest
# out of the way so they don't collide at link time.
singleton_callbacks=(LLVMFuzzerInitialize LLVMFuzzerCustomMutator LLVMFuzzerCustomCrossOver)

declare -A extra_sed
for callback in "${singleton_callbacks[@]}"; do
    owner=-1
    for i in "${!drivers[@]}"; do
        if grep -q "${callback}[[:space:]]*(" "${drivers[$i]}"; then
            if [ "$owner" -lt 0 ]; then
                owner=$i
            else
                echo "warning: $(basename "${drivers[$i]}") also defines ${callback}(); keeping the definition from $(basename "${drivers[$owner]}") and renaming this one out of the way" >&2
                extra_sed[$i]+="s/${callback}[[:space:]]*(/${callback}_${i}(/;"
            fi
        fi
    done
done

# Copy each driver, renaming its LLVMFuzzerTestOneInput definition so all
# drivers can be compiled separately and linked into the same binary.
decls=""
cases=""
indicated_names=""
for i in "${!drivers[@]}"; do
    src=${drivers[$i]}
    base=$(basename "$src")
    dst="$copy_dir/$base"
    sed "s/LLVMFuzzerTestOneInput[[:space:]]*(/LLVMFuzzerTestOneInput_${i}(/;${extra_sed[$i]:-}" "$src" > "$dst"

    decls+="${extern_prefix}int LLVMFuzzerTestOneInput_${i}(const uint8_t *Data, size_t Size);
"
    cases+="        case ${i}:
            return LLVMFuzzerTestOneInput_${i}(remainData, remainSize);
"
    indicated_names+="${base} -> ${i}
"
done

# Selector is always a 4-byte (unsigned int) prefix of the input.
offset=4

{
    echo "// This is the entry point merging ${driver_count} fuzz drivers:"
    echo "$indicated_names" | sed 's/^/\/\/ /'
    echo "#include <stdint.h>"
    echo "#include <stddef.h>"
    echo "#include <string.h>"
    echo "#include <unistd.h>"
    echo
    echo "// We build this harness with plain clang instead of afl-clang because we do not want"
    echo "// coverage instrumentation, so macro __AFL_LEAK_CHECK is not defined. This is equivalent."
    echo "#ifndef __AFL_LEAK_CHECK"
    echo "#include <sanitizer/lsan_interface.h>"
    echo "#define __AFL_LEAK_CHECK() { if (__lsan_do_recoverable_leak_check() > 0) _exit(23); }"
    echo "#endif"
    echo
    echo "// Declarations of all merged LLVMFuzzerTestOneInput functions"
    printf '%s' "$decls"
    echo
    echo "// Dispatch lives in its own noinline frame so it is fully unwound"
    echo "// (locals and call-saved registers reclaimed) before the leak check"
    echo "// below runs; otherwise conservative stack scanning can see stale"
    echo "// pointers from this frame and mask a leak until a later, unrelated"
    echo "// run finally overwrites them -- reporting it as a false positive"
    echo "// against the wrong input."
    echo "static __attribute__((noinline)) int dispatch_driver(unsigned int driverIndex, const uint8_t *remainData, size_t remainSize) {"
    echo "    switch (driverIndex % ${driver_count}) {"
    printf '%s' "$cases"
    echo "        default:"
    echo "            return 0;"
    echo "    }"
    echo "}"
    echo
    echo "${extern_prefix}int LLVMFuzzerTestOneInput(const uint8_t *Data, size_t Size) {"
    echo "    // Driver selector"
    echo "    if (Size < ${offset}) {"
    echo "        return 0;"
    echo "    }"
    echo "    unsigned int driverIndex = 0;"
    echo "    memcpy(&driverIndex, Data, ${offset});"
    echo
    echo "    const uint8_t *remainData = Data + ${offset};"
    echo "    size_t remainSize = Size - ${offset};"
    echo "    if (remainSize == 0) {"
    echo "        return 0;"
    echo "    }"
    echo
    echo "    int ret = dispatch_driver(driverIndex, remainData, remainSize);"
    echo
    echo "    __AFL_LEAK_CHECK();"
    echo "    return ret;"
    echo "}"
} > "$entry_file"

echo "Merged ${driver_count} drivers:"
echo "  entry: $entry_file"
echo "  copies: $copy_dir/"
