# Shared by the hook scripts. RTK release pinned here; change version and hashes together.
RTK_VERSION=1.4.0
DATA="${CLAUDE_PLUGIN_DATA:-}"
BIN_DIR="$DATA/rtk-$RTK_VERSION"
BIN="$BIN_DIR/rtk"

# Prints the release asset for this machine and its SHA-256, or nothing.
rtk_asset() {
  case "$(uname -s)-$(uname -m)" in
    Darwin-arm64)  echo "rtk-oss-aarch64-apple-darwin.tar.gz a8914701b8b7406924b48f2427e819c79fc6e0a56c7f4ef871301cf4fe1b56cc" ;;
    Darwin-x86_64) echo "rtk-oss-x86_64-apple-darwin.tar.gz 30c5fb9f9a72008fc0b66788035157cce4d8ff27e8d48bc52ce135fdcc5a615e" ;;
    Linux-x86_64)  echo "rtk-oss-x86_64-unknown-linux-musl.tar.gz 73a40ba6c7a1c4d2dc92f59976dfb043203e52d714d20efc906297a254a7a838" ;;
    Linux-aarch64|Linux-arm64) echo "rtk-oss-aarch64-unknown-linux-musl.tar.gz 0e36be83aaffe3e7d035547b5c7bd496c27c9b1d0956353ed47fcae39f9f3f08" ;;
  esac
}

sha256_of() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1
  elif command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  fi
}
