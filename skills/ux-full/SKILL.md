---
name: ux-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>] [--depth=easy|medium|hard]"
description: >
  Writes what every screen of a UI feature shows and does, in docs/features/<slug>/screens.md: the
  page to build it like, the data and its source, each action and where it leads, every state
  (loading, empty, error, validation, success) traced to a criterion, the exact wording and the
  components it reuses. Use when the user says "ux for {slug}", "screens for {slug}", "screen
  states for {slug}", or types /dh-rig:ux-full. Reads the spec, the design canon, the code and
  Figma, and asks only what it can't find. Needs spec.md.
---

# ux-full

Writes `screens.md`: one short block of plain text per screen, saying what it shows, what the user
can do, where each action leads, every state it handles and which existing page and components it
copies. tasks-full, build-full and review-full build and check the UI from it, so a gap here is a
guess in the code.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** one screen, or a change to one screen in an earlier `screens.md`. Anything else →
[Steps](#steps).

1. Read the spec, the canon and the map's §Frontend; the depth and the posture in one line
   (step 1).
2. The screen's `SCR` id: a new one, or the one kept from the earlier file (step 2).
3. What it copies: the canon's inventory and §Frontend; the explorer only when they leave it open
   (step 3).
4. Draft it (step 4), review it in one question (step 5), write it (step 6), check, commit, hand
   off (step 7).

**Still holds:** every state the ACs imply (loading, empty, error, validation, success), each
traced to a criterion; the canon's components before a new one.

**Open only when needed:** [lookup-order](../_shared/lookup-order.md) and the
[agent-roster](../_shared/agent-roster.md) when the inventory leaves the page or components open;
[tool-adapters](../_shared/tool-adapters.md) when the canon says Figma and it isn't connected. The
[template](templates/screens.md) is always read.

## Rules

- **Plain text only.** No flowcharts and no wireframes: a box drawn in text gets built as the
  layout, and a node label is too short to build from. With a real design, a screen links its
  Figma frame.
- **Copy before inventing.** Each screen names the existing page it's built like and the
  components it reuses, by file. `NEW: <name>` needs one line on why nothing there fits.
- **Every state has a source.** A state other than default comes from an AC, a `sad.md` §6 branch
  or an API error, and says which. A state with no source isn't added; a state that can't happen
  gets `N/A: <reason>`.
- **Ask only what can't be found out.** What the spec, the canon, the code or Figma says is read,
  not asked. What only you know (the data shown, the wording, an edge case, the page to copy) is
  asked, never invented. Headless runs don't guess.
- **It doesn't decide the architecture.** Rendering, state management or a live connection is a
  line for design-full, not a choice made here.
- **Nothing missing blocks it.** No canon → the code and the conventions it shows. No Figma
  connection → the frame link is noted as missing.
- **Write as you go.** Each screen lands in `screens.md` as soon as it's settled
  ([write-and-commit](../_shared/write-and-commit.md)). The commit comes once, after the checks.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the screens come back in the conversation, with no
  files and no commits. Outside a git repo: the file is written, nothing is committed.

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
  - `docs/design-system.md` (in a module, the nearest level's): the tool, the posture, the
    component inventory and the conventions for errors, empty states, loading and validation.
    Missing → one line suggesting `/dh-rig:design-system-proj`, then go on;
  - `docs/architecture.md` §Frontend: the UI foundation and the closest pages to copy. In a
    module, the project's map, and the module's for what differs;
  - the root `CONTEXT.md`: its `## Glossary` names the roles and terms the screens use. In a
    module, each level's, nearest first;
  - `docs/features/<slug>/sad.md` §6 and `docs/features/<slug>/contracts/`: more branches and
    errors, so more states;
  - `docs/features/<slug>/screens.md` from an earlier run;
  - `.claude/dh-rig.local.md`: `interview_depth`, `auto_commit` and the explorer's model. Missing
    → the defaults in [settings-file](../_shared/settings-file.md). This skill never creates or
    changes it.

## Steps

1. **Read and set the depth.** Read the inputs. Depth: `--depth=`, else `interview_depth`, else
   `medium`. Say it in one line with what it does on this run; you can change it at any point
   ([interview-depth](../_shared/interview-depth.md)). Say the canon's posture in the same line; it
   is asked only when the spec points elsewhere (a mobile story in a desktop-first canon).
   - **easy:** gaps that can be changed later get a default, listed with one veto question; only
     the rest are asked.
   - **medium:** one question per screen.
   - **hard:** one question per item, with the trade-off spelled out.

2. **List the screens.** Each §4 user story the user sees gets its screens, numbered `SCR-01`,
   `SCR-02` … in the order the user meets them. A user story with no UI goes under "Not in the UI"
   with one line. An earlier `screens.md` → keep its ids and settled answers, and work only on
   what the spec changed since.

3. **Find what to copy.** For each screen, the closest existing page and the components to reuse:
   from the canon's inventory and §Frontend first, then the code in the
   [lookup order](../_shared/lookup-order.md). Still open → dispatch `dh-rig:explorer` (model per
   the [agent roster](../_shared/agent-roster.md)) to name the closest page and its components by
   `file:line`; not available → the tool's read-only helper with the same prompt, else search
   inline. The prompt carries what the
   [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists. Canon `tool: figma`
   with Figma connected → find each screen's frame and read what it shows.

4. **Draft each screen** from what's on disk, per the [template](templates/screens.md): the ACs
   give the actions and the states, the canon's conventions give how an error, an empty state or
   loading looks, step 3 gives the page and the components, Figma gives the layout and the
   wording. Whatever none of them answers is a gap, marked for step 5.

5. **Review with you, screen by screen,** in `SCR` order. Each screen is shown whole, then:
   - **medium:** one question with its gaps and *Accept*, or *Change these* (say which and how);
   - **hard:** one question per item: the gap or the drafted line, with what each answer changes;
   - **easy:** the defaults and the drafted screens listed together, with one veto question; a
     gap with no safe default is asked as at medium.

   Questions follow [ask-style](../_shared/ask-style.md). A gap nobody can answer yet becomes an
   open question with an owner and a due date or stage. A new term goes into the root
   `CONTEXT.md` (in a module, the module's) as one line, `- <term>: <definition>. Not <what it's confused with>.`, under a
   `## Glossary` heading created if missing.

6. **Write each screen as it's settled.** On the first screen, copy the template to
   `docs/features/<slug>/screens.md`; then write each `SCR` block, its AC coverage rows and any
   open question before the next screen. After the last one, set `updated_at` to today.

7. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit per changed document, per write-and-commit: `docs(<scope>): <slug> screens.md`,
   `docs: CONTEXT.md`. Fail → no commits, and the handoff names what failed. Then the
   [handoff](../_shared/handoff.md):
   - **What I did:** the depth, the screens (new and changed), the gaps you answered, the open
     questions, whether Figma was read or missing, `self-check: N/8 pass`, the commit SHAs.
   - **Review:** `screens.md`, plus `CONTEXT.md` when it changed.
   - **Run next:** `/clear` (recommended), then the step that was in flight when this ran, else
     `/dh-rig:tasks-full <slug>`.
     An open question that changes a screen → name it first. In a module, every command carries
     `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the file from disk:

1. Every §4 user story the user sees has at least one screen; the others are under "Not in the UI".
2. Every UI AC in §5 is in the AC coverage table, with a screen and state or `N/A: <reason>`.
3. Every screen has a default state and an error or empty state, or `N/A: <reason>` for them.
4. Every state other than default names its source: an AC id, a `sad.md` §6 branch or an API error.
5. Every screen names a page to build like, or says there's none in the repo yet; every component
   cites its file or is `NEW:` with a reason.
6. With canon `tool: figma`, every screen links its frame, or says why it can't.
7. Every open question has an owner and a due date or stage; no `<placeholder>` or template
   comment is left.
8. `updated_at` is today, as MM/DD/YYYY.

## References

- [templates/screens.md](templates/screens.md): the file and what goes in each line (steps 4 and 6).
- [tool-adapters](../_shared/tool-adapters.md): what happens without a Figma connection (step 3).
