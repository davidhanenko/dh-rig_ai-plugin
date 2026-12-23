# Trying it for real: which criteria, how, and the three marks

Read in step 3. The tests passed in build-full and the review checked the code; this step runs
the feature and looks at what it does.

## Which criteria are run

Every criterion in spec §5 gets a line. The most important ones are run for real: 3, or all of
them when the spec has fewer. A wide feature can run more. Most important means the ones whose
failure costs the most:

1. money, stored data, or who can see or do what;
2. the outcome of the main user story (the first in §4);
3. a criterion a fix added or touched (in the review, by fix-aid or here), since that's where
   something already went wrong once.

## How a criterion is run

Start the app the way the repo does: its dev or start script, or the commands in
`docs/architecture.md`. Then use the feature through the surface the criterion names:

- an HTTP endpoint → call it;
- a server action, a job, a library function → call it from a short script or the repo's console;
- a CLI command → run it;
- a page → open it, with a browser tool when this session has one;
- a background flow (`contracts/events.md`) → trigger it and look at what the reader received.

Look for the outcome the criterion names, not only for "no error". Use the local or test setup
only: a local database, a test network, a sandbox account. Stop what you started when done.

## What's never run here

A step that spends money, signs or sends a blockchain transaction, sends a real email or message,
or writes to a database other people use. The criterion is marked "check by hand", with the steps.
A missing runtime (no Docker, a service that needs keys this session doesn't have) is the same.

## The three marks

- **ran it:** run in this session and the outcome seen. Evidence: what was done → what came
  back, e.g. «AC-03: applied the same code twice → one discount row».
- **test only:** not run; its test from the review stands. Evidence: the test's `file:line`,
  from the review record's criteria table, or from the fix that added it since.
- **check by hand:** can't be run here. Evidence: why, then the steps and the outcome to look
  for.

A criterion run and failed isn't a mark: it's fixed and run again, or it stops the ship
([fixing here](../SKILL.md#fixing-here)).
