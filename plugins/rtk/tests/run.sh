#!/usr/bin/env bash
# Tests the RTK plugin's scripts. Needs network for the fetch case: bash plugins/rtk/tests/run.sh
set -u
cd "$(dirname "$0")/.."
FAIL=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; FAIL=1; }
IN='{"tool_name":"Bash","tool_input":{"command":"git status"}}'
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

out=$(unset CLAUDE_PLUGIN_DATA; echo "$IN" | bash scripts/pre-tool-use.sh); [ $? -eq 0 ] && [ -z "$out" ] && ok "no data folder: no rewrite" || bad "no data folder: no rewrite"
out=$(CLAUDE_PLUGIN_DATA="$T/a" bash -c "echo '$IN' | bash scripts/pre-tool-use.sh"); [ -z "$out" ] && ok "no binary yet: no rewrite" || bad "no binary yet: no rewrite"

# A wrong checksum leaves nothing behind.
mkdir -p "$T/bad/scripts" && cp scripts/*.sh "$T/bad/scripts/" && sed -i.bak -E 's/(apple-darwin\.tar\.gz|linux-musl\.tar\.gz) [0-9a-f]{64}/\1 0000000000000000000000000000000000000000000000000000000000000000/' "$T/bad/scripts/common.sh"
CLAUDE_PLUGIN_DATA="$T/b" bash "$T/bad/scripts/fetch.sh" 2>/dev/null
[ ! -e "$T/b/rtk-1.4.0/rtk" ] && ok "wrong checksum: nothing installed" || bad "wrong checksum: nothing installed"

# The right checksum installs the binary, and the hook then rewrites.
CLAUDE_PLUGIN_DATA="$T/c" bash scripts/fetch.sh
[ -x "$T/c/rtk-1.4.0/rtk" ] && ok "fetch installs the pinned binary" || bad "fetch installs the pinned binary"
out=$(echo "$IN" | CLAUDE_PLUGIN_DATA="$T/c" bash scripts/pre-tool-use.sh)
case "$out" in *'"command":"rtk git status"'*) ok "hook rewrites git status";; *) bad "hook rewrites git status: $out";; esac
out=$(echo '{"tool_name":"Bash","tool_input":{"command":"npm test"}}' | CLAUDE_PLUGIN_DATA="$T/c" bash scripts/pre-tool-use.sh)
[ -z "$out" ] && ok "npm test stays unchanged" || bad "npm test stays unchanged: $out"

# Session start writes PATH and the hint switch into the env file.
: > "$T/env"; CLAUDE_PLUGIN_DATA="$T/c" CLAUDE_ENV_FILE="$T/env" bash scripts/session-start.sh
grep -q "rtk-1.4.0:\$PATH" "$T/env" && grep -q RTK_SUPPRESS_HOOK_WARNING=1 "$T/env" && ok "session start sets PATH" || bad "session start sets PATH"
exit $FAIL
