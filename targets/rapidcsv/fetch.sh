#!/bin/bash
# AI use disclosure: this file was created/edited by Claude Sonnet 5.5 (Anthropic), via the Claude Code agent harness (Claude Agent SDK).

##
# Pre-requirements:
# - env TARGET: path to target work dir
##

git clone --no-checkout https://github.com/d99kris/rapidcsv.git \
    "$TARGET/repo"
git -C "$TARGET/repo" checkout cbd8a0a937b249cc07e2db3bfa9cd2cc1689708f
