# The ADR gate: when a decision gets its own record

What makes a decision worth an ADR. design-full scores each decision you accept against it (step
5); adr-aid uses it to check that a decision is worth recording.

## The three questions

1. **Hard to undo.** If we changed our mind in three months, would the rework take three days or
   more?
   - Yes: how the data is stored, whether two parts call each other directly or through events,
     the id format, how users are authenticated, how data is split across servers.
   - No: one library for another that does the same job, a timeout value, a name.
2. **Seen by more than one part.** Does it change something two or more parts rely on: an event's
   shape, an error format, a pagination rule, a column other parts read?
   - No: a function inside one part, a log line only one part writes.
3. **A real alternative.** Would someone reading the code in six months reasonably ask "why not
   X?" Only options that are actually possible count. An option an existing constraint already
   rules out isn't an alternative: no ADR for using the language the repo is written in.

## Scoring

- **2 or 3 yes → an ADR**, with no question.
- **1 yes → borderline:** one question, *Record as an ADR* or *Keep it in the document*.
  Recommend the ADR when the one yes is "hard to undo".
- **0 → the document only**, as one line with its reason.

There is no target count. The gate alone decides: most features write none, a large feature or a
new service a few.

## Before the commit

- Every ADR this run wrote is in §9 of the document and in `docs/adr/README.md`.
- Each one has its outcome, not only its context, and every option you were shown.
- Each one still passes the gate on a second look. A config value that slipped through goes back
  into the document.
- A decision kept in the document that now looks hard to undo is promoted to an ADR.

## What an ADR isn't

- A record of the option you rejected: rejected options go under *Considered options* in the ADR
  of the chosen one.
- A quality goal: goals live in §1 and §10; an ADR records a choice made because of one.
- A problem: the title names the decision (`0003-sliding-window-counter`), never the topic
  (`0003-rate-limiting`).
