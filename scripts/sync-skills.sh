#!/usr/bin/env bash
# Copy the canonical phase prompts into each skill so every skill folder is
# self-contained. Agents such as Codex install one skill folder at a time, so a
# skill cannot reach ../../phases at runtime.
#
#   scripts/sync-skills.sh          write the copies
#   scripts/sync-skills.sh --check  fail if a copy is stale, a skill is malformed,
#                                   or the plugin manifests disagree
#
# phases/ and ADAPTATION.md are the source of truth. Never edit the copies under
# skills/*/references/ or skills/*/ADAPTATION.md by hand.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHECK=0
case "${1:-}" in
  "") ;;
  --check) CHECK=1 ;;
  *) echo "usage: scripts/sync-skills.sh [--check]" >&2; exit 2 ;;
esac

# skill name -> phase prompts it carries, in reading order
SKILLS=(
  "bb-hunt:"
  "bb-recon:phase-00-recon.md"
  "bb-access:phase-01-access.md"
  "bb-sweep:phase-02-sweep.md"
  "bb-closeout:phase-03-closeout.md"
  "bb-browser-walk:phase-04a-scope.md phase-04b-browser-walk.md"
  "bb-critical-hunt:phase-05a-scope.md phase-05b-critical.md"
  "bb-triage:phase-06-triage.md"
  "bb-validate-escalate:phase-07-validate-escalate.md"
  "bb-verify-escalate:phase-08-verify-escalate.md"
  "bb-pre-gate-escalation:phase-08a-independent-escalation.md"
  "bb-triage-gate:phase-09-triage-gate.md"
  "bb-duplicate-check:phase-10-self-duplicate-check.md"
)

fail=0
err() { echo "ERROR: $*" >&2; fail=1; }

# src dest: copy, or in --check mode compare
put() {
  if [ "$CHECK" -eq 1 ]; then
    cmp -s "$1" "$2" || err "${2#"$ROOT"/} is stale. Run scripts/sync-skills.sh"
  else
    mkdir -p "$(dirname "$2")"
    cp "$1" "$2"
  fi
}

known=" "
mapped_phases=" "
for entry in "${SKILLS[@]}"; do
  name="${entry%%:*}"
  phases="${entry#*:}"
  known+="$name "
  dir="$ROOT/skills/$name"
  [ -f "$dir/SKILL.md" ] || { err "skills/$name/SKILL.md is missing"; continue; }

  # ADAPTATION.md sits at the skill root so the phase files' ../ADAPTATION.md link resolves.
  put "$ROOT/ADAPTATION.md" "$dir/ADAPTATION.md"

  for p in $phases; do
    [ -f "$ROOT/phases/$p" ] || { err "phases/$p is missing"; continue; }
    put "$ROOT/phases/$p" "$dir/references/$p"
    mapped_phases+="$p "
  done

  # Remove copies of phases that this skill no longer carries.
  if [ -d "$dir/references" ]; then
    for f in "$dir"/references/*.md; do
      [ -e "$f" ] || continue
      case " $phases " in
        *" $(basename "$f") "*) ;;
        *) if [ "$CHECK" -eq 1 ]; then err "${f#"$ROOT"/} is not mapped to $name"; else rm -f "$f"; fi ;;
      esac
    done
  fi

  # Frontmatter: name matches folder, description present and within the Agent Skills limit.
  fm="$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}' "$dir/SKILL.md")"
  fm_name="$(printf '%s\n' "$fm" | sed -n 's/^name: *//p')"
  fm_desc="$(printf '%s\n' "$fm" | sed -n 's/^description: *//p')"
  [ "$fm_name" = "$name" ] || err "skills/$name/SKILL.md frontmatter name is '$fm_name'"
  [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] && [ "${#name}" -le 64 ] || err "skill name '$name' is not a valid skill name"
  [ -n "$fm_desc" ] || err "skills/$name/SKILL.md has no description"
  [ "${#fm_desc}" -le 1024 ] || err "skills/$name/SKILL.md description is ${#fm_desc} chars (max 1024)"
  # Plain YAML scalars break on ": " and " #". Keep descriptions parseable by strict YAML.
  case "$fm_desc" in
    *": "*|*" #"*) err "skills/$name/SKILL.md description contains ': ' or ' #' (invalid unquoted YAML)" ;;
  esac

  # Every bundled file SKILL.md names must exist.
  while read -r ref; do
    [ -e "$dir/$ref" ] || err "skills/$name/SKILL.md names missing file $ref"
  done < <(grep -oE 'references/[A-Za-z0-9._-]+\.md' "$dir/SKILL.md" | sort -u)
done

for d in "$ROOT"/skills/*/; do
  n="$(basename "$d")"
  case "$known" in
    *" $n "*) ;;
    *) err "skills/$n is not listed in scripts/sync-skills.sh" ;;
  esac
done

for p in "$ROOT"/phases/*.md; do
  case "$mapped_phases" in
    *" $(basename "$p") "*) ;;
    *) err "phases/$(basename "$p") is not carried by any skill" ;;
  esac
done

# Plugin manifests. Claude Code reads .claude-plugin/, Codex reads the root
# plugin.json and .agents/plugins/marketplace.json. Each agent reads its own
# version, so a release must bump both plugin.json files.
first() { sed -n "s/^ *\"$2\": *\"\([^\"]*\)\".*/\1/p" "$ROOT/$1" 2>/dev/null | head -1; }
for f in plugin.json .claude-plugin/plugin.json .claude-plugin/marketplace.json .agents/plugins/marketplace.json; do
  [ -f "$ROOT/$f" ] || err "$f is missing"
done
plugin_name="$(first .claude-plugin/plugin.json name)"
version="$(first .claude-plugin/plugin.json version)"
[ "$(first plugin.json name)" = "$plugin_name" ] || err "plugin.json and .claude-plugin/plugin.json names differ"
[ "$(first plugin.json version)" = "$version" ] || err "plugin.json and .claude-plugin/plugin.json versions differ"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || err ".claude-plugin/plugin.json version '$version' is not x.y.z"
[ "$(first .claude-plugin/marketplace.json name)" = "$(first .agents/plugins/marketplace.json name)" ] \
  || err "the two marketplace.json files have different names"
for f in .claude-plugin/marketplace.json .agents/plugins/marketplace.json; do
  grep -q "\"name\": *\"$plugin_name\"" "$ROOT/$f" 2>/dev/null || err "$f does not list plugin '$plugin_name'"
  grep -q '"version"' "$ROOT/$f" 2>/dev/null && err "$f sets a version. Keep versions in the plugin.json files only"
done

[ "$fail" -eq 0 ] || exit 1
[ "$CHECK" -eq 1 ] && echo "skills and manifests in sync (v$version)" || echo "skills synced (v$version)"
