# The spec critic (step 7)

What spec-full puts into the shared critic prompt. Read in step 7. The prompt, its F1–F6 classes
and the output format are in [../../_shared/critic.md](../../_shared/critic.md); fill its
placeholders with the values below and dispatch `dh-rig:critic`.

## Placeholders

- **`{{ARTIFACT_NAME}}`:** "Feature spec (context, goals, user stories, acceptance criteria, NFRs,
  KPIs)".
- **`{{DRAFT}}`:** the path `docs/features/<slug>/spec.md`. The critic reads it from disk.
- **`{{EDITS_LOG}}`:** the step-6 edits-log, plus your corrections to the brief.
- **`{{UPSTREAM_FILES}}`**, which the critic reads itself:
  - the root `CONTEXT.md`, for roles and terms;
  - the idea brief, when one was reused ([brief-reuse.md](brief-reuse.md));
  - the files you named in your message (paths only).

## F5: what the spec must hold

- §4 has a user story for each role this feature involves and for each §2 goal.
- Both AC floors in [spec-rules.md](spec-rules.md): every kept user story has an AC, and each of
  the five types has an AC or an `N/A` line. An AC moved to §8 doesn't count. Also check that each
  `N/A` reason is true for this feature: "authorization: N/A" on a feature with owners and roles is
  a finding.
- Every §6 row has a number and a measurement.
- Every §8 question has an owner and a due date or stage.

## F6: details that leaked

List every forbidden token in §5 ([spec-rules.md](spec-rules.md)), one bullet per AC:

```
- **[F6] AC-NN has forbidden tokens:** "<snippet>"; hits: <token>, <token>; suggested: say what the actor observes, and leave the detail to api-full.
```

Also flag a technology name in §1–§3 that isn't a constraint the owner set.

## F1: the approach drifted

An edit or drop that touched a user story or AC tied to §1 ¶3 → check that §1 ¶3 still describes
the spec as it now stands.

## The brief

When a brief was reused, check the spec against its accepted scope and constraints, its rejected
options, the limits of its evidence and your corrections. Flag:
- a claim promoted from assumption to fact;
- a blocking unknown answered by a guess;
- a constraint lost while it was reworded.

Don't ask for competitor tables or RICE scores the brief already made unnecessary.
