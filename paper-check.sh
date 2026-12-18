#!/usr/bin/env bash
# Install the project checker. Prefer the adjacent reviewed check.sh; use the
# configured remote URL only when this installer is run without the project files.
set -euo pipefail

INSTALL_PATH="${INSTALL_PATH:-/usr/bin/paper-check}"
CHECK_URL="${CHECK_URL:-https://raw.githubusercontent.com/codexchangee/rhel10-exam-env-setup-all/refs/heads/main/check.sh}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_CHECKER="$SCRIPT_DIR/check.sh"
TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "ERROR: Run this installer as root (sudo $0)." >&2
  exit 1
fi

if [[ -f "$LOCAL_CHECKER" ]]; then
  echo "[paper-check] Installing reviewed local checker..."
  install -m 0755 "$LOCAL_CHECKER" "$TMP_FILE"
else
  command -v curl >/dev/null 2>&1 || { echo "ERROR: curl is required when check.sh is not alongside this installer." >&2; exit 1; }
  echo "[paper-check] Downloading checker from $CHECK_URL..."
  curl -fsSL "$CHECK_URL" -o "$TMP_FILE"
fi

bash -n "$TMP_FILE"
install -D -m 0755 "$TMP_FILE" "$INSTALL_PATH"

if [[ -x "$INSTALL_PATH" ]]; then
  echo "[paper-check] Installed successfully at $INSTALL_PATH"
  echo "Run: paper-check"
else
  echo "[paper-check] Installation failed" >&2
  exit 1
fi
