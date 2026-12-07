---
name: bb-browser-walk
description: Phase 4 of the bug bounty hunting pack, an optional goal cycle. Loads the full program scope, then walks an authorized target in one logged-in Chrome session end to end, hunting browser-driven bugs (UI-reachable IDOR and access control, OAuth/SAML/SSO flows, DOM XSS, postMessage, CSRF, uploads) and filing a report for every confirmed Medium or above. Use after close-out when a browser-focused pass is wanted.
---

# Phase 4: Authenticated browser walk

This phase has two prompts. Read both completely, in order:

1. `references/phase-04a-scope.md`: scope context. Substitute the fields, hold the
   scope, take no action. Its closing line says to wait for the next prompt. That
   next prompt is step 2. Do not stop and wait for the user.
2. `references/phase-04b-browser-walk.md`: the task. Follow it as written.

The task opens with a `/goal` line. If your agent supports goals, set it.
Otherwise treat it as the objective and the prompt's stop condition as the stop
condition. Without a runner, agree a time or budget limit with the researcher
before starting. Reaching it ends the phase: start no new angle, file what is
confirmed, release the browser and stop.

## Before you start

- Authorized, in-scope assets only. Researcher-owned accounts from `sensitive/`.
- Substitute the runner fields these prompts use: `{{target_display}}` and
  `{{scope_full}}` (the complete scope, in and out). Take them from the user or the
  run's scope file. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations. Without a browser, skip this phase and
  record it as skipped, not tested.
- Phase tracking, notification callbacks and dispatcher completion hooks belong to
  a runner. Skip them when no runner exists. Every other rule stands.

## Needs

- Close-out handoff: `hunt/RECON-NOTES.md`, `raw/scope-hosts.txt`,
  `raw/endpoints.json`, test accounts in `sensitive/`.

## Produces

- `hunt/` angle files, browser evidence under `raw/`, `reports/REPORT-NN.md` for
  every confirmed Medium or above.

## Next

`bb-critical-hunt` or `bb-triage`.
