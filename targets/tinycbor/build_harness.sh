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

WORK="$TARGET/work"
cd "$TARGET/repo"

if [ ! -z "$HARNESSES" ]; then
  HARNESS_DIR="$TARGET/$HARNESSES"

  # TODO(Mayant): Do I want to keep this configurable? I need a non-AFL C compiler
  # here, OR use an instrumentation denylist.
  RAW_CC="clang"
  RAW_CXX="clang++"

  if [ ! -d "$HARNESS_DIR" ]; then
    echo "harness directory $HARNESS_DIR does not exist."
    exit 1
  fi

  echo "Building custom harnesses"
  for HARNESS in "$HARNESS_DIR"/*.c "$HARNESS_DIR"/*.cc "$HARNESS_DIR"/*.cpp; do
	  [ -e "$HARNESS" ] || continue   # skip if a glob pattern matched nothing

	  EXT="${HARNESS##*.}"
	  NAME=$(basename "$HARNESS" ".$EXT")

	  case "$EXT" in
		  c)
			  COMPILE_CC="$RAW_CC"
			  COMPILE_FLAGS="$CFLAGS"
			  LINK_CC="$CC"
			  ;;
		  cc|cpp)
			  COMPILE_CC="$RAW_CXX"
			  COMPILE_FLAGS="$CXXFLAGS"
			  LINK_CC="$CXX"
			  ;;
		  *)
			  echo "Unknown extension for $HARNESS, skipping"
			  continue
			  ;;
	  esac

export AFL_DEBUG=1

    OBJS=("$OUT/$NAME.o")
    $COMPILE_CC $COMPILE_FLAGS \
	    -I"$WORK/include/tinycbor" -I./src \
	    -c $HARNESS -o "$OUT/$NAME.o"

    # Merged harness (see scripts/merge.sh): compile and link each driver
    # in $HARNESS_DIR/$NAME/ alongside the entry point.
    if [ -d "$HARNESS_DIR/$NAME" ]; then
      for DRIVER in "$HARNESS_DIR/$NAME"/*.c "$HARNESS_DIR/$NAME"/*.cc "$HARNESS_DIR/$NAME"/*.cpp; do
        [ -e "$DRIVER" ] || continue
        DEXT="${DRIVER##*.}"
        DNAME=$(basename "$DRIVER" ".$DEXT")
        $COMPILE_CC $COMPILE_FLAGS \
	        -I"$WORK/include/tinycbor" -I./src \
	        -c "$DRIVER" -o "$OUT/${NAME}_${DNAME}.o"
        OBJS+=("$OUT/${NAME}_${DNAME}.o")
      done
    fi

    $LINK_CC "${OBJS[@]}" -o "$OUT/$NAME" \
	    -Wl,--whole-archive \
	    "$WORK/lib/libtinycbor.a" \
	    -Wl,--no-whole-archive \
	    $LDFLAGS $LIBS
  done

else
  echo "Harness missing"
  exit 1
fi
