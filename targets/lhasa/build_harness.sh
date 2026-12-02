#!/bin/bash
set -e

##
# Pre-requirements:
# - env TARGET: path to target work dir
# - env OUT: path to directory where artifacts are stored
# - env CC, CXX, FLAGS, LIBS, etc...
# + env HARNESSES: path to directory with custom harnesses (default: unset)
##

if [ ! -d "$TARGET/repo" ]; then
    echo "fetch.sh must be executed first."
    exit 1
fi

cd "$TARGET/repo"
export AFL_DEBUG=1

if [ -z "$HARNESSES" ]; then
  echo "Harness missing"
  exit 1
fi

HARNESS_DIR="$TARGET/$HARNESSES"

# Harnesses are compiled without instrumentation; only the library is
# instrumented, and the harness is linked with the fuzzer's CC.
RAW_CC="clang"

if [ ! -d "$HARNESS_DIR" ]; then
  echo "harness directory $HARNESS_DIR does not exist."
  exit 1
fi

echo "Building custom harnesses"
for HARNESS in "$HARNESS_DIR"/*.c; do
  [ -e "$HARNESS" ] || continue
  NAME=$(basename "$HARNESS" .c)
  $RAW_CC -I"$TARGET/repo/lib/public" -c "$HARNESS" -o "$OUT/$NAME.o"
  $CC "$OUT/$NAME.o" -o "$OUT/$NAME" \
      -Wl,--whole-archive "$OUT/liblhasa.a" -Wl,--no-whole-archive \
      $LDFLAGS $LIBS
done
