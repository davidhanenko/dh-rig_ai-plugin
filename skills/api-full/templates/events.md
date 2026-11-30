---
status: Draft
owner: "<git user>"
reviewers: []
updated_at: "<MM/DD/YYYY>"
---

# Events — <slug>

<!-- instruction: only when a background flow in sad.md §6 (a webhook, a schedule, a queue, an
outside callback) sends something another part reads. One block per event. Every number here
comes from the flow; a number the flow doesn't give is an open point, not a guess. Names use the
terms in CONTEXT.md and the repo's naming for events. -->

## How events travel

- **Carried by:** <the queue, scheduler or webhook the repo already uses> (`<file:line>`).
- **Delivery:** <at least once / exactly once>, **order:** <by `<field>` / none>.

## `<event name in the repo's style>`

**Sent by:** <the part, and the flow step> — sad.md §6 <flow> step N.
**Read by:** <each part or job that acts on it>.

| Field | Type | Rules | From |
|---|---|---|---|
| `<field>` | <type> | <required, nullable> | `data-model.md` `<entity>.<col>` |

- **A repeat is skipped by:** <the event id, a unique column, a status check>.
- **Retries:** <how many, how far apart>.
- **After the last failure:** <where it goes and who sees it>.
- **Changing it later:** adding an optional field is fine; removing or renaming a field is a new
  event version, and readers ignore fields they don't know.

## Open points

- <question>, owner <skill or person>, due <when>.
