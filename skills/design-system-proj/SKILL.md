---
name: design-system-proj
model: inherit
effort: medium
description: >
  Sets up the project's design canon in docs/design-system.md: the design tool (Figma or code
  only), the layout approach (mobile-first, desktop-first or responsive), where the tokens come
  from, the reusable components, and the conventions for errors, empty states, loading and
  validation. Use once per repo before the first UI feature, when the user says "set up the design
  system", "design canon", "which design tool", or types /dh-rig:design-system-proj. Reads the UI
  foundation from the code and proposes one set to confirm. Works without Figma.
---

# design-system-proj

Writes `docs/design-system.md`, the design side of what init-proj does for the code: which tool
screens are drawn with, the platform posture, where tokens come from, the components new screens
are built from, and the conventions every screen follows. ux-full, tasks-full, build-full and
review-full read it, so the tool is chosen once here, not per feature. Whoever owns the product's
look confirms it.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** `docs/design-system.md` exists and your message names one change (a component, a token
source, a convention, the tool or the posture). Anything else → [Steps](#steps).

1. Where you are (step 1); the existing canon, to update (step 2): your message already says so.
2. Read only the code side the change touches (step 3).
3. Propose that change alone (step 4); write it, keeping every other section (step 5).
4. Check, commit, hand off (step 6).

**Still holds:** every section you don't change stays as it is; the code is read, never guessed.

**Open only when needed:** [lookup-order](../_shared/lookup-order.md) and the
[agent-roster](../_shared/agent-roster.md) when the map's §Frontend doesn't answer it;
[tool-adapters](../_shared/tool-adapters.md) when the change is to Figma and it isn't connected;
the [template](templates/design-system.md) only to check a section's shape.

## Rules

- **Write nothing in Plan Mode, headless, or outside a repo.** Headless means a question your
  message doesn't answer ([headless](../_shared/ask-style.md#headless)). The canon comes back in the
  conversation, with no files and no commits.
- **The canon is committed, for the whole team.** The tool choice lives in this file, never in
  `.claude/dh-rig.local.md`: that file is per developer and gitignored, so two people would draw in
  two tools.
- **Your canon stays yours.** An existing `docs/design-system.md` is updated in place, section by
  section; it's never rebuilt or wiped.
- **Cite the code, don't copy it.** `architecture.md` §Frontend is the inventory of the code; the
  canon cites it and adds the design side. Every inventory row cites `file:line` or a Figma node,
  or it's left out.
- **Ask only what can't be found out.** The tool, the posture, the tokens and the conventions are
  proposed from the repo as one set, and you confirm once.
- **A missing MCP never blocks.** `code` (screens described in text in `screens.md`) needs no MCP and is
  always offered.

## Inputs

Nothing is required. Read when it's there:

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it;
- your message: "reuse", "update", or a choice you've already made (the tool, the posture);
- `docs/architecture.md`: the kind of product, the `frontend` key and §Frontend / UI foundation;
- `docs/design-system.md`: the canon from an earlier run;
- `docs/idea-brief.md`: the kind of product and who uses it, for the posture;
- the MCP tools connected in this session, to see whether Figma is there;
- `.claude/dh-rig.local.md`, for `auto_commit` and the explorer's model; missing → defaults. This
  skill never creates or changes the settings file.

## Steps

1. **Check where you are.** Plan Mode, headless, or not a git repo → no-write mode for the rest of
   the run.

2. **An existing canon.** Your message says reuse → say so and stop. It says update → go on.
   Neither → show its tool, posture and inventory size in one line and ask once: reuse or update.
   Update keeps every section you don't change.

   In a module with no canon of its own, the nearest parent's canon is the existing one. One
   question: *Use the project's canon* (Recommended: stop, nothing written) or *Write the
   module's*: a canon in the module that links the parent's and holds only what differs.

3. **Read the code side.**
   - §Frontend filled in the map → use it; no scan.
   - Missing map, `frontend: ""`, or §Frontend empty on a repo with UI code → look up the
     component library, tokens, styling and shared primitives per the
     [lookup order](../_shared/lookup-order.md). For what's still open, dispatch `dh-rig:explorer`
     (model per the [agent roster](../_shared/agent-roster.md)); not available → the tool's own
     read-only helper with the same prompt; no helper → scan inline. The prompt carries
     what the [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists.
   - No UI code (an empty repo, or the map says no frontend) → say so in one line and go on: the
     canon starts with tokens "none yet" and an empty inventory.

4. **Propose one set.** From step 3, the brief and the session:
   - **tool:** `figma` first when a Figma MCP is connected, else `code`;
   - **posture:** from the kind of product (a mobile app → mobile-first, an admin tool →
     desktop-first), else responsive;
   - **tokens:** the files found for colors, spacing and typography, or "none yet";
   - **conventions:** errors, empty states, loading, validation and microcopy tone, each from the
     code with a cite, else a proposed default.

   Explain each in plain words and ask for one confirm, using the tool's question tool, else plain
   text, waiting for the answer. You can change any item; say "let me pick" for one question per
   item. Figma confirmed → ask for the file URL; no file yet → `code` for now, and say so.

5. **Write the canon as it's decided.** On the confirm, copy the
   [template](templates/design-system.md) to `docs/design-system.md` (update: edit the existing
   file) and write each section per [write-and-commit](../_shared/write-and-commit.md):
   frontmatter `tool`, `figma_file` (`""` on `code`) and `updated_at`, then the posture, the tool,
   the tokens, the inventory and the conventions. Each inventory row names a component screens can
   reuse, its source and the states it supports.

6. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit, `docs: design-system.md`, per write-and-commit. Fail → no commit, and say what failed.
   Then the [handoff](../_shared/handoff.md), one line each:
   - **What I did:** reused, created or updated (with the sections changed), the tool and posture,
     the inventory size, the commit with its short SHA, and `self-check: N/N pass` or the items
     that failed.
   - **Review:** `docs/design-system.md`.
   - **Run next:** `/clear` (recommended), then: a UI feature in flight → `/dh-rig:ux-full <slug>`;
     otherwise `/dh-rig:spec-full <slug>` (acceptance criteria) or `/dh-rig:plan-feature <slug>`
     (the quick flow). In a module, every command carries `--in <module>`.

   No-write mode: the canon goes in the conversation, with no files and no commits.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the file from disk, or
the conversation copy in no-write mode:

1. `tool` is `figma` or `code`.
2. `tool: figma` has a non-empty `figma_file`; `tool: code` has `figma_file: ""`.
3. Every inventory row cites `file:line` or a Figma node, or the inventory holds only the
   "None yet" line.
4. No template comments or `<placeholders>` are left.

## References

- [templates/design-system.md](templates/design-system.md): the canon (step 5).
- [agent-roster](../_shared/agent-roster.md): the explorer and its fallback (step 3).
- [tool-adapters](../_shared/tool-adapters.md): what happens when the Figma MCP isn't there.
