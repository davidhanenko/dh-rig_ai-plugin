# Depth: easy, medium, hard

How much a skill asks you versus decides itself. Read at step 1 by spec-full, clarify-full,
design-full, ux-full and tests-full. interview-full reads the same setting as its question ceiling
(its SKILL.md).

## How it's set

`--depth=easy|medium|hard`, else `interview_depth` in `.claude/dh-rig.local.md`, else `medium`.
No question: the skill says the depth in one line, with what it means for this run ("medium: one
review question per section"), and you can change it at any point. Only config-proj changes the
setting.

## What each level does

- **easy:** the skill decides what can be undone later, lists those assumptions ("Assumed: <what>
  = <value>, because <why>"), and you veto them with the draft in one question. It still asks what
  is hard to undo or can't be found out.
- **medium:** one review question per section ([ask-style.md](./ask-style.md#reviewing-a-draft)).
- **hard:** one question per decision, each with its trade-off; edge cases pushed harder; in
  spec-full, the strategist, the analyst and RICE also run
  ([ideation](../spec-full/references/ideation.md)).

Each skill's step 1 says what the three levels mean for it.

## What depth never changes

Coverage is the same at every depth; easy reaches it by deciding, hard by asking:

- every spec §4 user story has an AC, and each of the five AC types has an AC or
  `N/A (<type>): <reason>`;
- with a design document, every user story has a flow, and every AC is in a flow or on its
  `Not a flow` line;
- every open question has an owner and a due date or stage;
- every criterion traces through to a task, a test and the review.

A decision that coverage depends on, and that can't be inferred, is asked at every depth.
