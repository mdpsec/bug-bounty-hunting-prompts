#!/usr/bin/env bash
# Copy the skills into an agent's skills directory.
#
#   ./install.sh claude        ${CLAUDE_CONFIG_DIR:-~/.claude}/skills
#   ./install.sh codex         ${CODEX_HOME:-~/.codex}/skills
#   ./install.sh <dir>         any agent that reads <dir>/<skill>/SKILL.md
#
# Claude Code and Codex can also install the plugin directly. See README.md.
# Reinstalling replaces only skill folders this script installed earlier,
# including local edits to them, and removes ones the pack no longer ships.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
MARKER=".installed-by-bug-bounty-hunting-prompts"

case "${1:-}" in
  claude) DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
  codex)  DEST="${CODEX_HOME:-$HOME/.codex}/skills" ;;
  ""|-h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *)      DEST="$1" ;;
esac

[ -d "$SRC" ] || { echo "ERROR: $SRC not found. Run from a clone of this repository." >&2; exit 1; }
mkdir -p "$DEST"

# Check every destination before changing any.
for skill in "$SRC"/*/; do
  name="$(basename "$skill")"
  if [ -e "$DEST/$name" ] && [ ! -f "$DEST/$name/$MARKER" ]; then
    echo "ERROR: $DEST/$name exists and was not installed by this script. Not touching it." >&2
    exit 1
  fi
done

for skill in "$SRC"/*/; do
  name="$(basename "$skill")"
  rm -rf "${DEST:?}/$name"
  cp -R "$skill" "$DEST/$name"
  touch "$DEST/$name/$MARKER"
  echo "installed $name"
done

# Remove skills this script installed earlier that the pack no longer ships.
for old in "$DEST"/*/; do
  [ -f "$old/$MARKER" ] || continue
  name="$(basename "$old")"
  [ -d "$SRC/$name" ] && continue
  rm -rf "${DEST:?}/$name"
  echo "removed $name (no longer in the pack)"
done

echo "Done: $(ls -d "$SRC"/*/ | wc -l | tr -d ' ') skills in $DEST. Start a new agent session to load them."
