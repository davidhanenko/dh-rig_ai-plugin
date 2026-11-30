<!-- instruction: written to docs/features/<slug>/changelog.md in step 4. For someone who didn't
build the feature: what it does now and why, not a file list. Delete every comment when done. -->

# <slug>: <one-line summary>

<!-- instruction: today's date, MM/DD/YYYY. -->
Shipped <MM/DD/YYYY>.

**What:** <what someone can do now that they couldn't before, in plain words>.

**Why:** <the problem it solves, from [the spec](spec.md) §1–§2>. <The decisions behind it:
[ADR-NNNN](../../adr/NNNN-<title>.md), or drop this sentence.>

**How to use:** <the page, command or call, with a short example from
[the contract](contracts/), or drop this line when there's no contract>.

**For the deploy:**

<!-- instruction: one line each; write "none" rather than leaving a line out. -->

- Migration: <name, applied on deploy, how it's undone>, or none.
- Settings or flags: <new environment variables, config, feature flags>, or none.
- Rollback: <how to back it out: undo the migration, revert the deploy>.

**Criteria delivered:** <AC-01 … AC-NN, each with its outcome in a few words>.

**Left open:** <the findings deferred in review, each with its [§8](spec.md) owner and due
date>, or none.
