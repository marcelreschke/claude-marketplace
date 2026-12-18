# RTK

Shortens the output of shell commands before it reaches the model, with [RTK](https://github.com/rtk-ai/rtk) (the Apache-2.0 `rtk-oss` edition). Example from the test: `ls -la` in a folder of 40 files went from 3,116 to 783 characters.

## How it works

- **Session start:** the plugin puts its own RTK folder on the PATH of the session's Bash commands. If RTK is missing there, it downloads release v1.4.0 for this machine in the background and checks its SHA-256 against the hash pinned in `scripts/common.sh`. A wrong hash leaves nothing behind.
- **Each Bash call:** RTK's own Claude Code hook (`rtk hook claude`) rewrites the command to its RTK form, such as `git status` → `rtk git status`. Commands without an RTK form, such as `npm test`, run unchanged.
- **Approvals:** a rewritten command is allowed without a prompt only where your own allow rules already cover it; otherwise Claude Code asks as before.

Nothing is installed outside the plugin's data folder (`~/.claude/plugins/data/rtk-<marketplace>/`): no Homebrew, no `rtk init -g`, no change to `~/.claude/settings.json`. Where the download is not possible (no network, an unknown platform), the plugin does nothing. Telemetry stays off (RTK's default).

Platforms: macOS arm64 and x86_64, Linux x86_64 and arm64.

## Measuring

`rtk gain` shows the savings. Baseline before RTK, measured on 18 December 2026 over the previous 7 days (characters / 4): median 12.9k Bash tokens per session, about 880 tokens per Bash call.

## Undo

Turn the plugin off in Claude Code (`/plugin`, then disable `rtk`), or remove its entry from this marketplace's `.claude-plugin/marketplace.json`. Its data folder can then be deleted.

## Update RTK

Change `RTK_VERSION` and the four hashes in `scripts/common.sh` together (hashes from the release's `checksums.txt`), raise the plugin version, and run `bash plugins/rtk/tests/run.sh`.
