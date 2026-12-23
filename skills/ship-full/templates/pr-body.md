<!-- instruction: the PR description, drafted in step 7. The same body works for
`gh pr create --body-file` and `glab mr create --description`. Paths are from the repo root.
Delete every comment before it's used. -->

## Summary

<1–3 sentences: what this ships and why. Spec: `docs/features/<slug>/spec.md`.>

## Criteria

<!-- instruction: every criterion in spec §5, from step 3. Marks: ran it · test only · check by
hand. -->

| Criterion | Outcome | Checked | Evidence |
|---|---|---|---|
| AC-01 | <the outcome in a few words> | ran it | <what was done → what came back> |
| AC-02 | <…> | test only | `<test file:line>` |
| AC-03 | <…> | check by hand | <why; the steps and what to look for> |

## Checks

- Unit tests: <command → result>
- Integration tests: <command → result, or not run and why>
- Lint: <result, or none in this repo>
- Type check: <result, or none in this repo>
- Build: <command → result>
- Changed after the review: <`<short SHA>` <what changed>, read and tested in the session>, or none.

<!-- instruction: that line lists the code commits after the record's `reviewed_to`, and the fixes
the record says were made in the session after the reviewer ran. -->

## Left open

<!-- instruction: each finding review-full ruled "defer", with its spec §8 owner and due date. -->

- <finding> (owner: <name>, due: <MM/DD/YYYY>), or none.

## Design

<!-- instruction: only the files that exist. -->

- Spec: `docs/features/<slug>/spec.md`
- Review: `docs/features/<slug>/_review/review-<date>.md`
- Architecture: `docs/features/<slug>/sad.md`
- Decisions: `docs/adr/NNNN-<title>.md`
- Data model: `docs/features/<slug>/data-model.md`
- Contract: `docs/features/<slug>/contracts/<openapi.yaml or api.md>`
- Changelog: `docs/features/<slug>/changelog.md`

## Commits

<!-- instruction: the feature's commits, `<short SHA> <subject>`, each with its Task: id. -->

## For the deploy

- Migration: <name, applied on deploy, how it's undone>, or none.
- Settings or flags: <any>, or none.
- Rollback: <how to back it out>.
