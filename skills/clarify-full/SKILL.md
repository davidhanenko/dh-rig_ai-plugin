---
name: clarify-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>] [--depth=easy|medium|hard]"
description: >
  Finds where a spec, docs/features/<slug>/spec.md, can be read two ways and closes each point
  with you: vague words, NFRs without numbers, criteria missing their error or permission case,
  unstated assumptions, conflicts, undefined terms. Use when the user says "clarify {slug}", "find
  ambiguities in {slug}", "is the spec ready", "tighten the ACs", or types /dh-rig:clarify-full. A
  clean-context devil's advocate reads it fresh; each finding is resolved, deferred to the open
  questions or dropped. Needs spec.md.
---

# clarify-full

Reads a written `spec.md` the way a second engineer would and finds every place it could be built
two ways. You decide each one: it's tightened in the spec, moved to §8 with an owner and due date,
or dropped. design-full, tasks-full and build-full then work from one reading of the spec.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** an XS or S spec (`.size`). Anything else → [Steps](#steps).

1. Read the spec and the glossary; the depth in one line (step 1).
2. Sweep against the eight types, and dispatch the devil's-advocate in the same turn (steps 2–3):
   it reads the files itself, and it runs at every size.
3. Merge and propose fixes (step 4). None and §8 empty → say the spec reads one way, and stop.
4. Review only the sections with findings (step 5), write each answer as it lands (step 6),
   check, commit, hand off (step 7).

**Still holds:** sharpen, don't add; you decide every finding; none left open; the
devil's-advocate always runs.

**Read:** [ambiguity-checks](references/ambiguity-checks.md) (steps 2–4).
**Open only when needed:** [spec-rules](../spec-full/references/spec-rules.md) when a fix rewrites
an AC or an NFR.

## Rules

- **Sharpen, don't add.** A fix tightens what the spec already says. A new requirement goes back to
  `/dh-rig:spec-full <slug>`. Fixes follow spec-full's rules: ACs stay business-level, an NFR is a
  number with a measurement → [spec-rules.md](../spec-full/references/spec-rules.md).
- **You decide every finding.** The skill proposes a fix; nothing changes in the spec without your
  answer (at easy, your veto). An answer it doesn't know is deferred with an owner, never invented.
- **No finding is left open.** Each one ends resolved, deferred (owner and due), or dropped as not
  an ambiguity, at every depth.
- **The devil's-advocate always runs,** from a clean context, at every depth. The sweep in this
  conversation is shaped by the talk that wrote the spec and misses its blind spots. It hunts
  readings that diverge; coherence between sections is spec-full's critic's job, not this one's.
- **Write as you go.** Each answer lands in `spec.md` before the next question
  ([write-and-commit](../_shared/write-and-commit.md)). Commits come once, after the checks pass.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the findings come back in the conversation, each
  with its proposed fix; nothing is written or committed. Outside a git repo: files are written,
  nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one feature with a `spec.md`; several → ask which.
- `docs/features/<slug>/spec.md`: required.
  Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- Read when it's there:
  - the root `CONTEXT.md`: a term in its `## Glossary` is not an ambiguity. In a module, each
    level's, nearest first;
  - `docs/features/<slug>/.size`: the size that scope creep is measured against;
  - `docs/roadmap.md`: the feature's row, only when the size changes;
  - `.claude/dh-rig.local.md`: `interview_depth`, `judgment_model`, `auto_commit`. Missing → the
    defaults in [settings-file](../_shared/settings-file.md). This skill never creates or changes it.
- **When it runs:** on request, or when spec-full's handoff suggests it because the spec has §8
  open questions or a vague AC ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)).
  Called directly, it always runs.

## Steps

1. **Read and set the depth.** Read the spec and the glossary. Depth: `--depth=`, else
   `interview_depth`, else `medium`. Say it in one line, with what it does on this run
   ([interview-depth](../_shared/interview-depth.md)). You can change it at any point.
   - **easy:** I apply the fixes that don't change what the feature does, list them, and you veto
     them in one question; only the rest are asked.
   - **medium:** one review question per spec section.
   - **hard:** one question per finding, with the trade-off spelled out; the hunt goes after every
     fork, edge and concurrent cases included.

2. **Sweep.** Walk the spec against the eight types in
   [ambiguity-checks.md](references/ambiguity-checks.md) and note each finding with its § ref.
   Nothing is edited yet.

