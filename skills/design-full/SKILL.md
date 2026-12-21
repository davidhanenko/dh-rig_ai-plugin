---
name: design-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>] [--depth=easy|medium|hard]"
description: >
  Designs a large feature or a new service before it's built, in docs/features/<slug>/sad.md: the
  goal, what's fixed, what it talks to, the key choices, the parts, the flows with their failures,
  how it runs, the shared rules, the checks and the risks, with an ADR per big decision. Use when
  the user says "design {slug}", "architecture for {slug}", "SAD for {slug}", or types
  /dh-rig:design-full. Only for large pieces: otherwise it points to tasks-full. A clean-context
  critic checks it. Needs spec.md.
---

# design-full

Writes `sad.md`: how a large feature or a new service is built and why, in 12 short points of
plain text, plus an ADR for each decision that's hard to undo. tasks-full, build-full and
review-full build and check the code from it. A normal feature skips this skill and follows the
existing design; one hard-to-undo choice on its own goes to `adr-aid`.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** the feature isn't large. Step 1 looks for a new part, a new outside service or a
hard-to-undo choice; none → stop and point to `/dh-rig:tasks-full <slug>`, with nothing else
opened. An XS–M feature that does need a design → the short form below. L/XL → [Steps](#steps).

1. The check and the depth (step 1); the map as the context, no scan when it's current (step 2).
2. All 12 points, each short ([size-matrix](../_shared/size-matrix.md#what-size-changes)): §7 "No
   change" when nothing new is deployed, the fewest flows that cover every AC, a line or two of
   risks (step 3).
3. Review point by point (step 4), an ADR only for a decision past the gate (step 5), write each
   point as it's settled (step 6).
4. The critic (step 7), at every size. Check, commit, hand off (step 8).

**Still holds:** all 12 points; every AC covered by a flow; the critic.

**Read:** the [sad template](templates/sad.md) and [critic](references/critic.md) (step 7).
**Open only when needed:** [blast-radius](references/blast-radius.md) and the
[ADR template](templates/adr.md) when a decision may need an ADR;
[lookup-order](../_shared/lookup-order.md) and the [agent-roster](../_shared/agent-roster.md) when
the map is stale.

## Rules

- **Large pieces only.** It runs when the spec adds a new part (a module, a service, a datastore),
  a new outside service, or a choice that's hard to undo. Otherwise it says so and points to
  tasks-full.
- **Plain text only.** No diagrams: the parts are a list, the flows are numbered steps with each
  failure under its step. A model builds from lines; a box drawn in text gets built as the layout.
- **Nothing copied.** The stack and conventions stay in `docs/architecture.md`, the repo's rules
  in CLAUDE.md, the terms in `CONTEXT.md`. The document points to them and records only what binds
  this piece.
- **Copy before inventing.** Every part says where it lives and which existing file it's built
  like, or that there's nothing to copy.
- **Numbers come from the spec.** A check cites the spec's number as written. A number the spec
  doesn't have becomes an open question, never an invented target.
- **An ADR only when the gate fires** ([blast-radius](references/blast-radius.md)). Its status is
  `Accepted`, since the choice is made with you now. Its options are the real ones you saw, never
  a strawman.
- **Ask only what can't be found out.** What the spec, the map, the ADRs or the code says is read,
  not asked. A choice with real alternatives is yours, never invented. Headless runs don't guess.
- **Write as you go.** Each point lands in `sad.md` as soon as it's settled
  ([write-and-commit](../_shared/write-and-commit.md)). Commits come once, after the checks.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the design comes back in the conversation, with no
  files and no commits. Outside a git repo: files are written, nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: the feature or the service. Not given → the one with a `spec.md` and no `sad.md`;
  several → ask which.
- `docs/features/<slug>/spec.md`: required.
  Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- Read when it's there:
  - `docs/architecture.md`: the stack, the modules, the conventions, the UI foundation, the
    constraints. Missing → one line suggesting `/dh-rig:init-proj`; step 2 scans instead;
  - `docs/adr/README.md`, opening only the Accepted ADRs whose area this piece touches; in a
    module, each level's index, nearest first;
  - the root `CONTEXT.md`: its `## Glossary` names the roles and terms the document uses. In a
    module, each level's, nearest first;
  - `docs/features/<slug>/screens.md`: evidence for the UI surfaces and the parts;
  - `docs/features/<slug>/.size`: how much each point holds. Missing → M, said in the handoff;
  - `docs/features/<slug>/sad.md` from an earlier run;
  - `.claude/dh-rig.local.md`: `interview_depth`, `judgment_model`, `auto_commit` and the
    explorer's model. Missing → the defaults in [settings-file](../_shared/settings-file.md). This
    skill never creates or changes it.

## Steps

1. **Read, check it's needed, set the depth.** Read the inputs. From the spec and the map, look
   for a new part, a new outside service or a hard-to-undo choice. None → one question: *Stop:
   it fits the existing design, run `/dh-rig:tasks-full <slug>`* (Recommended), or *Design it
   anyway*. *Stop*, or headless → stop, and the reply's first line is this one, word for word:
   ```
   `<slug>` fits the existing design: run `/dh-rig:tasks-full <slug>`.
   ```
   Then the depth: `--depth=`, else `interview_depth`, else `medium`, said in one line with what
   it does on this run; you can change it at any point
   ([interview-depth](../_shared/interview-depth.md)).
   - **easy:** choices that can be changed later get a default, listed with one veto question;
     a choice the ADR gate would fire on is asked as at medium.
   - **medium:** one question per point.
   - **hard:** one question per decision, with the trade-off spelled out.

2. **Know what's there.** A map whose `reflects_commit` is HEAD, or whose changes since don't touch
   this piece, is the context: no scan. Absent or stale → the [lookup order](../_shared/lookup-order.md)
   first, then dispatch `dh-rig:explorer` (model per the [agent roster](../_shared/agent-roster.md))
   for the module layout, the conventions, the datastores, how the parts talk, and the closest
   existing code to copy, by `file:line`. Not available → the tool's read-only helper with the
   same prompt, else search inline. The prompt carries what the
   [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists. A stale map →
   suggest `/dh-rig:init-proj` in the handoff. No code at all → §5 says "new code, nothing to copy".

3. **Draft all 12 points** per the [template](templates/sad.md); each point's note says where its
   content comes from. §4 opens with the surfaces
   ([size-matrix](../_shared/size-matrix.md#surfaces)), then one UI line per UI surface, taken
   from the map's Frontend section unless the spec points elsewhere. What none of the sources
   answers is a gap, marked for step 4. In a module, every part lives inside its writable paths; a
   change needed elsewhere (the hub registering it) is no part: it's a §11 line,
   `Needs <level>: <what> (<paths>)` ([wrappers](../_shared/wrappers.md#read-up-write-home)).

4. **Review with you, point by point,** §1 to §12. Each point is shown whole, then:
   - **medium:** one question: *Accept*, *Change these* (say which and how), or *Walk me through
     each*;
   - **hard:** one question per decision: the options, what each gives and costs;
   - **easy:** the defaults and the drafted points listed together, with one veto question.

   Answers follow the review shapes in [ask-style](../_shared/ask-style.md#reviewing-a-draft),
   and each change goes into the [edits-log](../_shared/critic.md#the-edits-log). A settled
   point isn't reopened: drift between points is the critic's job. A choice nobody can settle yet
   becomes an open question in §11 with an owner and a due date or stage. A new term goes into the
   root `CONTEXT.md` (in a module, the module's) as one line, `- <term>: <definition>. Not <what it's confused with>.`, under
   a `## Glossary` heading created if missing.

5. **ADRs.** Each decision you accept is scored against the
   [gate](references/blast-radius.md): 2 of 3 → an ADR; 1 of 3 → one question, *Record as an ADR*
   or *Keep it in the document*. An ADR takes the next number in `docs/adr/`, a title that names
   the decision, the [template](templates/adr.md), status `Accepted`, and every option you saw,
   with the rejected ones. It gets its §9 line and its row in `docs/adr/README.md`; an ADR it
   replaces is marked `Superseded by NNNN` ([adr](../_shared/adr.md)). A decision that governs
   paths outside the wrapper isn't recorded here: it's a `Needs <level>` line
   ([adr](../_shared/adr.md#where-they-live)).

6. **Write each point as it's settled.** On the first point, copy the template to
   `docs/features/<slug>/sad.md`; then write each point and its ADRs before the next one. After
   the last, set `updated_at` to today. A re-run keeps the settled points and ADRs and works only
   on what the spec changed since; a changed decision gets a new ADR that supersedes the old one.

7. **Critic.** Dispatch `dh-rig:critic` with [references/critic.md](references/critic.md), at the
   model and effort in the [agent roster](../_shared/agent-roster.md). It gets `sad.md`, the
   edits-log and the list of ADRs this run wrote, and reads the spec and the ADRs itself. Each finding
   is one question: *Revert*, *Amend* or *Keep, with a reason*; the reason becomes a §1 `Decision
   override` line. Accepted changes are written at once. Critic unavailable → a general-purpose
   agent with the same prompt.

8. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit per document, per write-and-commit: each ADR with its index row
   (`docs: ADR-NNNN <title>`), then `docs(<scope>): <slug> sad.md`, then `docs: CONTEXT.md`.
   Fail → no commits, and the handoff names what failed. Then the
   [handoff](../_shared/handoff.md):
   - **What I did:** the depth, the surfaces and where they came from, whether the code was
     scanned, the ADRs written, the open questions, the critic's findings and what you chose,
     `self-check: N/10 pass`, the commit SHAs.
   - **Review:** `sad.md`, each new ADR, plus `CONTEXT.md` when it changed.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`, plus one `↳ or` line
     per trigger that holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `data-model-full` (a schema change), `api-full` (a contract change), `ux-full` (complex UX and
     no `screens.md`), `tests-full` (L/XL, or when you want a test plan). An open question that
     changes a part → name it first. In a module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk.
The critic covers coherence; these are the counted items:

1. All 12 points are filled, or say `N/A: <reason>`.
2. §4 names the surfaces and where they came from; each UI surface has its UI line.
3. Every §5 part names its path, new or changes, what it owns, and what it's built like or that
   there's nothing to copy.
4. Every §6 flow names the ACs it covers and uses only §5 parts and §3 outside systems; every
   failure line says what the user sees or what's returned; a step that reads or writes stored
   data names what and the key it's found by.
5. Every spec §4 user story has a flow, and every §5 AC is in a flow or on the `Not a flow` line.
   Every background flow skips work already done, names its retries, and says where the work goes
   after the last failure.
6. Every number in §10 is in spec §6 as written, with how it's verified.
7. §9 and `docs/adr/` agree: every ADR this run wrote is in §9 and the index, with status
   `Accepted` and a title that names the decision.
8. Every open question in §11 has an owner and a due date or stage.
9. No `<placeholder>` or template comment is left.
10. `updated_at` is today, as MM/DD/YYYY.

## References

- [templates/sad.md](templates/sad.md): the document and where each point's content comes from
  (steps 3 and 6).
- [templates/adr.md](templates/adr.md): one decision record (step 5); adr-aid uses it too.
- [references/blast-radius.md](references/blast-radius.md): when a decision becomes an ADR
  (step 5); adr-aid uses it too.
- [references/critic.md](references/critic.md): what the critic gets and checks (step 7).
