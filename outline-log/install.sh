#!/usr/bin/env bash
# Install outline-log for the current user (macOS or Linux). Safe to run again.
#
#   ./install.sh --outline-url https://YOUR-WORKSPACE.getoutline.com [--no-hook]
#
# What it does:
#   1. checks prerequisites (python3 >= 3.9, git; installs SpecStory with Homebrew if missing)
#   2. copies outline_log.py to ~/.local/share/outline-log/
#   3. creates ~/.config/outline-log/config.json   (only if it does not exist yet)
#   4. adds .specstory/ to your global gitignore     (only if missing)
#   5. adds the Claude Code SessionStart hook        (only if missing; skip with --no-hook)
# It does NOT store an API key and does NOT enable the schedule: see docs/3-install-outline-log.md.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.local/share/outline-log"
CONFIG="$HOME/.config/outline-log/config.json"
OUTLINE_URL="${OUTLINE_URL:-}"
HOOK=1

while [ $# -gt 0 ]; do
  case "$1" in
    --outline-url) OUTLINE_URL="$2"; shift 2 ;;
    --no-hook) HOOK=0; shift ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

say()  { printf '\033[1m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[33mWARN\033[0m %s\n' "$*"; }
die()  { printf '\033[31mERROR\033[0m %s\n' "$*" >&2; exit 1; }

OS="$(uname -s)"
case "$OS" in Darwin|Linux) ;; *) die "unsupported OS: $OS (macOS and Linux only)";; esac

# --- 1. prerequisites -------------------------------------------------------
# On macOS prefer the system /usr/bin/python3 (stable path across Homebrew upgrades, which
# matters for the hook and for a Full Disk Access grant). Only when the Command Line Tools
# are present: otherwise /usr/bin/python3 pops up an installer dialog.
PY=""
if [ "$OS" = Darwin ] && xcode-select -p >/dev/null 2>&1 && [ -x /usr/bin/python3 ]; then
  PY=/usr/bin/python3
fi
[ -n "$PY" ] || PY="$(command -v python3 || true)"
[ -n "$PY" ] || die "python3 not found"
say "Python: $PY"
"$PY" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' || die "python3 >= 3.9 required"
command -v git >/dev/null || die "git not found"

SPECSTORY="$(command -v specstory || true)"
if [ -z "$SPECSTORY" ]; then
  if command -v brew >/dev/null; then
    say "installing SpecStory CLI with Homebrew"
    brew install specstoryai/tap/specstory
    SPECSTORY="$(command -v specstory)"
  else
    die "SpecStory CLI not found and Homebrew is not available. Install SpecStory (https://docs.specstory.com/integrations/terminal-coding-agents) or Homebrew (https://brew.sh), then re-run. See docs/3-install-outline-log.md step 0."
  fi
fi
say "SpecStory: $SPECSTORY ($("$SPECSTORY" version 2>/dev/null | head -1))"

CLAUDE="$(command -v claude || true)"
[ -n "$CLAUDE" ] || warn "claude (Claude Code) not found: it is the default summariser. Install it or change summarizer_cmd."

# --- 2. program ---------------------------------------------------------------
mkdir -p "$INSTALL_DIR"
cp "$HERE/outline_log.py" "$INSTALL_DIR/outline_log.py"
chmod +x "$INSTALL_DIR/outline_log.py"
say "installed $INSTALL_DIR/outline_log.py"

# --- 3. config (never overwritten) -------------------------------------------
if [ -f "$CONFIG" ]; then
  say "config exists, left unchanged: $CONFIG"
else
  [ -n "$OUTLINE_URL" ] || die "first install needs --outline-url https://YOUR-WORKSPACE.getoutline.com"
  if [ "$OS" = Darwin ]; then
    KEYCMD='security find-generic-password -s outline-log -a outline -w'
  else
    KEYCMD='cat ~/.config/outline-log/api_key'
  fi
  mkdir -p "$(dirname "$CONFIG")"
  OUTLINE_URL="$OUTLINE_URL" KEYCMD="$KEYCMD" SPECSTORY="$SPECSTORY" CLAUDE="${CLAUDE:-claude}" \
  "$PY" - "$HERE/config.example.json" "$CONFIG" <<'EOF'
import json, os, sys
cfg = json.load(open(sys.argv[1], encoding="utf-8"))
cfg["outline_url"] = os.environ["OUTLINE_URL"].rstrip("/")
cfg["api_key_command"] = os.environ["KEYCMD"]
cfg["specstory_path"] = os.environ["SPECSTORY"]
cfg["summarizer_cmd"][0] = os.environ["CLAUDE"]
with open(sys.argv[2], "w", encoding="utf-8") as f:
    json.dump(cfg, f, ensure_ascii=False, indent=2)
    f.write("\n")
EOF
  chmod 600 "$CONFIG"
  say "created $CONFIG"
fi

# --- 4. global gitignore ----------------------------------------------------
EXCLUDES="$(git config --global core.excludesFile || true)"
EXCLUDES="${EXCLUDES/#\~/$HOME}"
[ -n "$EXCLUDES" ] || EXCLUDES="${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore"
mkdir -p "$(dirname "$EXCLUDES")"; touch "$EXCLUDES"
if grep -qxE '/?\.specstory/?' "$EXCLUDES"; then
  say "global gitignore already ignores .specstory/"
else
  printf '\n# SpecStory local session exports (raw transcripts, never commit)\n.specstory/\n' >> "$EXCLUDES"
  say "added .specstory/ to $EXCLUDES"
fi

# --- 5. Claude Code hook ----------------------------------------------------
if [ "$HOOK" = 1 ] && [ -n "$CLAUDE" ]; then
  "$PY" "$INSTALL_DIR/outline_log.py" install-hook --python "$PY"
fi

cat <<EOF

Installed. Next steps (docs/3-install-outline-log.md):
  1. HUMAN: create an Outline API key and store it (never paste it into an agent chat)
  2. add repos:   $PY $INSTALL_DIR/outline_log.py discover ~/path/to/your/code
  3. check:       $PY $INSTALL_DIR/outline_log.py check
  4. preview:     $PY $INSTALL_DIR/outline_log.py run --dry-run --force
  5. HUMAN: review the preview, then enable the schedule:
                  $PY $INSTALL_DIR/outline_log.py schedule enable
EOF
