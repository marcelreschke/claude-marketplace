#!/usr/bin/env bash
# Downloads the pinned RTK release into the plugin's data folder and checks its SHA-256.
# Leaves nothing behind on any failure. Safe to run twice at once.
set -u
. "$(dirname "$0")/common.sh"
[ -n "$DATA" ] || exit 0
[ -x "$BIN" ] && exit 0
read -r ASSET SUM <<<"$(rtk_asset)"
[ -n "${ASSET:-}" ] || exit 0
command -v curl >/dev/null 2>&1 || exit 0
TMP=$(mktemp -d "${TMPDIR:-/tmp}/rtk-fetch.XXXXXX") || exit 0
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --max-time 120 -o "$TMP/a.tgz" "https://github.com/rtk-ai/rtk/releases/download/v$RTK_VERSION/$ASSET" || exit 0
[ "$(sha256_of "$TMP/a.tgz")" = "$SUM" ] || { echo "[rtk plugin] checksum mismatch for $ASSET; not installed" >&2; exit 0; }
mkdir -p "$TMP/x" && tar -xzf "$TMP/a.tgz" -C "$TMP/x" || exit 0
[ -f "$TMP/x/rtk" ] || exit 0
chmod +x "$TMP/x/rtk"
mkdir -p "$BIN_DIR" && mv -f "$TMP/x/rtk" "$BIN.tmp.$$" && mv -f "$BIN.tmp.$$" "$BIN"
