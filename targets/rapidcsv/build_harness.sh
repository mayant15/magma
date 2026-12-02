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

if [ -z "$HARNESSES" ]; then
    echo "Harness missing"
    exit 1
fi

HARNESS_DIR="$TARGET/$HARNESSES"
if [ ! -d "$HARNESS_DIR" ]; then
    echo "harness directory $HARNESS_DIR does not exist."
    exit 1
fi

export AFL_DEBUG=1

echo "Building custom harnesses"
for HARNESS in "$HARNESS_DIR"/*.cc "$HARNESS_DIR"/*.cpp; do
    [ -e "$HARNESS" ] || continue   # skip if a glob pattern matched nothing

    EXT="${HARNESS##*.}"
    NAME=$(basename "$HARNESS" ".$EXT")

    # rapidcsv is header-only, so (unlike the other targets) the harness is
    # compiled with the instrumenting compiler: that is what instruments the
    # library code.
    $CXX $CXXFLAGS -std=c++11 -I"$TARGET/repo/src" \
        -c "$HARNESS" -o "$OUT/$NAME.o"
    $CXX "$OUT/$NAME.o" -o "$OUT/$NAME" $LDFLAGS $LIBS
done
