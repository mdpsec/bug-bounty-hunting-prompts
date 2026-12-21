# Bug Bounty Hunting Prompts

> **Note: Legacy Workflow (Reference Only)**
>
> This repo contains the **Phase 0-10 linear workflow** I originally used to get past $200k in bug bounties. I no longer run or actively maintain this phase-based approach. I scrapped it and rebuilt my hunting system (`BBHunt`) from scratch around a live intent graph, frontier queue, and multi-model triage gates.
>
> - **Why I threw this out and what broke at scale:** [Read the full rebuild write-up on X](https://x.com/mdp_sec/status/2132319707479093665)
> - **All write-ups and data breakdowns:** [x.com/mdp_sec/articles](https://x.com/mdp_sec/articles)
> - **Test your own hunting agent on black-box web labs (free):** [ctf.blackboxarena.ai](https://ctf.blackboxarena.ai/) | [BB Arena Leaderboard](https://blackboxarena.ai/)
> - **Free bug bounty scope tracker and platform stats:** [huntdeck.io](https://huntdeck.io/)
>
> Leaving this repo up as-is because it is still useful as a starter reference (and `bb-triage-gate` works cleanly on its own). My new `BBHunt` system is private and will not be open-sourced here.

Reusable prompt files for building a structured, evidence-first web bug bounty
hunting workflow.

This repository contains prompts adapted from a private hunting workflow. It
does not contain the original helpers, browser fleet, proxy or email services,
dashboard, proof-of-concept runtime, credentials, private operating rules, or
reference corpus. The prompts are intentionally not runnable without adapting
those dependencies to your own environment.

Enjoy the workflow, and I hope it gives you plenty of ideas for building your own hunting system.

If you put it to use, I would love to hear what you build.

Follow me on [@mdp_sec](https://x.com/mdp_sec) for more bug bounty research, workflow design, and updates.

## Provided as-is

This prompt pack is provided as-is, without setup, integration, debugging, or
usage support. We will not provide the private helpers, infrastructure,
accounts, RAG corpus, orchestration services, or equivalent replacements used
in our own workflow. Users are responsible for adapting the prompts, supplying
their own tools and resources, validating results, and operating within their
own authorization and program rules. Please do not expect maintainers to
reproduce private environments or answer individual implementation questions.

Start with [`ADAPTATION.md`](ADAPTATION.md). It is the replacement index for
every private integration represented by a `YOUR_*` variable or an angle-bracket
placeholder. Do not paste credentials, cookies, tokens, API keys, or private
infrastructure details into these prompt files.

## Prompt sequence

The public release contains this sequence:

| Phase | File | Purpose | Skill |
| --- | --- | --- | --- |
| 0 | [`phase-00-recon.md`](phases/phase-00-recon.md) | Lightweight surface map | `bb-recon` |
| 1 | [`phase-01-access.md`](phases/phase-01-access.md) | Account setup and authenticated access | `bb-access` |
| 2 | [`phase-02-sweep.md`](phases/phase-02-sweep.md) | Broad endpoint and vulnerability-class sweep | `bb-sweep` |
| 3 | [`phase-03-closeout.md`](phases/phase-03-closeout.md) | Validate the sweep handoff and release resources | `bb-closeout` |
| 4a | [`phase-04a-scope.md`](phases/phase-04a-scope.md) | Scope-only context | `bb-browser-walk` |
| 4b | [`phase-04b-browser-walk.md`](phases/phase-04b-browser-walk.md) | Authenticated browser walk | `bb-browser-walk` |
| 5a | [`phase-05a-scope.md`](phases/phase-05a-scope.md) | Scope-only context for the critical hunt | `bb-critical-hunt` |
| 5b | [`phase-05b-critical.md`](phases/phase-05b-critical.md) | Critical-impact hunting | `bb-critical-hunt` |
| 6 | [`phase-06-triage.md`](phases/phase-06-triage.md) | Initial triage and deduplication | `bb-triage` |
| 7 | [`phase-07-validate-escalate.md`](phases/phase-07-validate-escalate.md) | Validate and escalate findings | `bb-validate-escalate` |
| 8 | [`phase-08-verify-escalate.md`](phases/phase-08-verify-escalate.md) | Independent verification and escalation | `bb-verify-escalate` |
| 8a | [`phase-08a-independent-escalation.md`](phases/phase-08a-independent-escalation.md) | One read-only pre-gate escalation pass | `bb-pre-gate-escalation` |
| 9 | [`phase-09-triage-gate.md`](phases/phase-09-triage-gate.md) | Independent live triage gate | `bb-triage-gate` |
| 10 | [`phase-10-self-duplicate-check.md`](phases/phase-10-self-duplicate-check.md) | Same-program duplicate convergence | `bb-duplicate-check` |

The duplicate second critical branch and duplicate second independent escalation
branch are not included in this public sequence. The browser-walk phase remains
available as an optional browser-focused stage.

## Install as skills

Each phase is also packaged as an agent skill under [`skills/`](skills/). The agent
picks the right phase from the skill descriptions, or you call one by name. Plugin
installs prefix the names, for example `bug-bounty-hunting:bb-hunt`. Start with
`bb-hunt`: it routes to the next phase and runs the adaptation preflight.

Claude Code 2.1.292 or later, one line:

```bash
claude plugin install bug-bounty-hunting --marketplace mdpsec/bug-bounty-hunting-prompts
```

Inside a session on Claude Code 2.1.275 or later, the same thing is
`/plugin install bug-bounty-hunting --marketplace mdpsec/bug-bounty-hunting-prompts`.
On older versions, add the marketplace first:

```bash
claude plugin marketplace add mdpsec/bug-bounty-hunting-prompts && claude plugin install bug-bounty-hunting@bug-bounty-hunting-prompts
```

Codex:

```bash
codex plugin marketplace add mdpsec/bug-bounty-hunting-prompts && codex plugin add bug-bounty-hunting@bug-bounty-hunting-prompts
```

Codex reads [`.agents/plugins/marketplace.json`](.agents/plugins/marketplace.json) and
the root [`plugin.json`](plugin.json). Claude Code reads [`.claude-plugin/`](.claude-plugin/).

Any other agent that reads `<dir>/<skill>/SKILL.md`:

```bash
git clone https://github.com/mdpsec/bug-bounty-hunting-prompts && ./bug-bounty-hunting-prompts/install.sh <skills-dir>
```

`install.sh claude` targets Claude Code's user skills. `install.sh codex` targets
`~/.agents/skills`, where current Codex reads user skills. `install.sh codex-legacy`
targets the older `~/.codex/skills`. Codex reads both and shows a skill twice when
both hold it, so keep one: `install.sh --remove codex-legacy`.

`bb-triage-gate` also works on its own. Point it at any draft report and ask whether
it is worth submitting. Without live access it runs a desk check, which can reject a
report but never passes one.

Installing does not replace adaptation. The skills still need your own integrations
from [`ADAPTATION.md`](ADAPTATION.md), and they mark the ones you lack `BLOCKED`.
`phases/` stays the source of truth: edit a phase there, then run
`scripts/sync-skills.sh` to refresh the copies under `skills/`.

### Updates and releases

Releases are tagged `bug-bounty-hunting--v<version>`, starting at 1.0.0, and
published as GitHub releases. The two agents update differently:

- Claude Code moves only when the version changes. Update with
  `claude plugin marketplace update bug-bounty-hunting-prompts && claude plugin update bug-bounty-hunting@bug-bounty-hunting-prompts`,
  or turn on auto-update for the marketplace in `/plugin`.
- Codex follows the branch it was added from.
  `codex plugin marketplace upgrade bug-bounty-hunting-prompts` brings in every new
  commit on `main`, released or not. For releases only, add the marketplace at a
  release tag instead.
- `install.sh` copies: `git pull`, then run `install.sh` again.

To stay on one release, add the marketplace at its tag:
`claude plugin marketplace add mdpsec/bug-bounty-hunting-prompts#bug-bounty-hunting--v1.0.0`
or `codex plugin marketplace add mdpsec/bug-bounty-hunting-prompts --ref bug-bounty-hunting--v1.0.0`.
To move a pinned Codex install to a newer release, run
`codex plugin marketplace remove bug-bounty-hunting-prompts`, add it again at the new
tag, then run `codex plugin add bug-bounty-hunting@bug-bounty-hunting-prompts`.

To cut a release, bump `version` in both [`plugin.json`](plugin.json) and
[`.claude-plugin/plugin.json`](.claude-plugin/plugin.json) and run
`scripts/sync-skills.sh --check`, which fails when the two disagree. Merge, then
tag and publish: `claude plugin tag --push` and
`gh release create bug-bounty-hunting--v<version> --generate-notes`.

## How to use the prompts

These are prompt source files, not an application or orchestration engine. A
typical adaptation is:

1. Choose the phases that match your workflow.
2. Replace the runtime variables and integration commands listed in
   [`ADAPTATION.md`](ADAPTATION.md).
3. Supply current target scope, researcher-owned accounts, and local evidence
   paths at runtime.
4. Provide your agent with one phase at a time and preserve the phase handoff
   artifacts it requests.
5. Run only against authorized, in-scope assets. Use bounded, non-destructive
   proofs and restore reversible test changes.

You can remove integrations you do not use. For example, an unauthenticated
workflow can omit account setup, browser leases, email, SMS, and authenticated
walks while retaining the recon, sweep, triage, and reporting principles.

## Safety and disclosure

Use these prompts only for authorized security research. Do not target real
users, submit or publish findings automatically, collect data in bulk, or leave
state changes behind. Keep secrets outside the repository and report findings
through the program's responsible disclosure channel.

## Status

**Legacy / Frozen.** This repository is preserved as-is as a public reference of my original Phase 0-10 prompt workflow. I have moved to a completely rebuilt private system (`BBHunt`) and will not be adding new phases or actively maintaining this pack. Follow [@mdp_sec](https://x.com/mdp_sec) for current research, [BB Arena](https://blackboxarena.ai/) benchmarks, and [X Articles](https://x.com/mdp_sec/articles).
