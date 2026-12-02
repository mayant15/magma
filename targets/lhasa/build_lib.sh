#!/bin/bash
# AI use disclosure: created/edited with Claude Code (Anthropic's CLI agent harness) using the Claude Sonnet 5.5 model.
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

# build the lhasa library
cd "$TARGET/repo"
autoreconf -f -i

WORK="$TARGET/temp"
rm -rf $WORK
mkdir -p $WORK
cd $WORK

../repo/configure --disable-shared
echo "building lhasa with CC=($CC) and CXX=($CXX). Build output at SHARED=($SHARED)"
export AFL_DEBUG=1
make -C lib -j$(nproc) clean
script -q -e -c "make -C lib -j$(nproc)" "$OUT/build_output.log"
# script instead of direct make because afl does not print the # of instrumented
# locations unless a stderr is attached

cp lib/.libs/liblhasa.a "$OUT/"
