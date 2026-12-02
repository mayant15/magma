#!/usr/bin/env -S bash -e

# AI disclosure: written by Claude Code (agent harness) using the Sonnet 5
# model (claude-sonnet-5).

## Replicates the core_pattern checks AFL++ runs on startup (see
## check_crash_handling() in AFLplusplus/src/afl-fuzz-init.c) so a campaign
## doesn't get kicked off only to have afl-fuzz immediately refuse to start.
##
## AFL++ relies on waitpid() to tell a crash from a hang; if the kernel is
## configured to pipe core dump notifications to an external utility
## (core_pattern starting with '|'), that delay breaks this logic, so
## afl-fuzz FATALs instead of starting.
##
## Usage: ./check-core-pattern.sh [library]
##
## <library> is accepted but ignored, purely so this script can be dropped
## into check.sh's per-library check loop; core_pattern is a host-wide
## kernel setting, not something specific to a library's image.
##
## Honors the same environment variables AFL++ itself honors:
##   - AFL_ALLOW_CORES: skip the check entirely, as AFL++ does
##   - AFL_CRASH_TRACES: attempt to rewrite core_pattern to "core" instead
##     of failing outright (requires write access to the sysctl)
##   - AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES: downgrade a hard failure to a
##     warning, as AFL++ does

pattern_file=/proc/sys/kernel/core_pattern

if [ -n "$AFL_ALLOW_CORES" ]; then
    echo "PASS AFL_ALLOW_CORES is set; AFL++ skips the core_pattern check"
    exit 0
fi

if [ ! -e "$pattern_file" ]; then
    echo "PASS $pattern_file does not exist (not Linux?); nothing to check"
    exit 0
fi

pattern=$(cat "$pattern_file" 2>/dev/null) || {
    echo "FAIL could not read $pattern_file"
    exit 1
}

if [ -n "$AFL_CRASH_TRACES" ]; then
    case "$pattern" in
    '|'* | '/'* | '')
        if echo core >"$pattern_file" 2>/dev/null; then
            echo "PASS core_pattern rewritten to 'core' (AFL_CRASH_TRACES)"
            exit 0
        fi

        if [ -n "$AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES" ]; then
            echo "PASS core_pattern='$pattern' cannot produce core files and" \
                "could not be changed (not root?); continuing because" \
                "AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES is set"
            exit 0
        fi

        echo "FAIL core_pattern='$pattern' cannot produce core files and" \
            "could not be changed. Run as root, or set" \
            "AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES=1, or fix it manually:" \
            "echo core | sudo tee $pattern_file"
        exit 1
        ;;
    *)
        echo "PASS core_pattern='$pattern' already supports core files"
        exit 0
        ;;
    esac
fi

case "$pattern" in
'|'*)
    if [ -n "$AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES" ]; then
        echo "PASS core_pattern='$pattern' pipes crash notifications to an" \
            "external utility; continuing because" \
            "AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES is set"
        exit 0
    fi

    echo "FAIL core_pattern='$pattern' pipes crash notifications to an" \
        "external utility; AFL++ will refuse to start. Fix:" \
        "echo core | sudo tee $pattern_file"
    exit 1
    ;;
*)
    echo "PASS core_pattern='$pattern' does not pipe crashes externally"
    exit 0
    ;;
esac