3. **Devil's-advocate.** Dispatch `dh-rig:devils-advocate` with the prompt in
   [ambiguity-checks.md](references/ambiguity-checks.md#the-devils-advocate-prompt), at the model
   and effort set in [agent-roster](../_shared/agent-roster.md). It reads the files itself; nothing
   from this conversation goes into the prompt. Agent unavailable → a general-purpose agent with the
   same prompt. `BLOCKED` → stop and say why.

4. **Merge.** Join the two lists, drop duplicates (same § ref and type), and order them by the
   priority in [ambiguity-checks.md](references/ambiguity-checks.md). Each finding gets a proposed
   fix: the tightened text for its section, or a §8 row with a suggested owner and due. The spec's
   existing §8 questions join as their own group. No findings and §8 empty → say the spec reads one
   way, change nothing, and go to the handoff.

5. **Review with you, section by section,** in spec order (§1–§3, §4, §5, §6, §7), then §8. Each
   section's findings are shown with their fixes, then:
   - **medium:** one question: *Accept*, *Change these* (say which and how) or *Walk me through
     each*. A finding only you can answer (a number, a business rule, who owns it) gets its own
     question.
   - **hard:** one question per finding: *Resolve* (the fix, or your wording), *Defer to §8* or
     *Not an ambiguity*.
   - **easy:** the fixes that don't change behavior are applied and listed as assumptions, with one
     veto question; the others are asked as at medium.
   - **§8:** one question for the existing open questions: *Keep them open* or *Answer these*. An
     answer goes into the section it belongs to, and its §8 row is removed.

   Questions follow [ask-style](../_shared/ask-style.md). A defer needs an owner and a due date or
   stage; one left blank is asked once more. Scope creep you keep must trace to a §2 goal, and when
   it moves the size, the new size is proposed in the same question.

6. **Write each answer as it lands,** before the next question:
   - resolved → the fix goes into its section (the table in
     [ambiguity-checks.md](references/ambiguity-checks.md) says where);
   - deferred → a §8 row, `- [ ] <question>? Default now: <X>. — owner: <who>, due: <date or stage>`;
   - an agreed term → one line in the root `CONTEXT.md` (in a module, the module's), `- <term>:
     <definition>. Not <what it's confused with>.`, created with a `## Glossary` heading if
     missing; the spec uses that word;
   - a new size → `.size`, and the roadmap row's size when the feature has one.

   Once the spec has changed, set its `updated_at` to today.

7. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit per changed document, per write-and-commit: `docs(<scope>): <slug> spec.md (N resolved, M
   deferred)`, `docs: CONTEXT.md`, `docs(<scope>): <slug> .size`, `docs(<scope>): <slug> roadmap.md
   size`. Fail → no commits, and the handoff names what failed. Then the
   [handoff](../_shared/handoff.md):
   - **What I did:** the depth, each finding in one line (type · § · resolved, deferred or dropped),
     the §8 questions answered, the glossary terms added, `self-check: N/8 pass`, the commit SHAs.
   - **Review:** `spec.md`, plus `CONTEXT.md`, `.size` and `docs/roadmap.md` when they changed.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`, plus one `↳ or` line
     per trigger that holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `ux-full` (complex UX), `design-full` (a new module or integration, or a decision that's hard
     to undo), `data-model-full` (a schema change), `api-full` (a contract change), `tests-full`
     (L/XL, or when you want a test plan). In a module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk:

1. Every finding is resolved, deferred or dropped as not an ambiguity; none is left open.
2. The devil's-advocate (or its fallback) ran and read the spec itself.
3. Both AC floors still hold ([spec-rules.md](../spec-full/references/spec-rules.md)).
4. The forbidden-token scan of §5 finds nothing ([spec-rules.md](../spec-full/references/spec-rules.md)).
5. Every §4 role, and every term agreed in this run, is in the glossary.
6. Every §6 row has a numeric target and a measurement.
7. Every §8 question has an owner and a due date or stage.
8. When the spec changed, its `updated_at` is today, as MM/DD/YYYY.

## References

- [references/ambiguity-checks.md](references/ambiguity-checks.md): the eight types, where each fix
  goes, and the devil's-advocate prompt (steps 2–4 and 6).
- [../spec-full/references/spec-rules.md](../spec-full/references/spec-rules.md): the AC floors and
  types and the forbidden tokens (steps 5–6, Done when).
