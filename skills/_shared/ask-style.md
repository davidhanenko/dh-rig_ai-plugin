# Asking

How a skill words a question and how it reviews a draft with you. Read by every skill that asks,
at its first question. How many questions a run asks is set by the depth
([interview-depth.md](./interview-depth.md)); interview-full words its own questions (its SKILL.md).

## A question

- **Ask only what can't be found out.** What's in your message, on disk, in the settings or in the
  code is read, not asked.
- **The question:** one or two sentences: what's being decided and why it matters now.
- **Each option:**
  - `label`: the action, 1–5 words ("Accept", "Record as an ADR", "Stop"). The recommended option
    comes first, marked "(Recommended)".
  - `description`: one or two sentences: what happens next, and the catch when there is one
    ("existing users have to log in again").
- **Plain words.** A technical term gets a few words of meaning the first time it appears: "a
  backfill (a script that fills the new column for every existing row)".
- **Independent questions go together** in one call (up to four); a question whose options depend
  on an earlier answer waits for it.

```
Question: "AC-04 says 'shortly'. How long can a payout take before it counts as late?"
- label: "15 minutes (Recommended)"
  description: "The number in §6 for webhook retries, so the two agree."
- label: "1 hour"
  description: "Looser; support tickets about late payouts would start later."
- label: "Move to an open question"
  description: "Goes to §8 with an owner and a due date; tasks-full can't plan the timeout until
    it's answered."
```

## Reviewing a draft

The draft is shown whole first, then one of these, by depth and by skill:

| When | The question |
|---|---|
| A whole draft (tasks-full, data-model-full, api-full, adr-aid) | *Accept* · *Change these* (say which and how) |
| A section at medium (spec-full, clarify-full, design-full, ux-full, tests-full) | *Accept* · *Change these* · *Walk me through each* |
| An item at hard, or after *Walk me through each* | *Accept* · *Fix it* · *Move to an open question* · *Throw it out* |
| easy | The assumptions made for you and the draft, with one veto question; a vetoed assumption becomes its own question |

- **Fix it:** you give the new wording; it's redrafted and asked once more. The second answer
  stands.
- **Move to an open question:** it leaves the section for the open questions (spec §8, `sad.md`
  §11, …) with an owner and a due date or stage. Without both, it isn't deferred: ask for them.
- **Throw it out:** it's removed. When the section can't be without it (a user story's only AC),
  a replacement is offered once.

Each settled section is written at once (write-and-commit), and a settled section isn't reopened:
drift between sections is the critic's job ([critic.md](./critic.md)). Every change you make goes
into the critic's edits-log.

## Without a question tool

Codex and Cursor have none: the same question with numbered options in plain text, then stop and
wait for the answer ([tool-adapters.md](./tool-adapters.md)). A missing tool is never a reason to
skip a question or answer it for you. Headless runs ask nothing ([Headless](#headless)).

## Headless

A run that nobody can answer while it runs (`claude -p`, CI, a scheduled job) is headless only for
the questions your message leaves open. An answer the message already gives, including *Accept*
for a review or "take your recommendation", is your answer given in advance: use it, don't ask,
and write and commit as usual. A skill's headless rule (no files, a stop, a point listed as open)
applies only when a question it needs has no answer in the message, and it never guesses one.
