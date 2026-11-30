# What design-full's critic gets and checks

The design-full part of the critic's prompt (step 7). The shared dispatch and the six failure
classes are in [../../_shared/critic.md](../../_shared/critic.md); this file fills its
placeholders and narrows three of the classes.

## Placeholders

- **`{{ARTIFACT_NAME}}`:** "design document for a large feature or a service (12 points, plain
  text)".
- **`{{DRAFT}}`:** `sad.md` as written at the end of step 6.
- **`{{EDITS_LOG}}`:** the edits-log, plus one line per ADR this run wrote:
  `ADR-NNNN <title> (from §N, because <which gate questions said yes>)`.
- **`{{UPSTREAM_FILES}}`** (paths only; the critic reads them itself):
  - `docs/features/<slug>/spec.md`: goals, user stories, ACs, NFRs, open questions, any decision
    overrides;
  - the root `CONTEXT.md`: the roles and terms;
  - `docs/architecture.md`: the stack, the modules, the conventions;
  - `docs/adr/README.md` and each ADR this run wrote.

## F5: what must still be there

After every drop and every move to an open question:

- all 12 points are filled or say `N/A: <reason>`;
- §4 names the surfaces; every §5 part has a path and what it's built like (or "nothing to copy");
- every §6 flow names its ACs and uses only §5 parts and §3 outside systems;
- every spec §4 user story has a flow and every §5 AC is in a flow or on the `Not a flow` line;
  every background flow keeps its skip of work already done, its retries and its last-failure path;
  every step that reads or writes stored data still names the key it's found by;
- §9 and the ADR files agree, both ways;
- every open question in §11 has an owner and a due date or stage.

## F6: what must not leak in

- **An invented number:** a §10 check with a number spec §6 doesn't have, or one rounded from it.
- **A strawman option:** an ADR option that a §2 constraint, an Accepted ADR or the map already
  rules out.
- **A rule against the repo:** a §2 or §8 line that contradicts `docs/architecture.md` or
  CLAUDE.md with no decision override saying why.
- **Endpoints in the flows:** HTTP verbs, paths or status codes in §6; those belong to api-full.

## F1: drift from the key choices

A §4 choice or a §1 goal that a later point quietly contradicts. For example, §4 decides that one
part only writes payouts, but a §6 flow writes them from another part; or §1's first goal is "never
paid twice" and no §10 check tests it. Cite the §4 or §1 line and the line that breaks it.
