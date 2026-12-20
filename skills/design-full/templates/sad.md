---
updated_at: "<MM/DD/YYYY>"
---

# Design: <feature or service>

How this piece is built and why, written by `/dh-rig:design-full`. tasks-full, build-full and
review-full build and check the code from this file; each big decision has its own ADR in
`docs/adr/`.

<!-- instruction: plain lines only, no diagrams. Each line comes from the spec, the architecture
map, the code, screens.md or an answer from the owner; nothing is invented. Facts that already live
elsewhere (the stack, the conventions, the glossary) are pointed to, never copied. A point that
can't apply says `N/A: <reason>`. -->

## 1. Goal

<!-- instruction: from spec §1 and §2. What matters most: the 2–3 qualities from spec §6 that
decide the choices below, in plain words. Decision overrides: one line per critic finding the
owner kept, `Decision override: <what> (reason: <why>)`; none → delete the line. -->

What it is: <one or two sentences: what it does and for whom>
What matters most (it drives every choice below):
1. <quality, e.g. "a reward is never paid twice">
2. <quality>
Signs off: <role>
Decision override: <what> (reason: <why>)

## 2. What's fixed

<!-- instruction: only what binds this piece and the owner can't change here: the stack and the
conventions as a pointer to docs/architecture.md, a pinned version, a contract or service it must
use, a deadline, a legal rule. Each line names its source. -->

- The stack and conventions: see `docs/architecture.md` (not copied here).
- <constraint> (<source: spec §N | ADR-NNNN | CLAUDE.md | the owner>)

## 3. What it talks to

<!-- instruction: every person and outside system it exchanges data with: what goes in and out, and
whether the data is trusted or checked. From spec §4 roles (named as in CONTEXT.md), the map's
modules and datastores, spec §6.1. "Nothing outside" is a valid line when it's true. -->

- <outside system>: we send <x>, get <y>; <trusted | checked for <z>>
- <role>: <what they do with it>

## 4. Key choices

<!-- instruction: the surfaces first: what's being built (backend-service, web-frontend,
mobile-app, desktop-app, cli, worker, library-sdk), and the evidence; per
_shared/size-matrix.md#surfaces. Each UI surface: how it renders and keeps state, from the map's
Frontend section unless the owner changes it. Then the 3–5 choices everything else follows, one
line each, with the goal or constraint behind it and its ADR when the gate fired. -->

- Surfaces: <surface, surface> (from: <spec roles | screens.md | the map>)
- UI: <rendering and state, per surface> (<as the map's Frontend section | changed: why>)
- <choice> (why: <goal N | constraint>). <ADR-NNNN | inline>

## 5. Parts

<!-- instruction: every file or folder this piece adds or changes: where it lives, new or changes,
what it owns, what it calls or is called by, and the existing file it's built like. From the map
and the code scan. Nothing like it in the repo → "nothing to copy". A part only one file may write
says so. In a module with its own level, every path is inside the module's writable paths; a change
needed elsewhere goes in §11 as `Needs <level>: <what> (<paths>)`. -->

- `<path>`, <new | changes>: <what it owns>. <Called by | Calls>: <part or SCR-NN>. Build like
  `<file>` | nothing to copy.

## 6. Flows

<!-- instruction: each critical flow as numbered steps, using only the parts in §5 and the outside
systems in §3. A failure goes indented under its step: what fails → what the user sees or what's
returned, with its AC. Every flow names the §5 ACs it covers. Behaviour, not endpoints: no HTTP
verbs, paths or status codes.
Every spec §4 user story has at least one flow, and every §5 AC is in a flow, under a failure line,
or on the `Not a flow` line with why (e.g. a check the framework enforces).
A step that reads or writes stored data says what and how it's found: "Payouts writes the payout,
found by order id". data-model-full picks its indexes from these.
A flow started by a webhook, a schedule, a queue or an outside callback runs in the background: its
first step skips work already done (say by which key), a failing call says how many retries it
gets, and the last failure says where the work goes and who sees it. -->

### F-01: <flow name> (<AC-NN, AC-NN>)

1. <who> <does what>
2. <part> <does what>
   - <failure> → <what the user sees or what's returned> (<AC-NN>)
3. <part> <does what>

Not a flow: <AC-NN: why; delete the line when every AC has a flow>

## 7. Running it

<!-- instruction: what changes in how it runs: a new service, a job, an env var, a queue, and at
what numbers it has to scale or change shape. From the map and spec §6. Nothing changes → "No
change: runs in <the existing unit>". -->

- <what's added or changed>
- <the numbers it's fine up to, and what happens above them>

## 8. Shared rules

<!-- instruction: the rules every part of this piece follows: errors, auth, logging, ids, caching,
and the repo's invariants that apply. Repo rules are pointed to with their source; only an
exception for this piece is spelled out. tasks-full copies these into each task as rules it must
not break. -->

- <rule> (<source: CLAUDE.md | docs/architecture.md | ADR-NNNN>)
- Exception for this piece: <rule> (why: <goal N>)

## 9. Decisions

<!-- instruction: every ADR this piece wrote or changed, one line each, as the decision. Filled as
the gate fires; none → "None: no choice crossed the gate". -->

- ADR-NNNN: <the decision, e.g. "Calculate rewards on the server">

## 10. Checks

<!-- instruction: each goal in §1 and each spec §6 NFR this piece carries → the number, copied from
the spec as written, and how it's verified: a named test, a load test, a metric with its alert. -->

- <goal N | NFR-NN>: <the check, with the number as the spec gives it>. Verified by: <test | load
  test | metric>

## 11. Risks and open questions

<!-- instruction: what could go wrong and how it's handled, the debt taken on knowingly, and each
choice nobody could settle yet. Every row has an owner; every question an owner and a due date or
stage. -->

- <risk> → <how it's handled>. Owner: <who>
- Debt: <what was left for later, and when it has to be paid>
- [ ] <question>? Default now: <X>. Owner: <who>, due: <date or stage>

## 12. Words

<!-- instruction: new terms go into the root CONTEXT.md (in a module, the module's); this point
only lists them. None → "No new terms". -->

New terms, in `CONTEXT.md`: <term>, <term>
