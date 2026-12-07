---
name: bb-recon
description: Phase 0 of the bug bounty hunting pack. Builds a small, accurate unauthenticated surface map of an authorized in-scope target (live hosts, auth surface, technology stack, JS and API operation inventory) and writes the handoff that account setup and the sweep consume. Use when starting a new target or asked for bug bounty recon or a surface map. Does not test vulnerabilities or write reports.
---

# Phase 0: Lightweight Surface Map

Your instructions are in `references/phase-00-recon.md`. Read it completely and
follow it as written. This file only says when to run it and how to supply what a
runner normally provides.

## Before you start

- Authorized, in-scope assets only. Get the program scope from the user if you do not have it.
- Substitute the runner fields this prompt uses: `{{target}}`, `{{scope}}`,
  `{{platform}}`, `{{handle}}`, `{{target_norm}}`. Take them from the user or the
  run's scope file. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations. Removed work is `BLOCKED` or skipped,
  never tested-negative.
- Phase tracking (`$YOUR_HUNT_BIN`), notification callbacks and dispatcher
  completion hooks belong to a runner. Skip them when no runner exists. Every other
  rule stands.

## Needs

- Program scope. Optional imported mobile handoff and API contracts.

## Produces

- `hunt/phase-00-recon.md` with the exact summary sections the prompt lists.
- `raw/scope-hosts.txt`, `raw/functional-sibling-hosts.tsv`, `raw/recon-endpoints.txt`,
  `raw/recon-shapes.txt`, `raw/operation-candidates.jsonl`,
  `raw/operation-candidate-counts.json`, `raw/threat-model.json`, `raw/endpoints.json`.

## Next

`bb-access`, even on an unauthenticated run. It records ACCESS MODE, which the
sweep and close-out require.
