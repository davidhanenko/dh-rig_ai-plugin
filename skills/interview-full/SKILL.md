---
name: interview-full
model: inherit
effort: high
argument-hint: "[<slug>] [--in <module>] [--depth=easy|medium|hard]"
description: >
  Clarifies and stress-tests an idea before it becomes a roadmap, a spec or a plan, when its
  problem, outcome, scope or key assumptions aren't settled. Use when the user says "interview
  {slug}", "idea brief", "stress test this idea", "grill the idea", or types
  /dh-rig:interview-full. Asks one question at a time and only what it can't find out, checks the
  facts that could change the decision, and writes a short brief to
  docs/features/<slug>/idea-brief.md, or docs/idea-brief.md for a product, or for a module with
  its own level, inside that module's folder. Writes no code and no spec.
---

# interview-full

Turns an idea that isn't settled into a decision you can trace: which problem, for whom, within
which limits, and what still needs evidence. You own the answers; the skill runs the conversation.
Helpers only look up facts or critique. They never ask you anything.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** your message already settles most of the problem, the outcome and the scope; one or two
unknowns are left. Anything else → [Steps](#steps).

1. The ceiling in one line (step 1); classify the idea and pick the brief's path (step 2).
2. Ask only the unknowns that could change the direction, one at a time; the brief goes to disk
   after your first real answer (step 3).
3. Facts and the stress test only when one could change the decision (steps 4–5); often none.
4. Recommend and close (step 6); check, commit, hand off (step 7).

**Still holds:** one question at a time; only what can't be found out; your answers never
invented; no code and no spec.

**Open only when needed:** [research](references/research.md) when a fact must be checked or the
critic called (steps 4–5). The [template](templates/idea-brief.md) is always read.

## Rules

- **Write nothing outside a repo, in Plan Mode, or when no one can answer.** Outside a repo or in
  Plan Mode, the brief is returned in the conversation. Headless: stop before the first write or
  helper and say what needs an answer. Example answers and simulated choices aren't your answers.
- **Your first words stay as written.** §1 is the raw idea, word for word. Later changes go to §7,
  never over §1.
- **Ask only what can't be found out.** What's in the conversation, a file or a link is read, not
  asked. You're asked about intent, tradeoffs and what only you have seen.
- **Every claim says where it comes from:** owner-reported, source-verified (a file or page that
  was actually read), assumption, or unknown. Agreeing with a recommendation is a decision, not
  evidence for its facts. A predicted failure is never an observed incident.
- **No "ready" without the basis.** A blocking unknown or an unconfirmed consequential choice rules
  out both ready outcomes. Running out of questions or research keeps the blocker; it never means yes.
- **Don't overwrite another idea.** A brief at the target path that's about something else → ask
  how the two relate before writing anything.

## Inputs

Nothing is required. Read when it's there:

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it;
- your message, and any ticket or link you give;
- the brief at the target path (step 2);
- CLAUDE.md and `docs/architecture.md`;
- code, only to answer a named question, in the [lookup order](../_shared/lookup-order.md). No full
  scan and no `init-proj` run;
- `interview_depth` from `.claude/dh-rig.local.md`; missing → `medium`. This skill never creates or
  changes the settings file.

A slug isn't required: reuse the one given, else propose one without asking, unless it's unclear
which idea is meant.

## Steps

1. **Set the ceiling.** `--depth=easy|medium|hard`, else `interview_depth`, else `medium`. At most
   4 / 10 / 15 questions to you. Every question counts, including "which idea" and the final
   confirmation; keep one in reserve to confirm a consequential choice. There's no minimum: stop as
   soon as the direction is clear. Say the ceiling in one line. You can change it mid-run. Depth
   doesn't decide research or critique; facts and risk do (steps 4 and 5).

2. **Read and classify.** Take the inputs, then place the idea:
   - a **feature or technical change** in this codebase → `docs/features/<slug>/idea-brief.md`;
   - a **product or whole project** → `docs/idea-brief.md`; in a module with its own level, the
     **module's whole direction** goes there too, in the module's folder;
   - at the project level, **one module's whole direction** (several features inside one module's
     folder) is neither: it isn't a feature ([wrappers](../_shared/wrappers.md#a-module-is-never-a-feature)).
     One question (it counts): *Give the module its own level first* (Recommended: stop, and run
     `/dh-rig:init-proj --in <module>`, then this skill with `--in <module>`), or *Keep it at the
     project level* as a product brief;
   - unclear → ask (it counts).

   Not for this skill: a bug that's ready to fix → `fix-aid`; a feature that's already settled →
   `spec-full` or `plan-feature`; a non-engineering idea → say so, offer a plain discussion, write
   nothing. List what's known and which unknowns could change the decision.

