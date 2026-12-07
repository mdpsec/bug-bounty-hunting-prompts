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
command -v python3 >/dev/null || { echo "ERROR: python3 is required to check the plugin manifests" >&2; exit 1; }
if ! version="$(python3 - "$ROOT" <<'PY'
import json, re, sys
root = sys.argv[1]
errors = []
def load(path):
    try:
        with open(f"{root}/{path}") as f:
            return json.load(f)
    except (OSError, ValueError) as e:
        errors.append(f"{path}: {e}")
        return {}
claude, portable = load(".claude-plugin/plugin.json"), load("plugin.json")
claude_mkt, codex_mkt = load(".claude-plugin/marketplace.json"), load(".agents/plugins/marketplace.json")
name, version = claude.get("name"), claude.get("version", "")
if portable.get("name") != name:
    errors.append("plugin.json and .claude-plugin/plugin.json names differ")
if portable.get("version") != version:
    errors.append("plugin.json and .claude-plugin/plugin.json versions differ")
if not re.fullmatch(r"\d+\.\d+\.\d+", version):
    errors.append(f".claude-plugin/plugin.json version '{version}' is not x.y.z")
if claude_mkt.get("name") != codex_mkt.get("name"):
    errors.append("the two marketplace.json files have different names")
for path, mkt in ((".claude-plugin/marketplace.json", claude_mkt), (".agents/plugins/marketplace.json", codex_mkt)):
    entries = [e for e in mkt.get("plugins", []) if e.get("name") == name]
    if not entries:
        errors.append(f"{path} does not list plugin '{name}'")
    for e in entries:
        if "version" in e:
            errors.append(f"{path} sets a version on '{name}'. Keep versions in the plugin.json files only")
        if mkt is codex_mkt:
            policy = e.get("policy", {})
            if not policy.get("installation") or not policy.get("authentication") or not e.get("category"):
                errors.append(f"{path} entry '{name}' needs policy.installation, policy.authentication and category")
for e in errors:
    print(f"ERROR: {e}", file=sys.stderr)
print(version)
sys.exit(1 if errors else 0)
PY
)"; then
  fail=1
fi

[ "$fail" -eq 0 ] || exit 1
[ "$CHECK" -eq 1 ] && echo "skills and manifests in sync (v$version)" || echo "skills synced (v$version)"
