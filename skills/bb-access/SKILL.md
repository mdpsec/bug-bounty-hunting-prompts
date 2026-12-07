---
name: bb-access
description: Phase 1 of the bug bounty hunting pack. Orchestrates researcher-owned test account setup on an authorized target, proves authenticated access, walks the authenticated surface with subagents, builds the resource graph, and sets ACCESS MODE (RICH, PARTIAL or UNAUTH) for the sweep. Use after recon on every run, including unauthenticated ones, because the sweep and close-out require the access contract and inputs it writes.
---

# Phase 1: Access

Your instructions are in `references/phase-01-access.md`. Read it completely and
follow it as written. This file only says when to run it and how to supply what a
runner normally provides.

## Before you start

- Authorized, in-scope assets only. Researcher-owned accounts and identities only.
  Never invent credentials.
- Substitute the runner fields this prompt uses: `{{target}}`, `{{scope}}`,
  `{{platform}}`, `{{handle}}`, `{{target_norm}}`. Take them from the user or the
  run's scope file. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations. This phase leans hardest on private
  integrations: browser profiles, traffic capture, mail, SMS, proxies and CAPTCHA
  handling. Removed work is `BLOCKED` or skipped, never tested-negative.
- Phase tracking (`$YOUR_HUNT_BIN`), notification callbacks and dispatcher
  completion hooks belong to a runner. Skip them when no runner exists. The CAPTCHA
  user-intervention rule still applies: ask the user directly.

## Needs

- `hunt/phase-00-recon.md` (Auth Surface), `raw/scope-hosts.txt`,
  `raw/recon-endpoints.txt`, `raw/operation-candidates.jsonl`.
- An empty run-local accounts ledger (`$YOUR_ACCOUNTS_FILE`).

## Produces

- `hunt/phase-01-access.md` with `## ACCESS MODE` first, `hunt/account-creation-process.md`.
- `sensitive/SENSITIVE-FINDINGS.md` account entries, `raw/auth-a.json`,
  `raw/auth-b.json`, `raw/resource-graph.json`, authenticated route coverage.
- Held browser profiles. Do not release them; `bb-closeout` does.

UNAUTH is not failure. Every outcome continues to Phase 2.

When the researcher decides up front that no accounts will be created, skip
account creation, provisioning and the authenticated walk (Steps 2 to 9). Still:

- Write `raw/resource-graph.json` with every canonical category from Step 6
  assessed and no objects, citing the no-account decision.
- Run Step 10 with `ACCESS_MODE=UNAUTH`: its UNAUTH block (merged and auth-only
  endpoint lists, `raw/tier1-hosts.txt`), the resource-graph stamp and validation,
  and the threat-model refresh.
- Write `hunt/phase-01-access.md` with `## ACCESS MODE` followed by `UNAUTH`, and
  state the decision under `## Blockers`.

The sweep and close-out read all of these.

## Next

`bb-sweep`.
