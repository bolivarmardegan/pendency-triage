#!/usr/bin/env bash
# scan.sh — scans a project for pending-work markers (TODO, FIXME, ...)
# Output: one line per marker in the format  file:line:text  (path relative to the project)
#
# Usage:
#   scan.sh [path] [--only TODO,FIXME] [--exclude dir1,dir2]
#
# Examples:
#   scan.sh                          # current project
#   scan.sh ~/projects/other-app     # another project
#   scan.sh . --only FIXME,HACK      # only some types
#
# At the end it prints (to stderr) a summary with the count per type.

set -euo pipefail

MARKERS_DEFAULT="TODO,FIXME,HACK,XXX,BUG,OPTIMIZE,REVIEW,DEPRECATED,NOTE"
TARGET="."
MARKERS="$MARKERS_DEFAULT"
EXTRA_EXCLUDES=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only)    MARKERS="${2:?--only requires a list, e.g. TODO,FIXME}"; shift 2 ;;
    --exclude) EXTRA_EXCLUDES="${2:?--exclude requires a list of directories}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    -*)        echo "Unknown option: $1" >&2; exit 2 ;;
    *)         TARGET="$1"; shift ;;
  esac
done

if [[ ! -d "$TARGET" ]]; then
  echo "Error: directory not found: $TARGET" >&2
  exit 1
fi

cd "$TARGET"

# Normalize the marker list: "todo, fixme" -> "TODO|FIXME"
ALT=$(echo "$MARKERS" | tr '[:lower:]' '[:upper:]' | tr -d ' ' | tr ',' '|')

# Marker preceded by a comment token from common languages:
#   //  #  /*  *  <!--  --  ;  %  '  REM
# and followed by a non-word character (avoids matching "TODOS", "NOTEBOOK", etc.).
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
  echo "No markers found in $(pwd) (types: ${ALT//|/, })." >&2
  exit 0
fi

# Truncate very long lines (e.g. minified code that was not excluded)
echo "$RESULTS" | cut -c1-400

# Summary to stderr
{
  echo ""
  echo "== Summary ($(pwd)) =="
  echo "Total: $(echo "$RESULTS" | wc -l | tr -d ' ')"
  echo "$RESULTS" | command grep -oE "(${ALT})([^A-Za-z0-9_]|$)" \
    | command grep -oE "(${ALT})" | sort | uniq -c | sort -rn
  echo "Files with the most markers:"
  echo "$RESULTS" | cut -d: -f1 | sort | uniq -c | sort -rn | head -10
} >&2
