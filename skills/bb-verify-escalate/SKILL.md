---
name: bb-verify-escalate
description: Phase 8 of the bug bounty hunting pack. Owns one finished finding report. Checks scope, re-proves the finding live, pushes it to maximum demonstrable impact through non-destructive escalation subagents, then updates the report, manual, screenshots and severity folder. Use on a proven v2-or-later finding before the triage gate.
---

# Phase 8: Verify and escalate

Your instructions are in `references/phase-08-verify-escalate.md`. Read it
completely and follow it as written. This file only says when to run it and how to
supply what a runner normally provides.

## Before you start

- Run inside the finding's latest version folder (`$YOUR_DIG_ROOT/<finding>/vN/`).
  The `report.md` there is the authoritative report.
- Authorized, in-scope assets only. Researcher-owned accounts from `sensitive/`.
- Substitute the runner fields this prompt uses: `{{target_display}}`, `{{scope}}`,
  `{{platform}}`, `{{report_format_path}}`, `{{classification_catalog_path}}`,
  `{{classification_name}}`. Ask once for anything missing.
- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` or `<JSON>` are not
  integrations.
- The `.dscolor` tracker, notification callbacks and dispatcher completion hook
  belong to a runner. Skip them when no runner exists and print the summary
  instead. Every other rule stands.

## Needs

- `vN/report.md`, `report-manual.md`, `ESCALATION-LOG.md`, `../v1/evidence/`.

## Produces

- Updated `report.md`, `report-manual.md`, `ESCALATION-LOG.md` with counterevidence,
  re-captured screenshots, and a folder renamed to the final proven severity.

## Next

`bb-pre-gate-escalation` (optional), then `bb-triage-gate`.
