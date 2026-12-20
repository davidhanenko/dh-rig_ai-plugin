# The self-check

How a skill checks its own output before it commits and hands off. Read by every skill at its
Done when step.

1. **A counted list.** Each skill's **Done when** is a numbered list of items you can check
   without judgment: a grep, a count, a file that exists, a value from a fixed set. "Every §4 user
   story has an AC" is an item; "the spec is clear" is not.
2. **Checked on disk.** The items are checked against the files as written, because that's what the
   next skill reads. A run that writes nothing (Plan Mode, a no-write mode) checks what it printed.
3. **Fixed at most twice.** A failing item is fixed and the list run again, two rounds at most.
   What still fails is named with what was tried; it's never passed over quietly.
4. **Then the commits.** All items pass → the commits
   ([write-and-commit.md](./write-and-commit.md)). One fails → no commits, and the handoff says
   which. An item that needs a commit's SHA is marked "after the commits" in Done when, and checked
   then; a failure there is reported, not undone.
5. **Reported in one line.** *What I did* in the [handoff](./handoff.md) says
   `self-check: 6/6 pass`, or `self-check: 5/6, <item> failed` with the reason. An item for a case
   this run isn't (an empty repo, a module level when the project has none) isn't counted.

A critic, reviewer or devils-advocate judges the content; the list checks the structure. A skill
with one of those runs both, and the list doesn't repeat what the agent judges.
