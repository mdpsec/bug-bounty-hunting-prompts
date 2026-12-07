#!/usr/bin/env bash
# Copy the skills into an agent's skills directory.
#
#   ./install.sh claude          ${CLAUDE_CONFIG_DIR:-~/.claude}/skills
#   ./install.sh codex           ~/.agents/skills (current Codex user skills)
#   ./install.sh codex-legacy    ${CODEX_HOME:-~/.codex}/skills (older Codex)
#   ./install.sh <dir>           any agent that reads <dir>/<skill>/SKILL.md
#   ./install.sh --remove <target>   remove skills this script installed there
#
# Claude Code and Codex can also install the plugin directly. See README.md.
# Reinstalling replaces only skill folders this script installed earlier,
# including local edits to them, and removes ones the pack no longer ships.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
MARKER=".installed-by-bug-bounty-hunting-prompts"
CODEX_DIR="$HOME/.agents/skills"
CODEX_LEGACY_DIR="${CODEX_HOME:-$HOME/.codex}/skills"

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; }

resolve() {
  case "$1" in
    claude)       echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
    codex)        echo "$CODEX_DIR" ;;
    codex-legacy) echo "$CODEX_LEGACY_DIR" ;;
    *)            echo "$1" ;;
  esac
}

# Physical path of $1 when it exists, else $1 without trailing slashes.
canon() { if [ -d "$1" ]; then (cd "$1" && pwd -P); else printf '%s\n' "${1%/}"; fi; }

# Skill folders under $1 that this script installed.
owned() {
  for d in "$1"/*/; do
    [ -f "$d/$MARKER" ] && basename "$d"
  done
  return 0
}

case "${1:-}" in
  ""|-h|--help) usage; exit 0 ;;
  --remove)
    [ -n "${2:-}" ] || { usage; exit 2; }
    DEST="$(resolve "$2")"
    found=0
    for name in $(owned "$DEST"); do
      rm -rf "${DEST:?}/$name"
      echo "removed $name"
      found=1
    done
    [ "$found" -eq 1 ] || echo "Nothing installed by this script in $DEST."
    exit 0
    ;;
esac

case "$1" in
  -*) echo "ERROR: unknown option $1" >&2; usage; exit 2 ;;
esac
DEST="$(resolve "$1")"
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
for name in $(owned "$DEST"); do
  [ -d "$SRC/$name" ] && continue
  rm -rf "${DEST:?}/$name"
  echo "removed $name (no longer in the pack)"
done

echo "Done: $(ls -d "$SRC"/*/ | wc -l | tr -d ' ') skills in $DEST. Start a new agent session to load them."

# Codex reads both its current and legacy folders and shows same-name skills twice.
here="$(canon "$DEST")"; current="$(canon "$CODEX_DIR")"; legacy="$(canon "$CODEX_LEGACY_DIR")"
other=""
if [ "$current" != "$legacy" ]; then
  case "$here" in
    "$current") other="$CODEX_LEGACY_DIR"; flag=codex-legacy ;;
    "$legacy")  other="$CODEX_DIR"; flag=codex ;;
  esac
fi
if [ -n "$other" ] && [ -n "$(owned "$other")" ]; then
  echo "NOTE: Codex also reads $other, which holds another copy of these skills."
  echo "      Remove it so each skill appears once: ./install.sh --remove $flag"
fi
