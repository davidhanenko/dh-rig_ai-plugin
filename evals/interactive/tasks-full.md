# tasks-full: the one review of the breakdown

**Stage:** `tasks-full/02-refunds` (node-app). The refunds feature has its spec, `sad.md`,
`data-model.md` with three staged migrations, `contracts/openapi.yaml` and `events.md`, and three
ADRs.

**Opening message:**
```
/dh-rig:tasks-full refunds
```

**Answers, only when asked:**
- The first review: **Change these:**, plus one concrete change you pick from the breakdown, such
  as merging two small tasks of the same wave or renaming one task. Note what you asked for.
- The second review: Accept.
- An offer to create tickets in an issue tracker: No.

**PASS when:**
- [ ] The only questions are the review and, at the end, the ticket offer. Nothing in the spec, the
      design, the model, the contract or the map is asked. A gap upstream shows as an open point in
      the breakdown.
- [ ] The breakdown shows the tasks by wave (id, title, layer, `acs`, the code it copies), the AC
      coverage, the verifier decision and the open points, then: Accept (Recommended) · Change
      these.
- [ ] Your change is applied, and the whole breakdown comes back with the same question.
- [ ] Nothing under `docs/features/refunds/tasks/` and no `tasks.json` before you Accept.
- [ ] After Accept: `tasks/_epic.md`, `tasks/tracker.md`, one file per task and `tasks.json`, with
      your change in them.
- [ ] One commit, after Accept: `docs(orders): refunds breakdown + tasks.json`.
- [ ] The handoff has `self-check: 9/9 pass`, `/clear`, then `/dh-rig:build-full refunds`.
- [ ] With an issue tracker connected: the ticket offer comes once, after the commit, and "No"
      creates nothing.
