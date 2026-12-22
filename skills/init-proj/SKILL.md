---
name: init-proj
model: inherit
effort: medium
argument-hint: "[--in <module>] [refresh | reuse]"
description: >
  Maps the project into docs/architecture.md, the file the other dh-rig skills read instead of
  scanning the code again: the stack, the modules, the conventions, the UI to reuse, the build and
  test commands. Use when the user says "map the codebase", "architecture map", "set up a new
  project", "lay the foundation", or types /dh-rig:init-proj. Adopts an architecture doc that
  exists; on an empty repo it proposes a foundation to confirm, records hard-to-undo picks as ADRs
  and plans the skeleton for scaffold-proj. Run inside a module's folder or with --in <module>, it
  gives that module its own level (a map, roadmap and features of its own), or plans a new module
  on the project's stack.
---

# init-proj

Writes `docs/architecture.md`: what the system is, so spec-full, design-full, data-model-full,
build-full and the others read one file instead of scanning the code each time. On existing code it
records what's there. On an empty repo it decides the foundation with you and plans the skeleton for
scaffold-proj. You own the architecture: you confirm the map matches reality, or you choose the
foundation.

In a module's folder, or with `--in <module>`, it gives that module a level of its own
([wrappers](../_shared/wrappers.md)): a module map, read by every skill that works there on top of
the project's map. That's how a module stops being filed as one feature and gets a roadmap and
features of its own.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** `docs/architecture.md` exists with a `reflects_commit`. Anything else (no map, an empty
repo, opting a module in) → [Steps](#steps).

1. Where you are (step 1); no qmd offer, since it isn't the first run (step 2).
2. The mode, from the diff since `reflects_commit` (step 3): fresh → reuse or refresh, as your
   message says, else one question; stale → only the modules it touches.
3. Re-scan only those folders with the explorer (step 4), and update only the rows and sections
   they touch (step 5).
4. The knowledge layout as it is (step 12); check, commit, hand off (step 13).

**Still holds:** the map follows the code; `reflects_commit` is the HEAD the scan read.

**Open only when needed:** the [map template](templates/architecture.md) when a section is
missing; [mermaid-check](../_shared/mermaid-check.md) when the C4 changes;
[knowledge-layout](../_shared/knowledge-layout.md) when the layout changes.
[foundation](references/foundation.md) is never needed here.

## Rules

- **Write nothing outside a repo, in Plan Mode, or headless.** Outside a git repo, stop and say why:
  the map records the commit it reflects. In Plan Mode, or headless with a question your message
  doesn't answer ([headless](../_shared/ask-style.md#headless)), the scan still runs read-only and
  the map comes back in the conversation, with no files and no commits.
- **Scan once.** The map exists so later skills don't scan again. A stale map is refreshed where the
  code changed, not rebuilt.
- **Cite it or leave it empty.** Every convention cites a `file:line` that exists. A key with no
  evidence stays `""`. Nothing is guessed: a made-up map is worse than none.
- **Your files stay yours.** An architecture doc the project already has is adopted where it is:
  init-proj adds its frontmatter and the sections it lacks, and never deletes, moves or rewords
  your text. The same goes for CLAUDE.md and `.claude/settings.json`.
- **Ask only what can't be found out.** The mode, the freshness, the stack and the commands are read
  from the repo. On an empty repo you're asked about intent and the foundation, never about
  features: those belong to spec-full or plan-feature, one feature at a time.
- **The foundation is a recommendation.** One set of defaults that fit together, each explained in
  plain words; you confirm or change it. Say "walk me through it" or "let me pick" to get one
  question per choice.
- **A module's level is opt-in.** A folder below the root gets its own map only after you confirm
  it, and only once the project has its map. The module's map holds what's the module's own and
  what differs; the rest is read from the project's map, never copied.

## Inputs

Nothing is required. Read when it's there:

- your message: a path to limit the scan, "refresh" or "reuse"; `--in <module>` to work at a
  module's level instead ([wrappers](../_shared/wrappers.md#finding-the-wrapper));
- `docs/architecture.md`, or the architecture doc CLAUDE.md links to (`docs/ARCHITECTURE.md`,
  `ARCHITECTURE.md`, …); this becomes the output file;
- root `CLAUDE.md` and `docs/adr/`; in a module, also the project's map and the module's own
  `CLAUDE.md` and `docs/adr/`;
- on an empty repo, the product brief `docs/idea-brief.md` from interview-full: §1–2 give the
  intent and the kind of product;
- `.claude/dh-rig.local.md`, for the explorer's model and `auto_commit`; missing → defaults. This
  skill never creates or changes the settings file.

## Steps

### Every run

1. **Check where you are.** Not a git repo → stop (Rules). Plan Mode or headless → no-write mode
   for the rest of the run. Then find the wrapper
   ([wrappers](../_shared/wrappers.md#finding-the-wrapper)). A module wrapper → every step below
   runs on it, limited to its `owns` paths. A folder below the root that isn't a wrapper yet, from
   `--in` or from where you are → the module steps (9–11) come first.

2. **Offer qmd, on the first run only** (no map with a `reflects_commit` yet). Check `command -v qmd`:
   - installed, this repo not indexed → offer `qmd collection add . --name <repo>`, then
     `qmd embed` (markdown only; `--mask` with the source extensions indexes code too);
   - missing → say in one line what it saves: every lookup ([lookup order](../_shared/lookup-order.md))
     searches an index instead of reading files, which costs fewer tokens. Offer
     `npm install -g @tobilu/qmd` (Node 22+; on macOS also `brew install sqlite`), then the two
     index commands.

   Yes → run them. No → go on; every skill works without qmd. Installed and indexed → say nothing.

3. **Pick the mode.**
   - **Fresh map** (`git diff --name-only <reflects_commit>..HEAD` changes nothing outside
     `docs/`): your message says reuse or refresh → do that; otherwise ask once. Reuse → say so and
     stop.
   - **Stale map:** group that diff by top-level module and re-scan only those folders (step 4);
     update only the rows and sections they touch. Re-scan everything when the diff touches more
     than half the modules or `reflects_commit` no longer resolves.
   - **A doc with no `reflects_commit`** (written by hand) → adopted in step 5.
   - **No map:** source beyond config files → existing code, steps 4–5. Empty, or only a bare
     manifest such as `package.json` or `go.mod` → empty repo, steps 6–8.
   - **In a module,** the diff is limited to its `owns` paths. At the project level, changes inside
     a module with its own map refresh only that module's inventory row: the rest is its map's
     business.

### Existing code

4. **Scan with the explorer.** Dispatch `dh-rig:explorer` with `model: sonnet`
   (a whole repo needs more than a lookup), one subtree per dispatch on a large repo. Not
   available → the tool's own read-only helper with the same prompt; no helper → scan inline, one
   module at a time. The prompt carries the scope and what the
   [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists. Ask for:
   - the language, frameworks and versions, and the build, test, lint and migration commands the
     repo actually uses;
   - the top-level modules, their layers, and where each is wired;
   - the conventions, with one cited example each: wiring, errors, IDs, tests, migrations, and how
     modules talk to each other;
   - the datastores and how they're reached;
   - two or three features to copy from;
   - with a frontend: the component library, tokens, styling approach, shared primitives, data
     fetching, and one screen to copy from.

   A large repo → one dispatch per subtree. Don't cut the frontend part short: it's the UI that
   design-full, tasks-full and build-full reuse and review-full checks against, so a gap here lets
   a second design system in.

   A module with its own map isn't scanned inside: it gets its inventory row, linked to its map.
   **In a module,** the scope is its `owns` paths, and the explorer is also asked for the module's
   interface: what the rest of the project calls in it, what it calls outside itself, and where the
   hub wires it, each by `file:line`. What the project's map already says (the stack, the
   commands, the shared conventions) isn't asked again: only where the module differs.

5. **Write the map as reports come in.** On the first report, copy the
   [template](templates/architecture.md) to `docs/architecture.md`, or put its frontmatter on top
   of the adopted doc. Write each section as soon as it's put together
   ([write-and-commit](../_shared/write-and-commit.md)), never all at the end. The keys come from the
   scan, else `""`; `reflects_commit` is the short HEAD, `updated_at` today. An adopted doc gets
   only the template sections it has no heading for, appended at the end; its Reconciliation
   section names your heading for each section it already covers, and where your text and the scan
   disagree.

   **In a module,** the [module template](templates/module-architecture.md) goes to
   `<module>/docs/architecture.md`, with `level: module`, the confirmed `owns` and `builds_on`
   (a map without `builds_on` gets one proposed from the module's imports, as in step 9), and only
   the keys and conventions that differ from the project's map. When some module has its own
   level, the project's Module inventory gets the Own docs column, as its template says.

### Empty repo ([foundation.md](references/foundation.md))

6. **Intent.** A product brief → say its intent and kind of product back in one line and go on;
   ask only what it leaves open. No brief → at most 3 short questions: what it is, what kind (HTTP
   API, CLI, web app, library, worker), and any hard constraint.

7. **Foundation.** Propose one set from the [choices](references/foundation.md#choices) and ask for
   one confirm, using the tool's question tool, else plain text, waiting for the answer. From the
   first confirmed pick, `docs/architecture.md` is on disk with `mode: greenfield-bootstrap`, and
   each pick goes into its section as it's confirmed. The C4 and the modules describe what the
   scaffold will build; the keys hold the decided commands, `""` for anything still open.

8. **ADRs and the scaffold plan.** One ADR in `docs/adr/` for each pick that's hard to undo
   ([which](references/foundation.md#foundational-adrs)), per [adr.md](../_shared/adr.md), with
   `Status: Accepted`, each written as it's decided. Then write `docs/features/_scaffold/tasks.json`
   per [the contract](references/foundation.md#scaffold-tasksjson).

### A module's level ([wrappers](../_shared/wrappers.md))

9. **Opt in.** No project map yet → stop: "The project has no map yet: run
   `/dh-rig:init-proj --in /` first; a module's map is read against it." Otherwise propose the
   module's `owns`: its folder, plus each path that belongs to it alone, such as its tests under a
   root `tests/` folder (from `git ls-files` and the project map's Tests convention). A path
   another module owns is never proposed. Then its `builds_on`: the module levels its code
   imports, never a parent, a module inside it or one that imports it back
   ([wrappers](../_shared/wrappers.md#builds-on)). Then one question: *Give `<path>` its own
   level*, owning those paths and building on those modules (Recommended); *Change the paths*; or
   *Map the project instead*, which goes on at the root as before. Headless with no answer in your
   message → stop and say what needs one.

10. **Map it, or plan it.**
    - **Code in its paths** → steps 3–5 for the module: a module map that's there is reused or
      refreshed, a doc the module already has is adopted, otherwise step 4 scans and step 5 writes.
    - **An empty or missing folder** → a new module, per
      [foundation.md](references/foundation.md#a-new-module): the stack and the conventions come
      from the project's map and are never asked again; at most 3 questions; the map with
      `mode: greenfield-bootstrap`, an ADR in the module's `docs/adr/` for each pick that's hard
      to undo, and `<module>/docs/features/_scaffold/tasks.json`. Nothing is planned outside
      `owns`: wiring the module into the hub is a project-level step, named in the handoff.

11. **What the project already holds for it.**
    - **Module work filed at the project level,** such as a `docs/features/<name>/` named after
      the module: offered once, in one question, to move it into the module with `git mv`. An
      `idea-brief.md` becomes the module's `docs/idea-brief.md` when it has none; the rest moves to
      `<module>/docs/from-project/<name>/`, where roadmap-proj can read it as a source. Nothing
      moves without your OK.
    - **A row of the project's roadmap** that is the module's whole direction isn't edited from
      here: the handoff points to `/dh-rig:roadmap-proj --in /`, which makes it a module step.
    - **Project features still in flight** (tasks not `done`) whose `files_hint` reach into the
      module's paths are listed in the handoff: each has to be split before it's built further,
      since the project level no longer writes there.

### Every run, at the end

12. **Knowledge layout** ([knowledge-layout](../_shared/knowledge-layout.md)). Adopt what's there
    and add only what's missing:
    - **`CLAUDE.md`** missing on existing code → write it from the scan, at most 150 lines, with
      the layout's sections: Commands from the keys, Do NOT modify from the generated and vendored
      paths, Commit scopes from the modules, Guides linking `docs/architecture.md` and any
      `docs/guides/*.md` with the paths that trigger them. Present → one question listing the
      sections it lacks (add them at the end, or leave it). Over 150 lines → say so; don't trim.
      On an empty repo, CLAUDE.md is the scaffold's task S5.
    - **In a module,** its own `CLAUDE.md`, missing → written from the scan, at most 80 lines,
      holding only what the project's doesn't say: what the module is, its commands when they
      differ, its Key invariants, its Do NOT modify paths and its commit scope. Claude Code loads
      it when it works in that folder. A new module's is the scaffold's task S5.
    - **`docs/adr/README.md`:** ADRs and no index → create it per adr.md, one row per ADR.
    - **`.claude/settings.json`** (Claude Code only), at the git root even in a module: add
      `Edit(./<path>)` to `permissions.deny` for each Do NOT modify path, plus `Read(./.env*)` and
      `Edit(./.env*)`. Merge into the existing file, never removing or reordering a rule. On Codex
      or Cursor this is skipped, and the handoff says so.
    - `docs/guides/`, `docs/features/` and `docs/research/` aren't created up front; they appear
      when something is written there.

13. **Check, commit, hand off.** Check the C4 per [mermaid-check](../_shared/mermaid-check.md),
    then run **Done when** (fix and re-check at most twice). Pass → one commit per document, per
    write-and-commit: `docs: architecture.md (reflects <sha>)` or
    `docs: architecture.md (greenfield foundation)`, each ADR on its own, `docs: _scaffold tasks.json`,
    `docs: CLAUDE.md`, `docs: adr/README.md`, `chore: .claude/settings.json deny rules`. In a
    module, each `docs` commit takes the module's scope (`docs(<module>): architecture.md (reflects
    <sha>)`, `docs(<module>): architecture.md (new module)`), and a move from step 11 is its own
    commit, `docs(<module>): move <name> in from the project level`. Fail → no commit, and say what
    failed. Then the [handoff](../_shared/handoff.md), one line each:
    - **What I did:** the mode (full scan, re-scan of named folders, adopted doc, foundation, a
      module given its own level, or a new module), the commits with short SHAs, whether qmd is
      on, and `self-check: N/N pass` or the items that failed.
    - **Review:** `docs/architecture.md`, plus each other file written.
    - **Run next,** with `/clear` (recommended) before the command: a product brief and no
      `docs/roadmap.md` → `/dh-rig:roadmap-proj`; on an empty repo add that `/dh-rig:scaffold-proj`
      can run now too, since it doesn't read the roadmap. Otherwise: existing code →
      `/dh-rig:spec-full <slug>` (acceptance criteria), `/dh-rig:plan-feature <slug>` (the quick flow),
      or `/dh-rig:interview-full` for an idea that isn't settled; empty repo →
      `/dh-rig:scaffold-proj`.
    - **In a module,** the same commands with `--in <module>`: no brief yet →
      `/dh-rig:interview-full --in <module>` for its direction; a brief and no roadmap →
      `/dh-rig:roadmap-proj --in <module>`; one feature → `/dh-rig:spec-full <slug> --in <module>`
      or `/dh-rig:plan-feature <slug> --in <module>`; a new module →
      `/dh-rig:scaffold-proj --in <module>`. Then what step 11 found, one line each.

    No-write mode: the map goes in the conversation, with no files and no commits.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk, or
the conversation copy in no-write mode. Only the items that apply to this run count:

1. Every frontmatter key holds a value backed by the scan or the decided foundation, or `""`.
2. Every file cited under Conventions exists.
3. The C4 passed mermaid-check.
4. `reflects_commit` is the short HEAD the scan read.
5. Adopted doc: `git diff` on it shows only added lines; none of your lines changed or went.
6. Empty repo or new module: `tasks.json` parses, `slug` is `_scaffold`, and every task has `id`,
   `title`, `layer: scaffold`, `deps`, `dod` and `files_hint`.
7. Module: the map has `level: module`, and its `owns` includes the module's folder and overlaps
   no other module's; its `builds_on` names only module levels, none a parent, inside it or
   building on it. A module with code: every `file:line` under Interface to the project exists.
8. New module: every `files_hint` is inside `owns`.
9. With module levels: nothing was written outside the wrapper's writable paths and the repo-wide
   files, apart from a move you agreed to in step 11 (`git status --porcelain`).

Also checked, though not counted: no template comments or placeholders left; §Frontend filled when
there's a frontend; CLAUDE.md at most 150 lines, or the handoff says it isn't.

## References

- [references/foundation.md](references/foundation.md): the choices and defaults, the
  foundational ADRs and the scaffold `tasks.json` contract (steps 7–8).
- [templates/architecture.md](templates/architecture.md): the map (step 5 and step 7).
- [templates/module-architecture.md](templates/module-architecture.md): a module's map (steps 5
  and 10).
- [wrappers](../_shared/wrappers.md): what a module's level is, what it owns, and how a run finds
  it (steps 1, 9–11).
- [agent-roster](../_shared/agent-roster.md): the explorer and its fallback.
