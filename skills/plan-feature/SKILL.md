---
name: plan-feature
description: >
  Generate a detailed implementation plan for a new feature. Searches codebase,
  identifies invariants at risk, designs ordered tasks with validation commands,
  and saves to docs/features/<slug>/plan.md. Checks existing research, and what
  the feature's docs already decided or built, before launching agents.
  Triggers on "plan {feature}", "plan the feature", "how do we build {X}",
  "/dh-rig:plan-feature".
user-invocable: true
---

# /plan-feature — Generate Implementation Plan

Create a detailed implementation plan for: **$ARGUMENTS**

## Research Rules — MANDATORY

**DO NOT launch explore/research agents before checking existing knowledge.** This is the #1 source of wasted tokens and time.

### Before ANY research, check these in order:

1. **Current conversation context** — you likely already discussed relevant info earlier in this session
2. **`docs/research/`** — saved research files from previous sessions (API notes, SDK docs, calculations, etc.)
3. **The architecture doc and the guides** — `docs/architecture.md` (or the one CLAUDE.md links to) and the guides in CLAUDE.md's Guides table — documented patterns, internals, components, server code
4. **`CLAUDE.md`** — project conventions, file structure, component patterns
5. **`qmd query` / `qmd search`** — semantic search of the codebase (if qmd is installed)
6. **Glob/Grep/Read** — direct file reads for specific known files

### Only THEN, if genuinely missing information:

7. Launch a targeted agent (1, not 3) with a specific narrow question — not broad "explore everything"

### After finding useful data:

8. **ALWAYS save to `docs/research/`** — if you found something worth knowing, save it immediately so you never re-research it

### What you already have documented:

- **Saved research**: `ls docs/research/` — each file is a lookup you don't need to repeat
- **Existing patterns**: CLAUDE.md's Key files and the guides name the components, hooks, server code and flows to copy

### Pattern compliance:

When a task says "follow X pattern" or "like we have for Y":
- Read the referenced component FIRST
- List every artifact (modals, toasts, step indicators, charts, layouts) from the reference
- Confirm with the user which to include before coding
- Do NOT silently drop any artifact

## Process

**Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper). Every `docs/…` path in this skill is in it, except `docs/research/`, which is at the git root for the whole repo. In a module, `CLAUDE.md` and the ADRs are read for each level in the chain, and nothing is planned outside the module's writable paths. A slug that names a module with its own level gets no plan ([wrappers](../_shared/wrappers.md#a-module-is-never-a-feature)).

### Step 1: Understand the Feature

Restate what is being asked in 2-3 sentences. Identify:
- The feature `<slug>` (kebab-case; reuse it when `docs/features/<slug>/` already exists)
- Which subsystem(s) are affected (the areas in CLAUDE.md's Guides table, UI, config, etc.)
- Whether this is new functionality, a modification, or a fix
- What the user-visible outcome should be

**Check what's already there.** If `docs/features/` has a folder for this feature, or one that covers the same thing, read what it holds (an idea brief, a spec, a design, a plan, a task list) to see what's already decided or done, and plan only what's left. When it has a `spec.md`, its acceptance criteria (§5) become this plan's Acceptance Criteria, word for word, and the Accepted ADRs in `docs/adr/` for the touched areas join the invariants table.

### Step 2: Search the Codebase

Check `docs/research/`, `docs/`, and `CLAUDE.md` FIRST. Use `qmd query` and `qmd search` for codebase lookups if qmd is installed. Only fall back to Read/Glob if qmd returns insufficient results or isn't installed. Do NOT launch explore agents for information already in saved research files or docs.

Search for:
- Existing implementations of similar patterns
- Files that will need modification
- Tests that cover the affected area
- Related type definitions and interfaces

### Step 3: Identify Invariants at Risk

Check each invariant against the proposed changes. Mark as "at risk" or "not affected". The rows come from CLAUDE.md's Key invariants and Do NOT modify list, the invariants in the guide for each touched area, and the Accepted ADRs found in Step 1 (in a module, those of each level in the chain):

| Invariant | Status | Notes |
|---|---|---|
| <invariant> | | <what it requires; source: CLAUDE.md / guide / ADR-NNNN> |

### Step 4: Design the Implementation

For each file that needs changes, specify:
- **File path** and what changes
- **Before/after** for critical sections (pseudocode is fine)
- **Why** the change is needed

Organize changes into **ordered tasks** that can be implemented and validated independently.

In a module with its own level, every file is inside the module's writable paths. A change needed elsewhere (the hub registering it, a root dependency) is no task: it's a `Needs <level>: <what> (<paths>)` line at the end of Affected Files, planned at that level with `/dh-rig:plan-feature <slug> --in <level>`.

### Step 5: Save the Plan

Write the plan to `docs/features/<slug>/plan.md` using this template:

```markdown
# Plan: <Feature Name>

Created: <date>
Status: draft

## Summary
<2-3 sentences>

## Affected Files

| File | Change Type | Description |
|---|---|---|
| path/to/file | modify/create/delete | what changes |

## Invariants in Scope

| Invariant | Risk | Mitigation |
|---|---|---|
| ... | at risk / not affected | how we protect it |

## Tasks

### Task 1: <title>
**Files:** list of files
**Changes:** what to do
**Validation:** command to verify (the project's test command from CLAUDE.md, narrowed to the affected tests)

### Task 2: <title>
...

## Test Changes
- New tests to add
- Existing tests to update
- Test commands to run

## Acceptance Criteria
- [ ] Criterion 1
- [ ] Criterion 2
- [ ] All existing tests pass (the project's test command)
```

## Rules

- **Never plan edits to** the paths in CLAUDE.md's Do NOT modify list, or `.env*`, or, in a module, anything outside its writable paths
- **Always include** test changes in the plan — no feature without tests
- **Always include** a validation command for each task
- **If a guide names tests that must run** for the touched area, the plan MUST include them as a validation step
- **Follow the conventions in CLAUDE.md** (import paths, helpers, libraries) in all references
- **Prefer editing existing files** over creating new ones
- **NEVER launch explore/research agents** for information that exists in `docs/research/`, `docs/`, or the current conversation — read existing files first
- **ALWAYS save useful research** to `docs/research/` immediately after obtaining it — never let agent results vanish into context
- **When referencing patterns** ("like the settings page", "same as the checkout modal"), read the actual component and list specific artifacts before planning

After saving, print: `Plan saved to docs/features/<slug>/plan.md — review and run /dh-rig:execute <slug> to implement.` In a module, the path starts at the git root and the command carries `--in <module>`; each `Needs <level>` line gets its own command.
