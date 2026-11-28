#!/usr/bin/env bash
# Installs the pendency-triage skill into ~/.claude/skills (for Claude Code).
#   ./install.sh          copy the files
#   ./install.sh --link   create a symlink (edits in the project take effect immediately)
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)/skill"
DEST="$HOME/.claude/skills/pendency-triage"
mkdir -p "$HOME/.claude/skills"
if [[ -e "$DEST" || -L "$DEST" ]]; then
  BACKUP="$DEST.bak.$(date +%Y%m%d%H%M%S)"
  mv "$DEST" "$BACKUP"
  echo "Previous installation moved to $BACKUP"
fi
if [[ "${1:-}" == "--link" ]]; then
  ln -s "$SRC" "$DEST"; echo "Symlink created: $DEST -> $SRC"
else
  cp -R "$SRC" "$DEST"; echo "Skill copied to $DEST"
fi
