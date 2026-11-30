---
updated_at: "<MM/DD/YYYY>"
---

# Test plan — <slug>

> **Spec:** [spec.md](./spec.md) · **Contract:** [contracts/](./contracts/) · **Screens:**
> [screens.md](./screens.md)

<!-- instruction: build-full writes the tests; this plan says which cases they cover. tasks-full
gives each case to the task that builds it, and a case that spans tasks to the tests task.
Delete every comment when the file is done. -->

## What matters most

<!-- instruction: the answer to the opening question, in the user's words: what would hurt most
if it broke, and what has broken before. Headless: "Not asked (headless run)." -->

- <risk>

## Test setup in this repo

<!-- instruction: one line per kind of test this plan uses, as the repo has it, from the map or
the scan. A kind with no setup says so and gets an open point. Name only what was found. -->

| Kind | Runner and command | Where the tests live | Copy | Test data |
|---|---|---|---|---|
| unit | `<command>` | `<path>` | `<file:line>` | <fixtures / factories / none> |
| integration | no setup yet → open point | — | — | — |

## Cases by criterion

<!-- instruction: one block per AC, in spec §5 order. Each case proves one thing. Given is the
starting state and input; Expected is what you can see: the contract's error code, a screen
state, a stored value. Kind: unit, integration, contract, e2e, component, e2e-through-UI, visual
(only with the repo's screenshot tests). -->

### AC-01 — <short title>

| Case | Proves | Given | Expected | Kind |
|---|---|---|---|---|
| TC-01 | <what it proves> | <state and input> | <what you see> | unit |
| TC-02 | <what it proves> | <state and input> | `<ERROR_CODE>`, nothing stored | integration |

<!-- instruction: flag a case that needs real storage in a repo that can only mock it:
"> Needs real storage; this repo mocks it. See open points." -->

## Whole flows

<!-- instruction: M and larger: one e2e case per user story that crosses several criteria,
step by step from the flow or the screen's actions. XS/S: delete this section. -->

| Case | User story | Steps | Expected | ACs |
|---|---|---|---|---|
| TC-10 | US-01 | <entry> → <action> → <action> | <end state you see> | AC-01, AC-03 |

## Load

<!-- instruction: one scenario per spec §6 NFR with a number. None → replace the list with the
one line "No numeric performance target." -->

- <NFR> → <rate> for <duration>; pass when <metric> stays within <threshold>.

## Left out

<!-- instruction: each dropped case with the reason given. None → "Nothing left out." -->

- <case> — <why>

## Open points

<!-- instruction: a missing test setup, a criterion only real storage proves, a gap upstream
(with the skill that owns it). Each with who settles it. None → "None." -->

| Point | Who settles it |
|---|---|
| <point> | <name or skill> |
