---
name: research
description: >
  Fetch SDK and library documentation for any library the project uses.
  Checks installed version first, fetches docs, cross-checks with the
  project's usage, and saves to docs/research/. Triggers on "research {library}",
  "look up the docs for {X}", "how does {library} do {Y}", "/dh-rig:research {topic}".
user-invocable: true
---

# /research — SDK & Library Documentation Lookup

Research documentation for: **$ARGUMENTS**

## Process

**Where:** `docs/research/` is at the git root (`git rev-parse --show-toplevel`): one set of notes for the whole repo, whichever folder or module level this runs from ([wrappers](../_shared/wrappers.md#repo-wide-files)). The paths below start there.

### Step 1: Check Local Knowledge First

Search for existing information using (if qmd is installed):
```
qmd query "<topic>"
qmd search "<topic>"
```

Also check if a previous research file exists:
```
ls docs/research/
```

If a relevant `docs/research/<topic>.md` file already exists and is recent, read it and ask if the user wants a fresh lookup or if the cached version is sufficient.

### Step 2: Identify the Source

Map the topic to the correct documentation domain: the library's official docs site (the `homepage` / `repository` field of its package manifest, or its registry page), never a third-party mirror.

### Step 3: Check Installed Version

Read the installed version from the project's package manager (e.g. `npm ls <package>`, `pip show <package>`, `go list -m <module>`, the lockfile). This ensures we fetch docs for the correct version.

### Step 4: Fetch Documentation

Use WebFetch to retrieve the relevant documentation page. Construct the URL based on the SDK's docs structure.

When fetching, ask for:
- Function signatures and parameters
- Return types
- Usage examples
- Version-specific notes or migration guides

### Step 5: Cross-check with Project Usage

After fetching docs, search the codebase for how the feature is currently used (`qmd search "<function or hook name>"` if qmd is installed, otherwise Grep).

Note any discrepancies between docs and current usage (version mismatches, deprecated patterns, etc.)

### Step 6: Save Research

Write findings to `docs/research/<topic-slug>.md`:

```markdown
# Research: <Topic>

Date: <date>
Source: <URL>
Installed version: <version>

## Summary
<2-3 sentences on what this is and how it works>

## API Reference
<Key function signatures, parameters, return types>

## Project Usage
<How this is currently used in the project, with file references>

## Notes
<Version-specific caveats, migration notes, gotchas>
```

### Step 7: Report

Print a concise summary of the findings and note where the full research was saved.

## Project-Specific Context

When CLAUDE.md or a guide describes how the project uses the library (custom configuration, required call patterns, known gotchas), keep those details in mind while reading the docs and cross-checking usage.

## Rules

- Always check the installed version BEFORE fetching docs — don't assume latest
- Always save to `docs/research/` for reuse
- If WebFetch fails or returns insufficient data, report what was found and suggest the user check the docs manually
- Do NOT fabricate API details — if the docs don't clearly state something, say so
- Keep research files concise — API reference, not tutorials
