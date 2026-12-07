---
name: bb-closeout
description: Phase 3 of the bug bounty hunting pack. Audits sweep coverage against the class matrix, checks that sweep reports are well-formed, confirms or reruns the chaining stage, writes RECON-NOTES.md and the close-out ledger for later goal cycles, and releases browser profiles and listeners. Use right after the sweep. Does not hunt and does not triage.
---

# Phase 3: Close-out

Your instructions are in `references/phase-03-closeout.md`. Read it completely and
follow it as written. This file only says when to run it and how to supply what a
runner normally provides.

## Before you start

- Authorized, in-scope assets only. No new testing and nothing destructive. Cleanup
  stops or releases only what this run owns.
- Substitute the runner fields this prompt uses: `{{target}}`, `{{scope}}`,
  `{{platform}}`, `{{handle}}`, `{{target_norm}}`. Take them from the user or the
  run's scope file. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations.
- Phase tracking (`$YOUR_HUNT_BIN`), notification callbacks and dispatcher
  completion hooks belong to a runner. Skip them when no runner exists. Every other
  rule stands.

## Needs

- The Phase 2 outputs: endpoint catalog, class eligibility, `reports/`, `hunt/`,
  `raw/leads.jsonl`, held Phase 1 browser profiles.

## Produces

- `hunt/RECON-NOTES.md`: untested Tier 1 shapes, pending classes, blocked retries,
  partial findings, chains not attempted.
- The close-out ledger, with coverage, report health and cleanup.
- Released browser profiles and stopped listeners.

## Next

Goal cycles: `bb-browser-walk` and `bb-critical-hunt`. Then `bb-triage`.
