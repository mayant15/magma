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

cd "$TARGET/repo"
./autogen.sh --disable-shared || { autoreconf -f -i && ./configure --disable-shared; }
echo "building lhasa with CC=($CC) and CXX=($CXX)"
export AFL_DEBUG=1
make -C lib -j$(nproc) clean
script -q -e -c "make -C lib -j$(nproc) liblhasa.la" "$OUT/build_output.log"
# script instead of direct make because afl does not print the # of instrumented
# locations unless a stderr is attached

cp lib/.libs/liblhasa.a "$OUT/"
