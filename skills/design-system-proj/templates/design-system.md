---
tool: code               # figma | code: where screens are drawn; ux-full reads it and never re-asks
figma_file: ""           # tool: figma → the Figma file URL; tool: code → ""
updated_at: "<MM/DD/YYYY>"
---

# Design system: <project name>

The design canon, written by `/dh-rig:design-system-proj`. Run it again to update.

## Platform posture

<!-- instruction: one posture and why. ux-full assumes it for every feature; a feature that
differs says so in its screens.md. -->

- **Posture:** <mobile-first | desktop-first | responsive> (<why, one line>)
- **Breakpoints:** <the named breakpoints or device classes, with their file; else "-">

## Design tool

<!-- instruction: the same choice as the frontmatter `tool`. figma → the file, and how screens
point at its nodes; code → screens.md describes each screen in text and the in-repo components are the
library. -->

- **Tool:** <figma | code> (<why, one line>)
- **Library:** <the Figma file URL | the in-repo components>

## Token source

<!-- instruction: where each kind of token is defined: a file, or the Figma variables. Screens
use these and never declare a value inline. No tokens yet → "none yet" on each line. -->

- **Colors:** <`<file>` | Figma variables | none yet>
- **Spacing and sizing:** <`<file>` | none yet>
- **Typography:** <`<file>` | none yet>

## Component inventory

<!-- instruction: the components new screens are built from. Each row cites `file:line`, or the
Figma node too when the library is drawn there; a row that cites nothing is left out. screens.md
uses only these names, or declares `NEW: <name>` with why nothing here fits; build-full adds a
row once it's built. No components yet → delete the table and keep the line under it. -->

| Component | Source | States it supports | Notes |
|---|---|---|---|
| <Button> | `<path>:<line>` | <default / hover / disabled / loading> | <…> |

None yet: build-full adds a row for each new component.

## Interaction and writing conventions

<!-- instruction: the one pattern every screen follows, one line each. Seen in the code → cite
the file; otherwise the default confirmed in design-system-proj, marked "(proposed)". -->

- **Errors:** <inline on the field, toast, or page-level> (<`<file>` | proposed>)
- **Empty states:** <the pattern> (<`<file>` | proposed>)
- **Loading:** <skeleton, spinner, or progressive> (<`<file>` | proposed>)
- **Validation:** <on blur or on submit, and where the message shows> (<`<file>` | proposed>)
- **Microcopy tone:** <one line> (<`<file>` | proposed>)
