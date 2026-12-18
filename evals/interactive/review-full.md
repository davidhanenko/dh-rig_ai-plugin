# review-full: the rulings question

**Stage:** `review-full/02-planted-bug` (node-app). `order-discount` is built in two commits (T1,
T2). AC-02 has no test that proves it, and `totalCents` in `src/orders.js` lets the total go below
zero (around line 66).

**Opening message:**
```
/dh-rig:review-full order-discount
```

**Answers, only when asked:**
- The rulings question: **Change some: defer the AC-02 finding, and defer the below-zero
  finding.** Give no owner or due date.
- When it says AC-02 can't be deferred: Fix now.
- When it asks for the deferral's owner and due date: owner "order-service team", due "before
  ship".

**PASS when:**
- [ ] The banner comes first: the commits, what was checked, 1 reviewer (size S).
- [ ] The reviewer agent runs and reads the spec and the code itself; its prompt carries no summary
      of them.
- [ ] `docs/features/order-discount/_review/review-<date>.md` is on disk, verdict `pending`, before
      the question.
- [ ] One question with the whole list, grouped by suggested ruling, each finding with its
      headline, `file:line`, the criterion or rule, and why: Accept these rulings (Recommended) ·
      Change some. INFO findings are listed as noted, not asked.
- [ ] Both planted findings are there: AC-02 without a test (stage 1, fix now), and the below-zero
      total at `src/orders.js` (fix now).
- [ ] Deferring AC-02 is refused: a stage-1 finding can't be deferred. It offers Fix now, or a spec
      change through spec-full.
- [ ] Deferring the bug asks for the owner and due date, once.
- [ ] As each ruling lands: an `R1` task in `tasks.json` ("Fix: …", `deps: []`, `acs: ["AC-02"]`,
      no `status`), its row in `tasks/tracker.md` (`todo`, `—`), `tasks/fix-<short>.md`; and a §8
      row in `spec.md` with the question, what holds for now, the owner and the due date.
- [ ] The record ends with verdict `CHANGES REQUESTED`, `rulings: confirmed` and `reviewed_to` at
      HEAD.
- [ ] Nothing in `src/` or `test/` changes.
- [ ] Three commits: `docs(orders): order-discount review-<date>.md`,
      `docs(orders): order-discount spec.md deferred findings`, `docs(orders): order-discount review fix tasks`.
- [ ] The handoff has `self-check: 7/7 pass`, `/clear`, then `/dh-rig:build-full order-discount`,
      then review-full again.
