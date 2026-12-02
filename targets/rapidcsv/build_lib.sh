#!/bin/bash
set -e

##
# Pre-requirements:
# - env TARGET: path to target work dir
# - env OUT: path to directory where artifacts are stored
# - env CC, CXX, FLAGS, LIBS, etc...
##

if [ ! -d "$TARGET/repo" ]; then
    echo "fetch.sh must be executed first."
    exit 1
fi

# rapidcsv is a header-only library (src/rapidcsv.h): there is nothing to
# compile here. The header is instrumented when it is compiled into each
# harness, see build_harness.sh.
if [ ! -f "$TARGET/repo/src/rapidcsv.h" ]; then
    echo "src/rapidcsv.h not found in $TARGET/repo"
    exit 1
fi

mkdir -p "$OUT"
