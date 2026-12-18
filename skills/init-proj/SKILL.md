---
name: init-proj
model: inherit
effort: medium
description: >
  Maps the project into docs/architecture.md, the file the other dh-rig skills read instead of
  scanning the code again: the stack, the modules, the conventions, the UI to reuse, the build and
  test commands. Use when the user says "map the codebase", "architecture map", "set up a new
  project", "lay the foundation", or types /dh-rig:init-proj. Adopts an architecture doc that
  exists; on an empty repo it proposes a foundation to confirm, records hard-to-undo picks as ADRs
  and plans the skeleton for scaffold-proj.
---

# init-proj

Writes `docs/architecture.md`: what the system is, so spec-full, design-full, data-model-full,
build-full and the others read one file instead of scanning the code each time. On existing code it
records what's there. On an empty repo it decides the foundation with you and plans the skeleton for
scaffold-proj. You own the architecture: you confirm the map matches reality, or you choose the
foundation.

**Contents:** [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) · [Done when](#done-when) ·
[References](#references)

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

## Inputs

Nothing is required. Read when it's there:

- your message: a path to limit the scan, "refresh" or "reuse";
- `docs/architecture.md`, or the architecture doc CLAUDE.md links to (`docs/ARCHITECTURE.md`,
  `ARCHITECTURE.md`, …); this becomes the output file;
- root `CLAUDE.md` and `docs/adr/`;
- on an empty repo, the product brief `docs/idea-brief.md` from interview-full: §1–2 give the
  intent and the kind of product;
- `.claude/dh-rig.local.md`, for the explorer's model and `auto_commit`; missing → defaults. This
  skill never creates or changes the settings file.

## Steps

### Every run

1. **Check where you are.** Not a git repo → stop (Rules). Plan Mode or headless → no-write mode
   for the rest of the run.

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

5. **Write the map as reports come in.** On the first report, copy the
   [template](templates/architecture.md) to `docs/architecture.md`, or put its frontmatter on top
   of the adopted doc. Write each section as soon as it's put together
   ([write-and-commit](../_shared/write-and-commit.md)), never all at the end. The keys come from the
   scan, else `""`; `reflects_commit` is the short HEAD, `updated_at` today. An adopted doc gets
   only the template sections it has no heading for, appended at the end; its Reconciliation
   section names your heading for each section it already covers, and where your text and the scan
   disagree.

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

### Every run, at the end

9. **Knowledge layout** ([knowledge-layout](../_shared/knowledge-layout.md)). Adopt what's there and
   add only what's missing:
   - **`CLAUDE.md`** missing on existing code → write it from the scan, at most 150 lines, with the
     layout's sections: Commands from the keys, Do NOT modify from the generated and vendored
     paths, Commit scopes from the modules, Guides linking `docs/architecture.md` and any
     `docs/guides/*.md` with the paths that trigger them. Present → one question listing the
     sections it lacks (add them at the end, or leave it). Over 150 lines → say so; don't trim. On
     an empty repo, CLAUDE.md is the scaffold's task S5.
   - **`docs/adr/README.md`:** ADRs and no index → create it per adr.md, one row per ADR.
   - **`.claude/settings.json`** (Claude Code only): add `Edit(./<path>)` to `permissions.deny` for
     each Do NOT modify path, plus `Read(./.env*)` and `Edit(./.env*)`. Merge into the existing
     file, never removing or reordering a rule. On Codex or Cursor this is skipped, and the
     handoff says so.
   - `docs/guides/`, `docs/features/` and `docs/research/` aren't created up front; they appear
     when something is written there.

10. **Check, commit, hand off.** Check the C4 per [mermaid-check](../_shared/mermaid-check.md),
    then run **Done when** (fix and re-check at most twice). Pass → one commit per document, per
    write-and-commit: `docs: architecture.md (reflects <sha>)` or
    `docs: architecture.md (greenfield foundation)`, each ADR on its own, `docs: _scaffold tasks.json`,
    `docs: CLAUDE.md`, `docs: adr/README.md`, `chore: .claude/settings.json deny rules`. Fail → no
    commit, and say what failed. Then the [handoff](../_shared/handoff.md), one line each:
    - **What I did:** the mode (full scan, re-scan of named folders, adopted doc, or foundation),
      the commits with short SHAs, whether qmd is on, and `self-check: N/N pass` or the items that
      failed.
    - **Review:** `docs/architecture.md`, plus each other file written.
    - **Run next,** with `/clear` (recommended) before the command: a product brief and no
      `docs/roadmap.md` → `/dh-rig:roadmap-proj`; on an empty repo add that `/dh-rig:scaffold-proj`
      can run now too, since it doesn't read the roadmap. Otherwise: existing code →
      `/dh-rig:spec-full <slug>` (acceptance criteria), `/dh-rig:plan-feature <slug>` (the quick flow),
      or `/dh-rig:interview-full` for an idea that isn't settled; empty repo →
      `/dh-rig:scaffold-proj`.

    No-write mode: the map goes in the conversation, with no files and no commits.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk, or
the conversation copy in no-write mode. Only the items that apply to this run count:

1. Every frontmatter key holds a value backed by the scan or the decided foundation, or `""`.
2. Every file cited under Conventions exists.
3. The C4 passed mermaid-check.
4. `reflects_commit` is the short HEAD the scan read.
5. Adopted doc: `git diff` on it shows only added lines; none of your lines changed or went.
6. Empty repo: `tasks.json` parses, `slug` is `_scaffold`, and every task has `id`, `title`,
   `layer: scaffold`, `deps`, `dod` and `files_hint`.

Also checked, though not counted: no template comments or placeholders left; §Frontend filled when
there's a frontend; CLAUDE.md at most 150 lines, or the handoff says it isn't.

## References

- [references/foundation.md](references/foundation.md): the choices and defaults, the
  foundational ADRs and the scaffold `tasks.json` contract (steps 7–8).
- [templates/architecture.md](templates/architecture.md): the map (step 5 and step 7).
- [agent-roster](../_shared/agent-roster.md): the explorer and its fallback.
