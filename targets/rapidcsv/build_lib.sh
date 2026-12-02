#!/bin/bash
# AI use disclosure: this file was created/edited by Claude Sonnet 5.5 (Anthropic), via the Claude Code agent harness (Claude Agent SDK).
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

# rapidcsv is header-only: "building" it means installing src/rapidcsv.h into
# $WORK/include. The code itself is instrumented when the harness includes it
# (see build_harness.sh).
cd "$TARGET/repo"

WORK="$TARGET/temp"
rm -rf $WORK
mkdir -p $WORK
cd $WORK

cmake ../repo -DCMAKE_INSTALL_PREFIX=$WORK
echo "installing rapidcsv with CC=($CC) and CXX=($CXX)."
export AFL_DEBUG=1
script -q -e -c "make install" "$OUT/build_output.log"
# script instead of direct make because afl does not print the # of instrumented
# locations unless a stderr is attached
