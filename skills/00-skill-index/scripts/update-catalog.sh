#!/bin/sh
# Scan installed SKILL.md files on disk and write references/catalog.md.
# Usage:
#   sh update-catalog.sh [--skills-dir <dir>] [--project <repo-root>] [--out <file>]
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
SKILLS_DIR=""
PROJECT_ROOT=""
OUTPUT_PATH="$SKILL_ROOT/references/catalog.md"

while [ $# -gt 0 ]; do
  case "$1" in
    --skills-dir) SKILLS_DIR="$2"; shift 2 ;;
    --project)    PROJECT_ROOT="$2"; shift 2 ;;
    --out)        OUTPUT_PATH="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: sh update-catalog.sh [--skills-dir <dir>] [--project <repo-root>] [--out <file>]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [ -z "$SKILLS_DIR" ]; then
  if [ -d "$HOME/.gemini/config/skills" ]; then
    SKILLS_DIR="$HOME/.gemini/config/skills"
  else
    SKILLS_DIR=$(CDPATH= cd -- "$SKILL_ROOT/.." && pwd)
  fi
fi

mkdir -p "$(dirname "$OUTPUT_PATH")"
TMP_ROWS=$(mktemp)
trap 'rm -f "$TMP_ROWS"' EXIT

parse_skill() {
  scope="$1"
  file="$2"
  dir_name=$(basename "$(dirname "$file")")
  awk -v scope="$scope" -v fpath="$file" -v fallback="$dir_name" '
    BEGIN { in_fm=0; in_desc=0; name=fallback; desc="" }
    NR==1 && /^---[[:space:]]*$/ { in_fm=1; next }
    in_fm && /^---[[:space:]]*$/ { exit }
    in_fm {
      if ($0 ~ /^name:[[:space:]]*/) {
        in_desc=0
        val=$0; sub(/^name:[[:space:]]*/, "", val)
        gsub(/^["'\'']|["'\'']$/, "", val)
        name=val
        next
      }
      if ($0 ~ /^description:[[:space:]]*/) {
        val=$0; sub(/^description:[[:space:]]*/, "", val)
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", val)
        if (val == "" || val == ">" || val == ">-" || val == "|" || val == "|-") {
          in_desc=1
        } else {
          gsub(/^["'\'']|["'\'']$/, "", val)
          desc=val
          in_desc=0
        }
        next
      }
      if (in_desc) {
        if ($0 ~ /^[[:space:]]+/) {
          line=$0; gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
          if (line != "") desc = (desc == "" ? line : desc " " line)
        } else if ($0 !~ /^[[:space:]]*$/) {
          in_desc=0
        }
      }
    }
    END {
      if (name == "00-skill-index") exit
      gsub(/[[:space:]]+/, " ", desc)
      gsub(/\|/, "/", desc)
      if (length(desc) > 160) desc = substr(desc, 1, 157) "..."
      printf "| `%s` | %s | %s | `%s` |\n", name, scope, desc, fpath
    }
  ' "$file"
}

scan_dir() {
  scope="$1"
  base="$2"
  [ -d "$base" ] || return 0
  for d in "$base"/*; do
    [ -d "$d" ] || continue
    [ -f "$d/SKILL.md" ] || continue
    parse_skill "$scope" "$d/SKILL.md" >> "$TMP_ROWS"
  done
}

scan_dir "global" "$SKILLS_DIR"
if [ -n "$PROJECT_ROOT" ] && [ -d "$PROJECT_ROOT" ]; then
  scan_dir "project" "$PROJECT_ROOT/.agent/skills"
  scan_dir "project" "$PROJECT_ROOT/.agents/skills"
fi

COUNT=$(wc -l < "$TMP_ROWS" | tr -d ' ')
NOW=$(date "+%Y-%m-%d %H:%M:%S")

{
  echo "# Installed Skills Catalog"
  echo ""
  echo "- **Updated**: $NOW"
  echo "- **Total Tracked Skills** (excluding \`00-skill-index\`): $COUNT"
  echo "- **Usage**: Read the \`SKILL.md\` path listed below after the user confirms they want to use a skill."
  echo ""
  echo "| Skill | Scope | Description | Path |"
  echo "|---|---|---|---|"
  cat "$TMP_ROWS"
} > "$OUTPUT_PATH"

echo "CATALOG_UPDATED=$OUTPUT_PATH"
echo "TRACKED_SKILLS=$COUNT"
