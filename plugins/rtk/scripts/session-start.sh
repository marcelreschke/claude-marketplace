#!/usr/bin/env bash
# Puts the RTK folder on the PATH of this session's Bash commands, and fetches RTK in the background if it is missing.
set -u
. "$(dirname "$0")/common.sh"
[ -n "$DATA" ] || exit 0
[ -n "$(rtk_asset)" ] || exit 0
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  printf 'export PATH="%s:$PATH"\n' "$BIN_DIR" >> "$CLAUDE_ENV_FILE"
  # The hook lives in this plugin, not in ~/.claude: stop RTK telling the model to run `rtk init -g`.
  printf 'export RTK_SUPPRESS_HOOK_WARNING=1\n' >> "$CLAUDE_ENV_FILE"
fi
if [ ! -x "$BIN" ]; then
  nohup bash "$(dirname "$0")/fetch.sh" >/dev/null 2>&1 &
fi
exit 0
