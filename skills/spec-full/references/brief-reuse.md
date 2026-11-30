# Reusing an interview brief

What spec-full takes from an interview-full brief, and what it still asks. Read in steps 2–3, only
when a brief exists.

## Which brief

`docs/features/<slug>/idea-brief.md` first, else `docs/idea-brief.md`. A brief is optional; without
one, step 2 asks from scratch.

- **Same idea?** The brief must be about this feature. A product brief covers more: specify only
  this feature's part of it, never the whole product. It's about another idea, or it's unclear →
  ask which source applies. Never edit a brief that isn't this feature's.
- **Ready?** Read `outcome` in its frontmatter; §7 gives the reasons.

| `outcome` | What spec-full does |
|---|---|
| `ready-for-feature` | Reuse it. |
| `ready-for-roadmap` | A product brief: reuse it for this feature's part only. |
| `needs-evidence` | Say so in one line, carry each unknown into §8 as an open question with its owner, and go on. |
| `reframe` or `stop` | One question: proceed anyway, or go back to `/dh-rig:interview-full`. Proceed → record that choice in §1 ¶4. |

A brief's age, or the fact that it exists, doesn't make it ready.

## What to take from it

- Your raw idea (§1), the problem, who's affected, the outcome you'd see, the scope, the non-goals
  and the constraints.
- The decisions you accepted, the options you rejected and why, and the open questions with owners.
- The evidence, with its class: owner-reported, source-verified, assumption or unknown.

What you say now wins over the brief, and the change is noted in the edits-log. A conflict between
two sources is shown to you, never settled silently. A recommendation you didn't accept is still a
proposal. Before relying on a "source-verified" claim, open the source it cites; facts that change
over time are checked again.

## What still gets asked

Only what the spec needs and the brief doesn't hold: the behavior a user can observe, the user
stories, the ACs, the NFR numbers and how they're measured. Who it's for, and why this direction,
aren't asked again. A technical constraint from the brief stays a constraint (in §1 or §6), traced
to its brief section; it's never dropped or made optional, and it never turns into a technology
name in an AC.

## Agents (step 3)

Before dispatching an agent, name the gap it closes. The brief already settled it with evidence and
an accepted decision → cite that section instead. Hard depth doesn't reopen a settled direction or
invent three approaches or a RICE score. A fact about this codebase → `dh-rig:researcher` with
`mode: fact-check`, not a competitor table. A risk in an accepted assumption →
`dh-rig:devils-advocate` with `mode: interview`. §1 ¶3 cites only what actually ran or what the
brief holds.

## Before writing

The spec cites the brief sections it took from (§1 ¶4). Unknowns stay visible, and a verified
source is kept apart from a claim. Check that the spec keeps the agreed constraints, doesn't bring
back rejected scope, and doesn't turn an open blocker into an AC with a guessed answer. The critic
gets the brief path and your corrections.
