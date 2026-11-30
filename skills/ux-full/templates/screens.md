---
updated_at: "<MM/DD/YYYY>"
---

# Screens: <feature>

What every screen shows and does, written by `/dh-rig:ux-full`. tasks-full, build-full and
review-full build and check the UI from this file.

- **Design:** <the Figma file link | none: built from the code>
- **Posture:** <from docs/design-system.md | this feature's change, and why>

## Screens

<!-- instruction: one block per screen, in the order the user meets them. Plain lines, no diagrams
and no wireframes. Each line is filled from the spec, the canon, the code or Figma, or answered by
the owner; nothing is invented. A line that doesn't apply is deleted. -->

### SCR-01: <name>

- **Build like:** <the existing page, `<file>`> | none in the repo yet
- **Entry:** <how the user gets here: a link, a route, a button on SCR-NN>
- **Shows:** <each piece of data, and where it comes from>
- **User can:** <each input and action>
- **On each action:** <action → what happens, or the SCR-NN it leads to; failure → what shows>
- **States:**
  - loading: <what shows> (<source>)
  - empty: <what shows> (<AC-NN>) | N/A: <reason>
  - error: <what shows, per the canon's error convention> (<AC-NN | sad.md §6 branch | API error>)
  - validation: <the rule and where the message shows> (<AC-NN>) | N/A: <reason>
  - success: <what shows, and where the user goes next> (<AC-NN>)
- **Text:** <the exact wording, limits and numbers>
- **Components:** <Name (`<file>`)>, … | NEW: <name>, <why nothing in the inventory fits>
- **Figma:** <the frame link> <!-- only when the canon's tool is figma -->
- **ACs:** <AC-NN, AC-NN>

## AC coverage

<!-- instruction: every §5 AC the user sees → the screen and state that shows it, or N/A with a
reason. The self-check counts this table. -->

| AC | Screen · state |
|---|---|
| AC-01 | SCR-01 · error |

## Not in the UI

<!-- instruction: each §4 user story with no screen, one line each, so the reader sees it was
considered. None → "None". -->

- US-NN: <why it has no screen>

## Open questions

<!-- instruction: a gap nobody could answer yet. None → "None". -->

- [ ] <question>? Default now: <X>. — owner: <who>, due: <date or stage>
