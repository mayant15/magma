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

cd "$TARGET/repo"

WORK="$TARGET/temp"

export AFL_DEBUG=1

if [ ! -z "$HARNESSES" ]; then
  HARNESS_DIR="$TARGET/$HARNESSES"

  if [ ! -d "$HARNESS_DIR" ]; then
    echo "harness directory $HARNESS_DIR does not exist."
    exit 1
  fi

  echo "Building custom harnesses"
  for HARNESS in $HARNESS_DIR/*.cc; do
    NAME=$(basename $HARNESS .cc)
    # Unlike cjson, there is no library archive to link: rapidcsv is
    # header-only, so the harness is compiled with the instrumenting $CXX
    # (otherwise none of the library code would be instrumented).
    $CXX $CXXFLAGS -std=c++11 -I"$WORK/include" \
	    -c $HARNESS -o "$OUT/$NAME.o"
    $CXX "$OUT/$NAME.o" -o "$OUT/$NAME" \
	    $LDFLAGS $LIBS
  done

else
  echo "Harness missing"
  exit 1
fi
