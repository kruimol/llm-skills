#!/usr/bin/env bash
# Symlink these skills + AGENTS.md into coding agents.
#
#   ./install.sh                      # Claude Code (~/.claude)
#   ./install.sh --skills-dir DIR     # also link skills into DIR (other agents)
#   ./install.sh --agents-file FILE   # also link AGENTS.md to FILE (other agents)
#   ./install.sh --uninstall          # remove links this script created
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
IMPORT_LINE="@$REPO/AGENTS.md"

skills_dirs=("$CLAUDE_DIR/skills")
agents_files=()
uninstall=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skills-dir) skills_dirs+=("$2"); shift 2 ;;
    --agents-file) agents_files+=("$2"); shift 2 ;;
    --uninstall) uninstall=1; shift ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
done

link() { # link <source> <target>
  local src="$1" dst="$2"
  if [[ -L "$dst" ]]; then
    ln -sfn "$src" "$dst"
  elif [[ -e "$dst" ]]; then
    echo "skip  $dst (exists and is not a symlink; move it away to use this repo's version)"
    return
  else
    ln -s "$src" "$dst"
  fi
  echo "link  $dst -> $src"
}

unlink_if_ours() {
  local dst="$1"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$REPO"/* ]]; then
    rm "$dst"; echo "rm    $dst"
  fi
}

for dir in "${skills_dirs[@]}"; do
  mkdir -p "$dir"
  for skill in "$REPO"/skills/*/; do
    name="$(basename "$skill")"
    if (( uninstall )); then unlink_if_ours "$dir/$name"; else link "${skill%/}" "$dir/$name"; fi
  done
done

for f in "${agents_files[@]}"; do
  mkdir -p "$(dirname "$f")"
  if (( uninstall )); then unlink_if_ours "$f"; else link "$REPO/AGENTS.md" "$f"; fi
done

# Claude Code reads CLAUDE.md, not AGENTS.md: import it with one line.
touch "$CLAUDE_MD"
if (( uninstall )); then
  grep -vxF "$IMPORT_LINE" "$CLAUDE_MD" > "$CLAUDE_MD.tmp" || true
  mv "$CLAUDE_MD.tmp" "$CLAUDE_MD"
  echo "removed import from $CLAUDE_MD"
elif ! grep -qxF "$IMPORT_LINE" "$CLAUDE_MD"; then
  printf '\n%s\n' "$IMPORT_LINE" >> "$CLAUDE_MD"
  echo "added import to $CLAUDE_MD"
else
  echo "ok    $CLAUDE_MD already imports AGENTS.md"
fi
