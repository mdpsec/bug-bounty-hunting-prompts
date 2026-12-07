---
name: bb-critical-hunt
description: Phase 5 of the bug bounty hunting pack, the critical-impact goal cycle. Loads the full program scope, then hunts an authorized target for new critical bugs. One serial authenticated browser walk drives discovery while up to 3-4 background subagents dig stateless server-side leads (SSRF, injection, infra, uploads, API business logic). Reports every confirmed Medium or above. Use after close-out when hunting for critical findings.
---

# Phase 5: Critical-impact hunt

This phase has two prompts. Read both completely, in order:

1. `references/phase-05a-scope.md`: scope context. Substitute the fields, hold the
   scope, take no action. Its closing line says to wait for the next prompt. That
   next prompt is step 2. Do not stop and wait for the user.
2. `references/phase-05b-critical.md`: the task. Follow it as written.

The task opens with a `/goal` line. If your agent supports goals, set it.
Otherwise treat it as the objective and the prompt's stop condition as the stop
condition. The prompt says to continue until the runner ends the phase. Without a
runner, agree a time or budget limit with the researcher before starting. Reaching
it ends the phase: start no new angle or subagent, collect running verdicts, file
what is confirmed, release the browser and stop.

## Before you start

- Authorized, in-scope assets only. Bounded, non-destructive standard, briefed to
  every subagent verbatim.
- Substitute the runner fields these prompts use: `{{target_display}}` and
  `{{scope_full}}` (the complete scope, in and out). Take them from the user or the
  run's scope file. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations. Without subagents, run Stage B leads
  yourself after the walk. Without a browser, mark browser-only angles `BLOCKED`.
- Phase tracking, notification callbacks and dispatcher completion hooks belong to
  a runner. Skip them when no runner exists. Every other rule stands.

## Needs

- Close-out handoff, `raw/threat-model.json`, `raw/operation-candidates.jsonl`,
  endpoint catalog, test accounts in `sensitive/`.

## Produces

- `approaches.jsonl`, `leads.jsonl`, browser coverage and phase `hunt/` files under
  the phase roots, stamped `REPORT-NN.md` for every confirmed Medium or above.

## Next

`bb-triage`.
