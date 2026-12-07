---
name: bb-hunt
description: Entry point for the evidence-first web bug bounty hunting pack. Explains the phase sequence, picks the right phase skill for where a hunt currently stands, and runs the adaptation preflight before any live work. Use when starting or resuming a hunt on an authorized bug bounty target, or when asked which phase comes next.
---

# Bug bounty hunt: phase router

The pack is a sequence of phase prompts. Each phase is its own skill and reads its
own prompt from that skill's `references/`. This skill only routes and preflights.
It does not test anything.

## Preflight, once per run

1. **Authorization.** Confirm an active program or written authorization and get the
   complete current scope, including exclusions. Treat the program brief as
   authoritative. Never infer scope from discovery.
2. **Runner fields.** Phases use `{{target}}`, `{{target_display}}`, `{{target_norm}}`,
   `{{scope}}`, `{{scope_full}}`, `{{platform}}`, `{{handle}}`, `{{report_format_path}}`,
   `{{classification_catalog_path}}` and `{{classification_name}}`. Collect them now
   so each phase can substitute them. Ask once for anything missing.
3. **Integrations.** Read [ADAPTATION.md](ADAPTATION.md). Every value in its §8
   inventory that a chosen phase uses (`$YOUR_*`, `${YOUR_*}`, `<YOUR_*>`, markers
   such as `<CATCH_ALL_DOMAIN_1>`, and `your-*` commands) must be defined in the
   environment or deliberately removed. Each phase skill lists its own.
   Removed integrations make their work `BLOCKED` or skipped, never tested-negative.
4. **Workspace.** At minimum: a scope file, and a run workspace with `raw/`,
   `reports/`, `hunt/` and `sensitive/`. Keep secrets in `sensitive/` or a secret
   store, never in chat or in skill files.
5. **Human gate.** The minimum setup in ADAPTATION.md has a human review step before
   every state-changing or externally hosted action. Keep it unless the user
   explicitly sets a narrower rule.

## Phase sequence

| Phase | Skill | Use it for |
|---|---|---|
| 0 | `bb-recon` | Lightweight unauthenticated surface map |
| 1 | `bb-access` | Test accounts and authenticated walk. Sets ACCESS MODE |
| 2 | `bb-sweep` | Broad endpoint and vulnerability-class coverage sweep |
| 3 | `bb-closeout` | Audit sweep coverage, validate reports, release resources |
| 4 | `bb-browser-walk` | Optional authenticated browser-driven hunt |
| 5 | `bb-critical-hunt` | Critical-impact hunt with background subagents |
| 6 | `bb-triage` | So-What test, dedupe, DIG / CANDIDATE / NA / MERGED |
| 7 | `bb-validate-escalate` | Validate and escalate every dig finding into a v2 report |
| 8 | `bb-verify-escalate` | Independent re-verification and escalation of one report |
| 8a | `bb-pre-gate-escalation` | One read-only independent escalation pass before the gate |
| 9 | `bb-triage-gate` | Live triage gate. Also works standalone: "should I submit this?" |
| 10 | `bb-duplicate-check` | Same-program duplicate convergence for a passed report |

## Routing

Read the workspace before choosing:

- No `hunt/phase-00-recon.md`: start at `bb-recon`.
- Recon exists, no `hunt/phase-01-access.md`: `bb-access`. Unauthenticated runs too.
  It records ACCESS MODE UNAUTH, which later phases require.
- Access exists, no `hunt/CLOSEOUT.md`: `bb-sweep`, then `bb-closeout`.
- `hunt/CLOSEOUT.md` exists: goal cycles `bb-browser-walk` and `bb-critical-hunt`,
  in any order, as often as useful.
- Unprefixed `REPORT-*.md` anywhere under `reports/`, including phase report roots
  such as `reports/critical/`, but not inside any `NA-DISPROVED/`: `bb-triage`.
- Dig folders with only `v1/`: `bb-validate-escalate`.
- A proven `v2/` or later: `bb-verify-escalate`, optionally `bb-pre-gate-escalation`, then `bb-triage-gate`.
- A passed report and earlier submissions to compare: `bb-duplicate-check`.
- A single draft report and the question "is this worth submitting?": `bb-triage-gate` standalone. No earlier phase is required.

Skip phases that do not fit the run. An unauthenticated run still runs `bb-access`
to record UNAUTH, can drop the browser walk, and keeps recon, sweep, triage and the
gate. Record every skipped phase
as skipped, not as tested.

Hand one phase at a time to the agent and preserve each phase's handoff files. Later
phases read them.