3. **Ask, one question at a time.** Pick the question whose answer can change the direction, the
   scope, or whether to go ahead at all.
   - Intent or a tradeoff → ask you.
   - A fact that can be found → read it or look it up (step 4).
   - It needs new observations → name the experiment or the data source.

   What to probe: the concrete problem, who's affected, the outcome you'd see, the constraints, what's
   out of scope, and how people work around it today. An answer shows a new assumption → dig into it;
   the position is clear → move on.

   Facts and experience: open text, no recommended answer. Decisions: 2–4 real choices; recommend
   one only with a reason taken from what's known, and never pad a menu. Keep questions short and
   explain unfamiliar terms. Use the tool's question tool when there is one, else ask in plain text
   and wait; no answer is never a yes. A correction updates the record at once.

   **Write as you go** ([write-and-commit](../_shared/write-and-commit.md)): after your first real
   answer, copy the [template](templates/idea-brief.md) to the target path (§1 = your raw words,
   `outcome: needs-evidence` until step 6), then write each section as soon as it settles. The same idea already on disk →
   patch only the sections that changed.

4. **Check the facts that could change the decision,** per [research.md](references/research.md):
   the project first, then primary external sources. Quick → inline; otherwise `dh-rig:researcher`
   with `mode: fact-check`. Read what it cites before relying on it. Go back to step 3 only for a
   new decision or a contradiction, never to repeat an answered question.

5. **Stress-test the direction.** Use the lens that could change a decision, not all of them:

   | Lens | Use when | Example question | Record |
   |---|---|---|---|
   | Premortem | The change is costly or uncertain | "Six months on we roll this back. What's the likeliest reason?" | The assumption, and a check that could disprove it |
   | Second order | Success adds load or ownership | "If use doubles, who runs it and which limit is hit first?" | The unknown owner or capacity |
   | Naive listener | The value or audience is vague | "What would a user do differently after this?" | The outcome in the user's terms |
   | Inversion | A solution was picked before the problem | "Could what exists already solve this with a config change?" | The reuse or no-change option; read the mechanism before claiming it works |
   | Cost of waiting | Urgency drives the scope | "What happens if this waits a month?" | The reported deadline, or "no urgency established" |
   | The other team | Another team owns a dependency | "What has that team actually agreed to?" | Agreement vs assumption; never speak for them |

   Check what applies: the behavior users or consumers must keep, what can't be restored if it
   fails, who monitors and decides a rollback, and what would tell real success from apparent success.

   A consequential change to access, data or a public contract, a commitment that's hard to undo,
   or your request for a stress test → `dh-rig:devils-advocate` with `mode: interview`, per
   research.md, at every depth. A finding that changes intent or the accepted risk goes to you.

6. **Recommend and close.** Sum up the direction, the strongest evidence, the weakest assumption
   and the tradeoff. Offer a simpler, reuse or no-change option when it's credible; never invent
   alternatives. Ask whether you accept (it counts). Set `outcome` in the frontmatter, with the
   reasons in §7: `ready-for-feature`, `ready-for-roadmap`, `needs-evidence`, `reframe` or `stop`.
   You say "summary" → stop asking and record the real state; whatever wasn't confirmed stays
   unconfirmed.

7. **Check, commit, hand off.** Finish the sections not yet on disk and run **Done when** (fix and
   re-check at most twice). Pass → one commit, `docs(<scope>): <slug> idea-brief.md`, holding only
   the brief, per write-and-commit. Fail → no commit, and say what failed. Then the
   [handoff](../_shared/handoff.md), one line each:
   - **What I did:** the brief path, the outcome, the weakest assumption, the commit SHA,
     `self-check: 5/5 pass` (or the failing items).
   - **Review:** the brief.
   - **Run next,** with `/clear` (recommended) before a command: `ready-for-feature` →
     `/dh-rig:spec-full <slug>` (acceptance criteria) or `/dh-rig:plan-feature <slug>` (the quick flow);
     `ready-for-roadmap` → `/dh-rig:roadmap-proj`; otherwise the evidence to get, the question to
     reframe, or why to stop. No `docs/architecture.md` → also `/dh-rig:init-proj`, which writes
     the map the next skills read. In a module, every command carries `--in <module>`.

   No-write mode: the brief goes in the conversation, with no files and no commit.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the brief from disk,
or the conversation copy in no-write mode:

1. All eight template headings are there, none empty ("None identified" counts).
2. No template comments or placeholders are left.
3. The frontmatter is exactly `outcome` / `owner` / `updated_at`: one of the five outcomes, a
   named owner or `unassigned`, today as MM/DD/YYYY.
4. §1 matches your first words exactly.
5. Written: the file is at the target path under the Git root. No-write mode: no brief file and
   no commit.

Also checked, though not counted: every material claim has a class and an origin; accepted
decisions are kept apart from proposals; cited sources were actually read; every blocking unknown
has its consequence, a check and an owner; the outcome agrees with the blockers and your answers;
technology names appear only in quotes, evidence or constraints you set, never as new design
choices. No section is padded to look full.

## References

- [references/research.md](references/research.md): how to look up facts and call the critic (steps 4–5).
- [templates/idea-brief.md](templates/idea-brief.md): the brief (step 3).
- spec-full reads the brief per [brief-reuse.md](../spec-full/references/brief-reuse.md).
