#!/usr/bin/env bash
# Hands the Bash call to RTK's own Claude Code hook; does nothing while RTK is missing.
set -u
. "$(dirname "$0")/common.sh"
[ -n "$DATA" ] && [ -x "$BIN" ] || exit 0
# RTK_REWRITE_HOST relaxes RTK's approval gate; it must not come from the environment.
env -u RTK_REWRITE_HOST RTK_SUPPRESS_HOOK_WARNING=1 PATH="$BIN_DIR:$PATH" "$BIN" hook claude || exit 0
