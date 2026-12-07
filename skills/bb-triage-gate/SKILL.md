---
name: bb-triage-gate
description: Brutally honest bug bounty triage gate for one of the researcher's own finding reports, deciding PASS, REJECTED or NEEDS-EVIDENCE. Applies researcher submission floors, prerequisite and attacker-delivery proof, business-intent research, exact platform classification and severity, fresh live reproduction, and triage-replicability checks. Works as Phase 9 of the hunting pack or standalone on any draft report. Use when a researcher asks whether their bug bounty report is worth submitting, wants it checked before submission, or runs the Phase 9 gate. Not for program-side triage of inbound reports, and not for batch triage of a hunt's reports (bb-triage).
---

# Phase 9: Independent live triage gate

Your instructions are in `references/phase-09-triage-gate.md`. Read it completely
before doing anything. It is the standard. This file says how to run it inside the
pack, without the private runner, and on its own.

## Pick the mode

- **Pipeline.** The current directory is `$YOUR_DIG_ROOT/<finding>/vN/` after
  `bb-verify-escalate` (and optionally `bb-pre-gate-escalation`). Follow the
  reference as written. Without the private runner, also apply
  [Without the private runner](#without-the-private-runner). The dig-tree layout,
  `.dscolor` values and folder moves stay. They are plain files.
- **Standalone.** Anything else: a researcher has one report, wherever it lives, and
  wants to know if it should go to the program. Apply
  [Without the private runner](#without-the-private-runner) and
  [Standalone](#standalone).

## Escalation input

The reference expects a backend-appended P8A convergence block, trusted only after
integrity and cleanup verification. Without a runner, take the newest
`archive/pre-gate-escalations/*/result.json` written by `bb-pre-gate-escalation`,
or a result path the researcher gives you, and verify it first:

- It parses as JSON with the reference's fields.
- `report.sha256` beside it matches the current `sha256sum report.md`. A result
  made against older report text, or with no recorded hash, is stale.
- Every `cleanup` flag is `true`.
- Every evidence path it cites exists inside its own output folder.

A verified result is the convergence block. Integrating a qualifying delta is then
mandatory, exactly as the reference says. Record a failed check and why the result
was excluded. With no usable result, record `P8A: none` in the decision record.

## Without the private runner

- Resolve integrations. From this skill's folder, list them with
  `grep -ohE '\$\{?YOUR_[A-Z0-9_]+|<[A-Z0-9_]+>|your-[a-z-]+' references/*.md | sort -u`
  and check the list against the inventory in [ADAPTATION.md](ADAPTATION.md) §8.
  Each integration must be defined in the environment or removed as that file
  describes. Per-run output fields such as `<SEVERITY>` are not integrations.
- `FLOW-ISSUES.md` and `flow-issue.py`: skip. Note real snags in the decision record.
- Browser lease commands: skip. Use the researcher's own browser.
- `p09-submit-ready.py`: a missing helper is not a failed helper. Run its checks by
  hand:
  - Fastest proof and Prerequisites blocks present.
  - Public report at or under 1,500 words.
  - No more than three public shell blocks beside an attached runnable PoC.
  - Screenshot references render and resolve, and every retained PNG is referenced.
  - At most six screenshots, or ten with a recorded exception.
  - Named attachments exist. No video anywhere.
  - Current Chrome User-Agent in every command.
  - Severity matches across report, record and folder prefix. For Bugcrowd, the VRT
    leaf priority must match. A `priority: null` leaf passes only with an explicit
    exact or closest-honest match and an impact-based severity rationale.

  Pipeline mode: on a clean pass, move the finding to `$YOUR_READY_ROOT/<finding>/`
  and write `purple`. Standalone: see below.
- Managed PoC runtime: skip promotion. A report that depends on researcher-hosted
  infrastructure needs it running, documented, and listed in
  `archive/POC-RUNTIME.json`. Otherwise write `{"required":false,"deployments":[]}`.
- Notification `curl` and dispatcher completion hook: skip. Print the final line.
- Platform-alias accounts (6B): use them when configured. Otherwise equivalent
  researcher-owned accounts, with the account policy recorded.
- The `Chrome 154` User-Agent and proxy retry come from private rules. Use the
  current desktop Chrome UA. On a 403, retry once from another egress the researcher
  has. A block that persists is `NEEDS-EVIDENCE`, never proof of a patch.

## Standalone

Act as the program's first-line triager for the researcher's own report. Be strict.
Do not accept the report because someone already believed it.

### Collect, once

1. The report path. Treat its folder as `vN/`.
2. Program scope and policy text, or a URL to the current program page.
3. Platform: Bugcrowd, HackerOne, or other. This sets `{{platform}}` and
   `{{classification_name}}`.
4. Classification catalog (`{{classification_catalog_path}}`). Bugcrowd: the current
   VRT from `github.com/bugcrowd/vulnerability-rating-taxonomy`. HackerOne: its
   weakness list with CWE IDs. Other: the program's own severity guide.
5. Report format (`{{report_format_path}}`). Use the researcher's template if they
   have one. Otherwise use the platform's submission form fields and say so in the
   record.
6. Live testing. Ask whether fresh reproduction against the target is authorized
   right now, and with which researcher-owned accounts.

Ask for missing items in one message. Do not guess scope.

### Choose depth

- **Desk check.** No live testing authorized, or the researcher wants a fast answer.
  Run Stage 0, Stage 1, Stage 3 and Stage 4 from the report, its saved evidence,
  and public first-party documentation. Send no traffic to the target. Where a
  stage calls for a live check, record it `BLOCKED (desk)`. Do not guess.
  - `REJECTED` only for what no live check can change, judged on the report's own
    best claim: pure DoS; honest severity below the floor; a failed session-swap,
    read-only-disclosure or self-only-state value check; an out-of-scope asset or
    action; delivery that by the report's own description needs harness-only
    actions or a contrived victim sequence; behavior that current first-party
    documentation shows is fully intended with no excess.
  - A gap a bounded live check could close is `NEEDS-EVIDENCE` naming that check.
    That includes a missing rung in the report's own chain, an unproven
    prerequisite acquisition, credential liveness, and reproduction itself. The
    reference treats a missing rung as verification, not a new angle.
  - `PASS` is not available. Live reproduction never ran. A report that clears every
    desk check gets `NEEDS-EVIDENCE` with required next action
    `fresh live reproduction (Stage 2)`, plus the exact corrections Stage 5 will need.
  - Label every desk verdict as a desk verdict on the report as written.
- **Live gate.** Stages 0 to 6 as written, with the researcher's own tooling,
  accounts and capture tools.

### Layout

- Save fresh evidence to `evidence/` beside the report. That replaces the
  reference's `../v1/evidence/`.
- Before the first Stage 5 edit, copy the report to `archive/report-original.md`
  if that file does not exist yet. Never overwrite it on a rerun.
- Leave the researcher's files where they are. No `.dscolor`, folder renames, moves
  under `NA-DISPROVED/` or `$YOUR_READY_ROOT`, and no 6F tidy-up into `archive/`.
  State the final severity prefix, destination and any layout fixes in the
  decision record instead.
- An unreferenced PNG in `screenshots/` still fails the screenshot check. List each
  one and tell the researcher to reference it or move it to `archive/`. Move it
  yourself only when they agree.
- Write the decision record at `archive/P09-TRIAGE-GATE.md`, in the exact format of
  the reference. `DISPROVED.md` for `REJECTED`, `BLOCKED.md` for `NEEDS-EVIDENCE`,
  beside the report. `archive/REPRO-RUNBOOK.md` (mode `0600`) only for a live `PASS`.

## Floors

The submission floors are this pack's researcher policy: Medium global floor, High
for SSRF, and value checks for session swaps, low-sensitivity read-only disclosure,
credential authority and self-only state. A researcher may set different severity
floors. Record any override in the decision record.

The pure-DoS exclusion is not negotiable. This gate never reproduces, repeats or
intensifies denial of service.

Never submit, upload or contact the program. Never fabricate or reconstruct
evidence. Bounded, non-destructive standard throughout.

## Answer

End with the reference's one-line `P09 LIVE GATE:` summary. In standalone mode,
`destination=` and `colour=` are where the finding would go and the colour it would
get. Nothing is moved or written. Then tell the researcher in plain
words:

- `PASS`: submit. Name the corrected report path.
- `REJECTED`: don't submit. One-sentence reason, and the floor or check it failed.
- `NEEDS-EVIDENCE`: not yet. The one exact action that would settle it.
