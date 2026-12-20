# Finding the feature and sorting the bug

Read in step 2: which feature owns the bug, whether it was fixed before, which of the cases it
is, and what each case changes. Step 6 reads [A new criterion](#a-new-criterion).

## Finding the feature

1. Take the nouns from the bug line: the things and the actions (`discount`, `apply`, `order`),
   not the symptoms (`duplicate row`, `500`).
2. Search `docs/features/*/spec.md` for them. Rank the features by hits; hits in §4–§5 count
   more than hits in §1–§2. With module levels, search every wrapper's
   (`git ls-files '*docs/features/*/spec.md'`) and name each hit with its level
   (`billing/refunds`); the code path then says which wrapper makes the fix.
3. One clear winner → go on. Several, or none while specs exist → ask once, listing the
   candidates and "none of these". Never pick one silently. A `<slug>` you gave is checked the
   same way: a spec with no hits is said, not assumed.

## Fixed before?

Search the feature's `_fixes/*.md` for the same symptom words. With no spec, search the commit
history instead: `git log --grep "^Fix:"` and read the bodies. A match means this bug, or one
close to it, was fixed before and its test let it back in. Read that record first, name it in
the new record's `recurrence_of`, and make the old test stricter rather than writing a second
one.

## Three questions, in order

1. Does a §5 criterion describe what should have happened? No → **not covered**.
2. Does what happened break that criterion as written? No → check the feature and the
   criterion again: the bug may live elsewhere, or it isn't one.
3. Could someone build from the criterion, read fairly, and still get this behaviour? Yes →
   **unclear criterion**. No → **regression**.

Question 3 decides the most. A regression means the code left a clear criterion: only the code
changes. An unclear criterion means the spec allowed the bug: the wording changes too, or the
next build brings it back within the rules.

**No spec:** there's no `docs/features/`, or no spec plausibly owns the bug (it lives in code
written before any spec). The questions are skipped.

## What each case changes

- **Regression:** the test checks the criterion as written; the spec stays, and the criterion
  is read again. The record's "Spec change": "none: AC-NN was right".
- **Unclear criterion:** the test checks the wording you agreed; the criterion is reworded. The
  record shows the wording, before → after.
- **Not covered:** the test checks the new criterion, added to §5. The record quotes it.
- **No spec:** the test checks the behaviour from the bug line; nothing to change. The record
  says "no spec in this repo".

## A new criterion

Written like every other in §5 (spec-full's [rules](../../spec-full/references/spec-rules.md#acs)):
the next free id, the story it belongs to, one of the five types, Given / When / Then in what
the user sees, no HTTP verbs, paths or codes. The marker goes on the heading line:

```md
### AC-09 (US-02) — domain invariant <!-- added-by-fix: 11/27/2026 -->

**Given** a buyer has applied a discount to an order
**When** the buyer applies it again
**Then** the order keeps one discount and the buyer is told it's already applied
```

The marker records where the criterion came from, nothing more. tests-full, build-full and
review-full treat it like any other criterion. It has already been missed once, so the next
review checks it at least as strictly as the rest: its pinning test is the least it needs, not
proof that it's covered.
