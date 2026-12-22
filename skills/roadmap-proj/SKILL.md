---
name: roadmap-proj
model: inherit
effort: medium
argument-hint: "[--in <module>]"
description: >
  Breaks an idea into a living roadmap in docs/roadmap.md: a destination sentence, the steps
  (cited from the brief, sized XS–XL, or marked fog), what's undecided or out of scope, the
  dependency graph, and the waves that show what can run in parallel. Use when the user says
  "roadmap", "break this down", "what depends on what", "what can run in parallel", or types
  /dh-rig:roadmap-proj. Needs an idea brief or a PRD; proposes the cut and asks once. It orders
  the work, with no scores and no dates. A module with its own level gets its own roadmap, and
  stands as one module step in the project's.
---

# roadmap-proj

Writes `docs/roadmap.md`: where the product is going, how the idea breaks into steps, what depends
on what, and in which order and parallel lanes the steps are walked. It comes before any feature;
spec-full and plan-feature then build one step at a time under `docs/features/<slug>/`. Whoever
owns the product's direction confirms it. The scope is whatever you bring, a whole product, an epic
or one feature: a small request gets a short roadmap, never a refusal and never padding.

A module with its own level ([wrappers](../_shared/wrappers.md)) has its own roadmap, written by
this skill run there. In its parent's roadmap, that module's whole direction is one module step,
whose status is read from the module's roadmap.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Sync hooks](#sync-hooks) · [Done when](#done-when) · [References](#references)

## Fast path

