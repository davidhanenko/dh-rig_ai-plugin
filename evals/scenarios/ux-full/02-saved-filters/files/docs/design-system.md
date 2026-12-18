---
tool: code               # figma | code: where screens are drawn; ux-full reads it and never re-asks
figma_file: ""           # tool: figma → the Figma file URL; tool: code → ""
updated_at: "12/03/2026"
---

# Design system: order-service

The design canon, written by `/dh-rig:design-system-proj`. Run it again to update.

## Platform posture

- **Posture:** desktop-first (an admin tool for our operators, used on desktop)
- **Breakpoints:** -

## Design tool

- **Tool:** code (we don't use Figma; screens are described in text in each feature's `screens.md`)
- **Library:** the in-repo components in `src/components/` (not built or wired to a page yet)

## Token source

- **Colors:** none yet
- **Spacing and sizing:** none yet
- **Typography:** none yet

## Component inventory

| Component | Source | States it supports | Notes |
|---|---|---|---|
| Button | `src/components/Button.jsx:2` | primary / secondary / disabled / busy ("Working…") | Always `type="button"`, so a form action goes through `onClick` |
| Input | `src/components/Input.jsx:2` | default / error (inline, under the field) | Labelled text input; extra props pass through to the `input` element |
| List | `src/components/List.jsx:4` | loading / error / empty / populated | Each item needs an `id`; `empty` holds the EmptyState props |
| EmptyState | `src/components/EmptyState.jsx:2` | default title / with help / with action | Used by List when there are no items |

## Interaction and writing conventions

- **Errors:** a field error shows inline under its field; a failed list load shows its message in place of the list; both are announced as alerts (`src/components/Input.jsx:14`, `src/components/List.jsx:6`)
- **Empty states:** a title, a line of help and an optional action, using EmptyState (`src/components/EmptyState.jsx:2`)
- **Loading:** a "Loading…" text line in place of a list; a busy button is disabled and reads "Working…" (`src/components/List.jsx:5`, `src/components/Button.jsx:11`)
- **Validation:** on submit, with the message inline under the field (proposed; the inline display is in `src/components/Input.jsx:14`)
- **Microcopy tone:** short, plain, sentence case; say what happened and what the operator can do next (proposed)
