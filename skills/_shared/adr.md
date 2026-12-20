# ADRs

Where decision records live, how a decision gets caught, and how the records are read and kept
current. Read by design-full and adr-aid when they write one, by tasks-full and docs-keeper when
they catch one, and by every skill and agent that checks work against them.

## Where they live

- **The records:** `docs/adr/NNNN-<the-decision>.md`, one numbering per wrapper: the project's in
  the root `docs/adr/`, a module's in its own ([wrappers.md](./wrappers.md)). `NNNN` is the
  highest number + 1, four digits, never reused. The format is
  [design-full's template](../design-full/templates/adr.md), the only one. Across levels a record
  carries its level's name: `billing/ADR-0002`.
- **Which wrapper records it:** the one that owns every path the decision governs. A decision that
  reaches past the wrapper the run works in isn't recorded there: the run reports
  `Needs <level>: record <decision>` and points to `/dh-rig:adr-aid --in <level>`.
- **The index:** `docs/adr/README.md`, one row per record; the skill that writes or changes a
  record updates its row in the same run, creating the file when it's missing:

  ```markdown
  | ADR | Title | Status | Area |
  |---|---|---|---|
  | 0007 | Use time-sortable ids | Accepted | `lib/ids/**`, orders |
  ```

- A feature's `sad.md` §9 lists the records the feature made, linking to `docs/adr/`.

## How a decision gets caught

The gate is design-full's [three questions](../design-full/references/blast-radius.md): hard to
undo, seen by more than one part, a real alternative.

- **design-full** asks them for each decision you accept and writes the record in the same run.
- **tasks-full** asks nothing: a hard-to-undo choice in its design notes becomes an `adr-aid`
  suggestion in its handoff.
- **docs-keeper** ends its report with `ADR candidate: <title> — <why>`, for you to record with
  `/dh-rig:adr-aid` or leave.
- **adr-aid** records one decision made anywhere, quickly: drafted from the conversation, the code
  or a diff, shown once, and your OK makes it Accepted. When someone else has to agree it's
  written `Proposed` with them as reviewers, and `adr-aid <NNNN>` accepts it later.
  `adr-aid --from <PR | commit range>` lists the decisions in a diff that went in without a record.

## How they're read

Read `docs/adr/README.md` first, and open a record only when its **Area** matches the files or
modules being touched. In a module, read the index of each level in the chain, nearest first: a
parent's Accepted records hold in the module too. With qmd installed, `qmd query "<topic>"` finds
records by topic ([lookup-order.md](./lookup-order.md)).

## How they're enforced

Only `Accepted` records count; a `Proposed` or `Superseded` one doesn't. The `reviewer` checks the
diff against the Accepted records of the chain whose area it touches and reports a contradiction as
a finding ("contradicts ADR-0007", or "contradicts project/ADR-0007" from a module). plan-feature puts the ones for the touched areas in its invariants
table. A decision that holds for every change is also linked
from CLAUDE.md's Key invariants.

## How they're kept current

A record is never rewritten once Accepted. A new record that replaces it sets the old one's status
to `Superseded by NNNN` with today's `updated_at`, and both index rows change.
