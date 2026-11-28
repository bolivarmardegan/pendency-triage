#!/usr/bin/env bash
# scan.sh — varre um projeto em busca de marcadores de pendência (TODO, FIXME, ...)
# Saída: uma linha por marcador no formato  arquivo:linha:texto  (caminho relativo ao projeto)
#
# Uso:
#   scan.sh [caminho] [--only TODO,FIXME] [--exclude dir1,dir2]
#
# Exemplos:
#   scan.sh                          # projeto atual
#   scan.sh ~/PROJETOS/outro-app     # outro projeto
#   scan.sh . --only FIXME,HACK      # só alguns tipos
#
# Ao final imprime (em stderr) um resumo com a contagem por tipo.

set -euo pipefail

MARKERS_DEFAULT="TODO,FIXME,HACK,XXX,BUG,OPTIMIZE,REVIEW,DEPRECATED,NOTE"
TARGET="."
MARKERS="$MARKERS_DEFAULT"
EXTRA_EXCLUDES=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only)    MARKERS="${2:?--only requer uma lista, ex: TODO,FIXME}"; shift 2 ;;
    --exclude) EXTRA_EXCLUDES="${2:?--exclude requer uma lista de diretórios}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    -*)        echo "Opção desconhecida: $1" >&2; exit 2 ;;
    *)         TARGET="$1"; shift ;;
  esac
done

if [[ ! -d "$TARGET" ]]; then
  echo "Erro: diretório não encontrado: $TARGET" >&2
  exit 1
fi

cd "$TARGET"

# Normaliza a lista de marcadores: "todo, fixme" -> "TODO|FIXME"
ALT=$(echo "$MARKERS" | tr '[:lower:]' '[:upper:]' | tr -d ' ' | tr ',' '|')

# Marcador precedido por um token de comentário de linguagens comuns:
#   //  #  /*  *  <!--  --  ;  %  '  REM
# e seguido de não-palavra (evita casar "TODOS", "NOTEBOOK", etc.).
PATTERN="(//|#|/\*|^[[:space:]]*\*|<!--|--|;|%|'|REM)[[:space:]]*(@)?(${ALT})([^A-Za-z0-9_]|$)"

EXCLUDE_DIRS=(.git .svn .hg node_modules vendor dist build out target coverage
  .next .nuxt .cache .venv venv env __pycache__ .idea .vscode .gradle Pods
  .terraform .turbo bower_components)
if [[ -n "$EXTRA_EXCLUDES" ]]; then
  IFS=',' read -r -a extra <<< "$EXTRA_EXCLUDES"
  EXCLUDE_DIRS+=("${extra[@]}")
fi

ARGS=(-rnIE)
for d in "${EXCLUDE_DIRS[@]}"; do ARGS+=("--exclude-dir=$d"); done
ARGS+=(--exclude='*.min.js' --exclude='*.min.css' --exclude='*.map'
  --exclude='*.lock' --exclude='package-lock.json' --exclude='yarn.lock'
  --exclude='pnpm-lock.yaml' --exclude='*.svg')

RESULTS=$(command grep "${ARGS[@]}" -e "$PATTERN" . 2>/dev/null | sed 's|^\./||' || true)

if [[ -z "$RESULTS" ]]; then
  echo "Nenhum marcador encontrado em $(pwd) (tipos: ${ALT//|/, })." >&2
  exit 0
fi

# Corta linhas muito longas (ex.: código minificado não excluído)
echo "$RESULTS" | cut -c1-400

# Resumo em stderr
{
  echo ""
  echo "== Resumo ($(pwd)) =="
  echo "Total: $(echo "$RESULTS" | wc -l | tr -d ' ')"
  echo "$RESULTS" | command grep -oE "(${ALT})([^A-Za-z0-9_]|$)" \
    | command grep -oE "(${ALT})" | sort | uniq -c | sort -rn
  echo "Arquivos com mais marcadores:"
  echo "$RESULTS" | cut -d: -f1 | sort | uniq -c | sort -rn | head -10
} >&2
