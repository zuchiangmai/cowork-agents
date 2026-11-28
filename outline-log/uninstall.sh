#!/usr/bin/env bash
# Remove outline-log for the current user.
#   ./uninstall.sh           stop the schedule, remove the hook and the program
#   ./uninstall.sh --purge   also delete config, progress, local transcripts and snapshots
# The API key (macOS Keychain item "outline-log" or ~/.config/outline-log/api_key) is left alone.
set -euo pipefail
if [ "$(uname -s)" = Darwin ] && xcode-select -p >/dev/null 2>&1 && [ -x /usr/bin/python3 ]; then
  PY=/usr/bin/python3
else
  PY="$(command -v python3)"
fi
SCRIPT="$HOME/.local/share/outline-log/outline_log.py"

if [ -f "$SCRIPT" ]; then
  "$PY" "$SCRIPT" schedule disable || true
  "$PY" "$SCRIPT" uninstall-hook || true
  rm -f "$SCRIPT"
  rmdir "$HOME/.local/share/outline-log" 2>/dev/null || true
fi

if [ "${1:-}" = "--purge" ]; then
  rm -rf "$HOME/.local/state/outline-log"
  rm -f "$HOME/.config/outline-log/config.json"
  echo "purged state and config"
fi
echo "outline-log removed. SpecStory and the global .specstory/ gitignore entry were kept."