**When:** `docs/roadmap.md` exists and the change is small: refresh the statuses, or add, move or
resize one step. Anything else (a first roadmap, a new cut) → [Steps](#steps).

1. Where you are, and the wrapper (step 1).
2. Refresh each status from `docs/features/` and the merged PRs, a module step from its module's
   roadmap (step 2).
3. Draft only the change: the step with its source and size, its deps, the waves it moves
   (step 4); lookups only for what it raises (step 5).
4. Review once (step 6), write it (step 7), check, commit, hand off (step 8).

**Still holds:** every step cited from its source; no scores and no dates; a module's files read,
never edited.

**Open only when needed:** [size-matrix](../_shared/size-matrix.md) when a step is sized;
[lookup-order](../_shared/lookup-order.md) and the [agent-roster](../_shared/agent-roster.md) for a
lookup; the [template](templates/roadmap.md) only to check a section's shape.

## Rules

- **Write nothing in Plan Mode, headless, or outside a repo.** Headless means a question your
  message doesn't answer ([headless](../_shared/ask-style.md#headless)). The roadmap comes back in
  the conversation, with no files and no commits.
- **No source, no step.** Every step cites the section of the brief or PRD it comes from, and the
  cite has to resolve. Scope the source doesn't support isn't added.
- **One destination sentence:** what is true once the last step ships. It's written before the
  steps and checked after them; a step that moves nothing toward it is scope that crept in.
- **Steps are increments, not layers.** Each one leaves the product better for someone (UI, API
  and data as needed), never "backend", "frontend" or "tests".
- **Fog is a size.** When a step's question can't be stated precisely yet (stated, not answered),
  its Size is `fog` and its substance goes to Not yet specified as one area, never pre-cut into
  tasks. A fog row never gets XS–XL and never enters a wave.
- **Edges live only in the graph.** Each one names two step ids and a one-line reason (data model,
  UI zone, auth). No real blocker, no edge: a made-up edge serializes work that could run in
  parallel.
- **Steps in one wave don't share a zone,** so they can run as parallel lanes, for example in
  worktrees. Zones come from the map; with no map, a zone that isn't a real path is marked `(new)`.
- **Order, not scores or dates.** No RICE, no priority numbers, no dates outside Shipped. A step's
  solution lives in its spec, and a decision is linked, never restated.
- **Your roadmap stays yours.** An existing `docs/roadmap.md` is updated in place. Shipped rows are
  history and are never re-planned; a step with a `docs/features/<slug>/` keeps its real status.
- **You make the cut.** The decomposition happens here, with you; agents only answer lookups.
- **A module is a step, never a feature.** A step that is a module's whole direction is a module
  step: it links the module's roadmap (its map, before it has one), is never spec'd from here,
  and its Status is read from the module's roadmap. Its Step text is the module's name and that
  link, nothing more: what the module builds lives in its own docs. An edge to or from it gives a
  reason that never names the module's parts (`built on billing`), and Decisions so far never
  lists the module's own decisions. A step that crosses levels is split: each
  level's part in its own roadmap. What a step needs from another level goes under Needs from
  other levels, never in as a step; a change to a module this level
  [builds on](../_shared/wrappers.md#builds-on) is part of the step, not a need.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it.
- **Required: a source**, checked in this order: a document your message names;
  `docs/features/<slug>/idea-brief.md` when you give a slug; `docs/idea-brief.md`; a PRD or vision
  note under `docs/`. In a module, also the parent roadmap's module step for it, cited by its
  file and step number.
- Read when it's there:
  - `docs/architecture.md`: `mode`, the foundation, and the module inventory (the zones); in a
    module, its Parts, inside its `owns`;
  - `docs/design-system.md`: the UI zones;
  - `docs/features/*/`: the existing features and how far each has got;
  - `docs/roadmap.md`: the roadmap from an earlier run;
  - each module step's `<module>/docs/roadmap.md`, for its status;
  - `.claude/dh-rig.local.md`, for `auto_commit` and the agents' models; missing → defaults. This
    skill never creates or changes the settings file.

## Steps

1. **Check where you are.** Plan Mode, headless, or not a git repo → no-write mode for the rest of
   the run. Then find the wrapper ([wrappers](../_shared/wrappers.md#finding-the-wrapper)): the
   roadmap is that level's, and nothing outside its docs is written.

2. **Find the source.** Per Inputs; several and none named → ask once which. None → say there's
   nothing to decompose, point to `/dh-rig:interview-full` (it writes the brief), and stop.
   - A brief whose `outcome` isn't `ready-for-roadmap` → say so in one line and go on.
   - No map → say in one line that the zones will be unverified, and go on.
   - An existing roadmap → this run updates it: first refresh each status from `docs/features/`.
     A step at `in review` whose PR is merged (`gh pr list --state merged --head <branch>`, or
     the branch merged into the main branch) → `shipped`, with a Shipped row: the step, the merge
     date (`MM/DD/YYYY`) and a link to the PR, or the changelog when there is one. Can't tell →
     it stays `in review`, said in the handoff.
   - **A module step** takes its Status from the module's roadmap: `idea` while nothing there is
     past `idea` (or the module has no roadmap yet), `building` once a step there is, `shipped`
     when every step there is shipped and no `fog` row is left; it gets its Shipped row then,
     with the module roadmap's last merge. The module's files are read, never edited.

3. **The skeleton first, on a new project.** The map says `mode: greenfield-bootstrap`, or the repo
   is empty with no features besides `_scaffold/` → step 1 is "Project skeleton" (scaffold-proj),
   cited from the map's foundation, or from the brief when there's no map. Already built (the map
   says `mode: current` and `docs/features/_scaffold/` exists, or a `chore: materialize the
   skeleton` commit is there) → that row is `shipped`, with the commit in Shipped. In a new module,
   the same holds for "Module skeleton" (`/dh-rig:scaffold-proj --in <module>`), and the commit to
   look for is `chore(<module>): materialize the skeleton`.

4. **Draft the cut.** Following the Rules: the destination, then the steps with their source and a
   size per the [size matrix](../_shared/size-matrix.md), the fog areas, what's out of scope, the
   open decisions, the decisions so far (one line and a link each), the edges and the waves. Each
   open decision gets a Type (`research`, `prototype`, `grilling` or `task`) and an Owner (`agent`
   or `human`, a role, never a name); a question about what someone wants is `grilling`, owned by
   a `human`.
   - **At a parent,** a step that is one module's whole direction is a module step (Rules); a
     module that has no map yet gets the step all the same, and the handoff points to
     `/dh-rig:init-proj --in <module>`.
   - **In a module,** every zone is inside its writable paths, the code of the modules it builds
     on included ([wrappers](../_shared/wrappers.md#builds-on)).
   - **At any level,** what a step needs that another level owns and this one doesn't build on
     (the hub's wiring, a shared library, a root migration, a module's code) goes under Needs from
     other levels, with the command that raises it there, never into a step.

5. **Close the lookups.** Drafting raises two kinds of question: judgment, which only you can
   answer ("is this in scope", "which matters more") and which waits for step 6; and lookups
   ("where does X live", "do these two steps touch the same files", "is there a library for
   this"). Answer the lookups yourself first, per the [lookup order](../_shared/lookup-order.md).
   For what's still open, dispatch `dh-rig:explorer` with the code questions and
   `dh-rig:researcher` with `mode: fact-check` with the outside ones, in one message so they run
   together (models per the [agent roster](../_shared/agent-roster.md)); not available → the
   tool's own read-only helper with the same prompt; no helper → answer inline. The prompt
   carries what the [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists, names
   for each outside question the step or decision its answer affects (the researcher stops
   without one), and asks for each answer in one line with one citation (`file:line` or a URL).
   An answer without a citation is dropped and its question becomes an open decision of type
   `research`. No lookups → skip this and say so.

6. **Review it with you, once.** Present the draft in prose: the destination, the steps by name
   (not by id), the fog and the waves; the mermaid graph goes to the file, not the terminal. Then
   ask one question, using the tool's question tool, else plain text, waiting for the answer:
   which steps to merge, split or drop (the ones you'd flag, plus the open decisions step 5
   couldn't close), and whether the waves stand or what moves. No fog and no open decisions → add
   one option, "skip the file": a clear, short plan is one more file to keep current, and
   spec-full can start right away. Say that once; it's your call.

7. **Write it as it's decided.** Skip the file → write nothing and go to the handoff. Otherwise
   copy the [template](templates/roadmap.md) to `docs/roadmap.md` (update: edit the existing file)
   and write the destination and each row, edge and wave as your answer settles it, per
   [write-and-commit](../_shared/write-and-commit.md). Then fill what's left, the mermaid graph
   (checked per [mermaid-check](../_shared/mermaid-check.md)) and `updated_at`.

8. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit, `docs: roadmap.md` (in a module, `docs(<module>): roadmap.md`), per write-and-commit.
   Fail → no commit, and say what failed. Then
   the [handoff](../_shared/handoff.md), one line each:
   - **What I did:** created or updated (what changed), the number of steps and of fog areas, the
     commit with its short SHA, and `self-check: N/N pass` or the items that failed.
   - **Review:** `docs/roadmap.md`.
   - **Run next:** name the first unblocked step as the file names it, then `/clear` (recommended)
     and the command on its own line: `/dh-rig:spec-full <slug>` or `/dh-rig:plan-feature <slug>`;
     the skeleton → `/dh-rig:scaffold-proj` (no map yet → `/dh-rig:init-proj`); fog in the way first
     → `/dh-rig:interview-full <area>`. With no map, add one line: run `/dh-rig:init-proj`, then
     this skill again to re-cut the waves. A module step first → `/dh-rig:roadmap-proj --in
     <module>` (no module map yet → `/dh-rig:init-proj --in <module>`). In a module, every command
     carries `--in <module>`, and each line under Needs from other levels gets its command too.

   No-write mode: the roadmap goes in the conversation, with no files and no commits.

## Sync hooks

Other skills keep each step's status current. Each one edits the row itself and commits it as its
own document. It finds the step by the row's link to `docs/features/<slug>/`. A row with no link
yet (an `idea` step) is matched by its Step text against the feature, with one question when more
than one row fits or none clearly does; headless, an unclear match is left alone and the handoff
says so. The first skill that moves a step past `idea` adds the link in the same edit.

- **spec-full:** `spec'd`, and links `docs/features/<slug>/`. Writing the spec clears the fog, so
  a `fog` size becomes a real one in the same edit. A spec'd feature with no row gets one, cited
  from its spec.
- **clarify-full:** only the size, when a change of scope moves it.
- **build-full and execute:** `building`, at the start, before the first task.
- **ship-full and pr:** `in review`, before the PR opens.
- **This skill's refresh:** `shipped`, with its Shipped row, once the PR is merged (step 2).
- None of them changes the graph or the waves; that happens only here, with you.
- Each edits only the roadmap of the level it works in ([wrappers](../_shared/wrappers.md)): a
  module's feature moves a row of the module's roadmap, never the project's. A parent's module
  step catches up when this skill refreshes the parent (step 2).

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the file from disk, or
the conversation copy in no-write mode:

1. Every step's source resolves: the document exists and the cited section is in it
   (`grep -F "<section>" <doc>`).
2. Every edge names two existing step ids, and every step in a wave comes after each of its
   dependencies.
3. Destination is one sentence.
4. Every zone in Execution path is a real path (`test -e`) or marked `(new)`.
5. The closed values hold: Size is XS–XL or `fog`, and each fog row points to Not yet specified;
   Status is `idea`, `spec'd`, `building`, `in review` or `shipped`, and each row from `spec'd` on links an
   existing `docs/features/<slug>/`; each open decision's Type and Owner are as in step 4; the
   frontmatter holds only `updated_at`.
6. No dates outside Shipped (neither `MM/DD/YYYY` nor `YYYY-MM-DD`), and `updated_at` is today.
7. With module levels ([wrappers](../_shared/wrappers.md)): each module step links a module
   map or roadmap that exists, its Status is `idea`, `building` or `shipped` and matches the
   module's roadmap, its Step text is only the module's name and the link, and no edge reason or
   decision names the module's parts or decisions. In a module, every zone is inside its writable
   paths, and nothing outside its docs changed.

## References

- [templates/roadmap.md](templates/roadmap.md): the roadmap (step 7).
- [size-matrix](../_shared/size-matrix.md): sizing a step XS–XL (step 4).
- [lookup-order](../_shared/lookup-order.md) and [agent-roster](../_shared/agent-roster.md): the
  lookups and their agents (step 5).
