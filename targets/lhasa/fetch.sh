#!/bin/bash

##
# Pre-requirements:
# - env TARGET: path to target work dir
##

git clone --no-checkout https://github.com/fragglet/lhasa.git \
    "$TARGET/repo"
git -C "$TARGET/repo" checkout 75ed83559f23e9538e0045c62f53f77ab03d03d6
