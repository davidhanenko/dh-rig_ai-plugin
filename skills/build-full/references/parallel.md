# A parallel run: several tasks at once, in separate worktrees

Used when step 4's conditions hold. The tasks of one wave are built at the same time, each in
its own git worktree, by ordinary subagents; this skill alone applies the results, writes the
status and commits, one task at a time in dependency order. The history stays linear and each
commit stays green. Only Claude Code runs subagents in parallel; elsewhere build-full runs one
task at a time ([tool-adapters](../../_shared/tool-adapters.md)).

## Before the first wave

Chain the tasks that must not run together, by adding a dep before the waves are worked out:

- **migration tasks,** in their order: migrations are a sequence;
- **tasks that touch the same file** (their `files_hint` overlap);
- **tasks that can't compile apart** (a shared contract file): chained, then gated and
  committed together ([cycle](cycle.md#commit)).

## Each wave

1. **Ready tasks:** the wave's tasks whose deps are all `done`. A task whose dep is `blocked` is
   set `blocked` / `dep T<n> blocked` and doesn't start.
2. **One worktree per task:** `git worktree add .worktrees/<slug>-<id> HEAD` (in a module,
   `.worktrees/<module>-<slug>-<id>`, at the git root). HEAD already holds every earlier wave's
   commits.
3. **Build them at once,** up to `max_parallel_agents`, the rest queued: test-author, then
   implementer, each given the task's worktree path and told to work only there, per the
   [cycle](cycle.md). Both stages of a task use the same worktree, so the implementer sees the
   test. Each prompt says other tasks are being built at the same time: the agent changes only its
   task's `files_hint` and lists what the task needs elsewhere (`NEEDS: <path> — <what>`). Give
   each agent the worker preamble from
   [agent-roster](../../_shared/agent-roster.md#the-shared-agent-contract-every-spawned-agent).
4. **Close the wave,** in the main checkout, task by task in dependency order:
   - gate green, and in a module every changed path inside its writable paths (else `blocked`,
     per the [cycle](cycle.md#commit)) → apply its changes (`git -C <worktree> diff --binary HEAD`, plus new files, with
     `git apply --3way`), set `done` / `COMMIT`, commit its paths with the status files and its
     trailers. A conflict means two tasks overlapped: stop and sort it out before anything else
     is committed;
   - a task that listed `NEEDS:`, green or not → closed last: its changes are applied, then
     `dh-rig:implementer` finishes it in the main checkout with no `files_hint` limit, gate
     included, before its commit;
   - red past the ladder → `blocked` with the reason; with `stop_on_red: true` the run stops
     after this wave is closed;
   - then remove its worktree.

   `per_phase` → one commit for the wave, with every task's trailers.

Status moves as each agent hands over, written only by this skill. Agents never commit and never
write `tasks.json` or `tracker.md`.

## When not to

- `auto_commit: off`: each wave starts from HEAD, and without commits HEAD never moves, so the
  next wave wouldn't see the last one's code → one at a time.
- `isolation: inplace`: two agents would edit one tree → one at a time.
- Fewer than two tasks ready in any wave, or an XS/S feature, however many tasks it has: the
  setup costs more than it saves, and those tasks are built inline → one at a time.
- `R` tasks: they're one inline batch ([cycle](cycle.md#the-review-fix-batch)), never a wave.
