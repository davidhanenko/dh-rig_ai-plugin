---
name: spec-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>] [--depth=easy|medium|hard]"
description: >
  Turns a feature idea into a reviewed spec, docs/features/<slug>/spec.md: the problem, goals and
  non-goals, user stories, acceptance criteria, NFRs with numbers, KPIs and open questions. Use
  when the user says "spec {slug}", "write the spec", "acceptance criteria for {slug}", or types
  /dh-rig:spec-full. Reuses an interview brief, asks only what's missing, walks you through the
  draft one section at a time, and has a clean-context critic check it. Sets the size and the
  roadmap row. A small edit you decided (drop or reword ACs) is applied directly, without the
  critic. For a plan without a spec, use plan-feature.
---

# spec-full

Turns an idea into `spec.md`: what the feature must do and how you'll know it works, in terms a
user can observe. tasks-full, tests-full, design-full, build-full and review-full copy its user
stories and acceptance criteria (ACs) by id, so the spec is the source of truth for "done". You own
the answers; the skill drafts, checks and asks only what it can't find out.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** a small edit you decided. `docs/features/<slug>/spec.md` exists, your message names the
change, and the change only drops or rewords existing ACs, with the user stories, NFR rows or §8
questions they take with them. Nothing is added; §1–§3 and the size stay. Anything else (a new AC
or story, a goal or scope change, a new size) → [Steps](#steps), critic included.

1. **Apply it** to `spec.md` as you said it. A reword whose new wording isn't given → one
   question for the wording; otherwise none. Set `updated_at`.
2. **Both floors again.** A user story left with no AC is dropped too when your message says so;
   otherwise one question: drop it, or add an AC (which leaves the fast path). An AC type left
   empty → `N/A (<type>): <reason>`, the reason asked when your message doesn't give it.
3. **Leftovers.** Grep the changed ids (`AC-NN`, `US-NN`) in `spec.md` and fix any mention left in
   the same edit. Then grep them in the feature's other files (`tasks.json`, `tasks/*.md`,
   `test-plan.md`, `screens.md`, `contracts/`) and list each hit for the handoff; those files
   aren't edited here.
