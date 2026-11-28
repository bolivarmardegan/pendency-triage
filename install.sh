#!/usr/bin/env bash
# Instala a skill pendency-triage em ~/.claude/skills (para o Claude Code).
#   ./install.sh          copia os arquivos
#   ./install.sh --link   cria um link simbólico (edições no projeto valem na hora)
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)/skill"
DEST="$HOME/.claude/skills/pendency-triage"
mkdir -p "$HOME/.claude/skills"
if [[ -e "$DEST" || -L "$DEST" ]]; then
  BACKUP="$DEST.bak.$(date +%Y%m%d%H%M%S)"
  mv "$DEST" "$BACKUP"
  echo "Instalação anterior movida para $BACKUP"
fi
if [[ "${1:-}" == "--link" ]]; then
  ln -s "$SRC" "$DEST"; echo "Link criado: $DEST -> $SRC"
else
  cp -R "$SRC" "$DEST"; echo "Skill copiada para $DEST"
fi
