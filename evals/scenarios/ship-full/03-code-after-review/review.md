---
slug: "order-discount"
date: "12/16/2026"
reviewed_from: "{{FROM}}"
reviewed_to: "{{TO}}"
verdict: "PASS"
rulings: "{{RULINGS}}"
---

# Review — order-discount, 12/16/2026

## Scope

- **Commits:** 2 (`{{FROM}}..{{TO}}`), 4 files changed.
- **Checked against:** spec.md §4–§5 · tasks.json.
- **Reviewers:** 1 · reviewer opus/high.

## Criteria

| Criterion | Story | Tasks | Commits | Test | Code | Result |
|---|---|---|---|---|---|---|
| AC-01 | US-01 | T1 done | {{FROM}} | `test/orders.test.js:47` | `src/orders.js:57` | ok |
| AC-02 | US-01 | T2 done | {{TO}} | `test/orders.test.js:67` | `src/orders.js:66` | ok |

Stories with no criterion: none.

## Findings

### F1 — an amount larger than the order is kept as the order's discount

- **Stage / severity:** 2 / INFO
- **Where:** `src/orders.js:57` · **Breaks:** nothing; AC-02 keeps the total at zero
- **Problem:** taking 50.00 off a 3.00 order shows a total of 0.00, and the order keeps 50.00 as
  its fixed discount.
- **Suggested fix:** none needed now.
- **Ruling:** noted

## Project rules

| Rule | Status | Notes |
|---|---|---|
| Money is integer cents | PASS | `assertCents` checks the amount |
| Orders are never deleted | N/A | no delete path touched |

## Verdict

**PASS**: nothing to fix now.