4. **Check and commit.** [Done when](#done-when), all nine items; then one commit,
   `docs(<scope>): <slug> spec.md <ids> dropped` (or `reworded`).
5. **Hand off** per [handoff](../_shared/handoff.md): the change (before → after for a reword),
   `self-check: N/9 pass`, the SHA, the leftovers; Review: `spec.md`; Run next: `/clear`
   (recommended), then `/dh-rig:tasks-full <slug>` when `tasks.json` exists, so the tasks follow.

No critic, no ideation agents, no depth, no section-by-section review, no roadmap change: the
decision is already yours. Plan Mode → the edit comes back in the conversation. Headless → applied
when your message gives everything, otherwise stop with the one question.

**Still holds:** both floors; a reworded AC passes the forbidden-token scan and uses the glossary's
words. **Open only when needed:** [spec-rules](references/spec-rules.md), for a reworded AC. Nothing
else is opened.

## Rules

- **What and why, never how.** No datastore, framework, library or broker names in §1–§3, and no
  HTTP verbs, paths, status codes, error-code strings, payloads or SQL in §5. Those belong to
  design-full, api-full and data-model-full. The rules → [spec-rules.md](references/spec-rules.md).
- **Ask only what can't be found out.** What's in your message, the brief, the architecture map, a
  file or a link is read, not asked. Your answers are never invented, and headless runs don't guess.
- **Two floors, at every depth.** Every user story kept has at least one AC, and each of the five AC
  types has an AC or `N/A (<type>): <reason>`. Depth changes how much you're asked, never what's
  covered.
- **Write as you go.** Each section lands in `spec.md` as soon as it's settled
  ([write-and-commit](../_shared/write-and-commit.md)). Commits come once, after the checks pass.
- **Where it writes.** Plan Mode: the spec comes back in the conversation, with no files and no
  commits. Headless ([what counts](../_shared/ask-style.md#headless)): stop before the first
  question only you can answer, and say what it is; with no `docs/architecture.md`, the stop also
  repeats the `/dh-rig:init-proj` line. Outside a git repo: files are written, nothing is
  committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: kebab-case. Not given → propose one from the idea, without asking. A slug that names a
  module with its own level writes nothing ([wrappers](../_shared/wrappers.md#a-module-is-never-a-feature)).
- Read when it's there; none of it is required:
  - your message, and any ticket, link or path it names (read in the
    [lookup order](../_shared/lookup-order.md));
  - the idea brief, `docs/features/<slug>/idea-brief.md`, else `docs/idea-brief.md`
    → [brief-reuse.md](references/brief-reuse.md);
  - `docs/architecture.md`. Absent → one line suggesting `/dh-rig:init-proj`, then go on;
  - the root `CONTEXT.md`: its `## Glossary` names the roles and terms the spec must use. In a
    module, each level's, nearest first; the nearest definition of a term wins;
  - `docs/features/<slug>/.size`;
  - `docs/adr/README.md`, opening only the Accepted ADRs whose area this feature touches;
  - `.claude/dh-rig.local.md`: `interview_depth`, `judgment_model`, `auto_commit`. Missing → the
    defaults in [settings-file](../_shared/settings-file.md). This skill never creates or changes it.

## Steps

1. **Set the depth.** `--depth=`, else `interview_depth`, else `medium`. Say it in one line, with
   what it does on this run. You can change it at any point.
   - **easy:** I decide what can be undone later, list those assumptions, and you veto them in one
     question.
   - **medium:** one review question per section.
   - **hard:** one question per item, with the trade-off spelled out.

   ([interview-depth](../_shared/interview-depth.md)).

2. **Get the idea.** Brief there → reuse it per [brief-reuse.md](references/brief-reuse.md): take
   what's settled, ask only what the spec still needs. No brief → your words are the starting
   point; no idea given → ask for it in 1–3 sentences. Then ask what's still unclear about the
   problem, who it's for, what success looks like and the limits. Ask one question at a time, only
   the ones whose answers change the spec (easy: only the ones that can't be undone). Questions
   follow [ask-style](../_shared/ask-style.md). Once the idea is clear, copy the
   [template](templates/spec.md) to `docs/features/<slug>/spec.md`.

3. **Check the approach, only when it could change** ([ideation.md](references/ideation.md)):
   - an outside fact or how others solve it could change the approach → `dh-rig:researcher`,
     `mode: competitive`;
   - the change touches access, data or a public contract, or is hard to undo →
     `dh-rig:devils-advocate`, `mode: failure`;
   - hard depth, or you ask → also `dh-rig:strategist` (three approaches), `dh-rig:analyst` and a
     RICE score.

   Nothing applies, or the brief already settled it → no agents. Settled → one line on the
   approach, without a question. Otherwise you confirm it in one question. It becomes §1 ¶3.

4. **Keep terms in the glossary as they come up.** A new or unclear domain term is added to the
   root `CONTEXT.md` (in a module, the module's) right away, as one line, `- <term>: <definition>.
   Not <what it's confused with>.` If the file doesn't exist, it's created with a `## Glossary`
   heading. §4 roles and §5 terms use the glossary words exactly.

5. **Draft §1–§8** per [spec-rules.md](references/spec-rules.md). It holds where each section comes
   from, the five AC types and the forbidden tokens. The map informs §1, §3 and §6. §1–§3 are
   written to disk as soon as they're drafted. No `.size` yet → propose one from the draft per
   [size-matrix](../_shared/size-matrix.md), naming the signal that decides it ("M: adds a new
   API"). It's reviewed with §1–§3.

6. **Review with you, section by section:** §1–§3 with the size, then §4 user stories, §5 ACs,
   §6 NFRs, §7 KPIs. Each section is shown whole, then:
   - **medium:** one question: *Accept*, *Change these* (say which items and how), or
     *Walk me through each*;
   - **hard:** one question per item: *Accept*, *Fix it*, *Move to an open question* (owner and due
     date required) or *Throw it out*; ACs also offer *Add another AC*;
   - **easy:** the assumptions list from step 1 and the whole draft, with one veto question.

   An NFR is a number with a measurement, never an adjective; unknown → an open question in §8. A
   KPI with an unknown baseline gets a way to measure it, or an open question. Each change goes into
   the edits-log (the critic's input; [critic](../_shared/critic.md#the-edits-log)). After each §5
   change, both floors are checked again: a user story left without an AC, or an empty AC type,
   gets a new AC to review (an `N/A` type needs its reason). A whole dropped user story is fine. Each
   section is written as soon as it's settled; §8 gets each open question right away. Then write
   `.size`.

7. **Critic,** on every full run (a small edit takes the [fast path](#fast-path) and skips it).
   Dispatch `dh-rig:critic` with [critic.md](references/critic.md), at the model and
   effort set in [agent-roster](../_shared/agent-roster.md). It reads `spec.md` from disk. Each
   finding is one question: *Revert*, *Amend* or *Keep, with a reason*; the reason becomes a §1 ¶4
   override line. Accepted changes are patched in at once. Critic unavailable → a general-purpose
   agent with the same prompt.

8. **Roadmap.** `docs/roadmap.md` has the feature's row (found per roadmap-proj's
   [Sync hooks](../roadmap-proj/SKILL.md#sync-hooks)) → set `Status: spec'd`, link the folder,
   and replace a `fog` size with the real one. No row → add one, citing this spec. No roadmap →
   skip.

9. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit per changed document, per write-and-commit: `docs(<scope>): <slug> spec.md`,
   `docs(<scope>): <slug> .size`, `docs: CONTEXT.md`, `docs(<scope>): <slug> roadmap.md spec'd`.
   Fail → no commits, and the handoff names what failed. Then the [handoff](../_shared/handoff.md):
   - **What I did:** the spec, the depth, the size and where it came from, the agents that ran, the
     glossary terms added, `self-check: N/9 pass`, the commit SHAs.
   - **Review:** `spec.md`, `.size`, plus `CONTEXT.md` and `docs/roadmap.md` when they changed.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`, plus one `↳ or` line
     per trigger that holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `clarify-full` (§8 open questions or a vague AC), `ux-full` (complex UX), `design-full` (a new
     module or integration, or a decision that's hard to undo), `data-model-full` (a schema change),
     `api-full` (a contract change), `tests-full` (L/XL), `roadmap-proj` (XL that splits into
     several features), `init-proj --in <module>` (at the project level, the idea is one module's
     whole direction). L/XL → the long path in one line. No `docs/architecture.md` → also
     `/dh-rig:init-proj`, which writes the map the next skills read. In a module, every command
     carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk.
The critic covers coherence; these are the counted items:

1. Every template heading is there, filled or `<!-- N/A: reason -->`, and no template comments or
   placeholders are left.
2. Every user story in §4 has at least one AC in §5, by `US-NN` tag.
3. Each of the five AC types has an AC, or `N/A (<type>): <reason>` in §5.
4. The forbidden-token scan of §5 finds nothing ([spec-rules.md](references/spec-rules.md)).
5. Every §4 role is in the glossary.
6. Every §6 row has a numeric target and a measurement.
7. Every §8 question has an owner and a due date or stage.
8. `.size` holds exactly one of `XS`, `S`, `M`, `L`, `XL`.
9. The frontmatter `updated_at` is today, as MM/DD/YYYY.

## References

- [references/brief-reuse.md](references/brief-reuse.md): reusing an interview brief (steps 2–3).
- [references/ideation.md](references/ideation.md): when each agent runs and what it returns (step 3).
- [references/spec-rules.md](references/spec-rules.md): section sources, AC types, forbidden tokens (steps 5–6, Done when).
- [references/critic.md](references/critic.md): what the critic gets and checks (step 7).
- [templates/spec.md](templates/spec.md): the spec (step 2).
