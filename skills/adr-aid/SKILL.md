---
name: adr-aid
model: inherit
effort: high
argument-hint: "[--in <module>] [<slug>] <decision> | <NNNN> | --from <PR | commit range>"
description: >
  Records one architecture decision made outside a design session as an ADR in
  docs/adr/NNNN-<title>.md, with its row in docs/adr/README.md. Use when the user says "ADR for
  {decision}", "document the decision on {topic}", "lock in the decision about {X}", or types
  /dh-rig:adr-aid. Checks the decision is worth a record and isn't recorded already, and shows the
  draft once; your OK makes it Accepted. --from <PR | commit range> lists the decisions in a diff
  that went in without one.
---

# adr-aid

Writes one ADR for a decision that's already made, or that another skill spotted. Quick by
default: it fills the record from the conversation, the code or the design document, shows it
once, and writes it when you agree. design-full writes its own ADRs while you design with it; this
skill is for everything else.

**Contents:** [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) · [Done when](#done-when) ·
[References](#references)

## Rules

- **One record, one decision.** Two decisions found together get two records.
- **One format.** Always design-full's [template](../design-full/templates/adr.md); never a
  variant.
- **Worth a record.** The same [gate](../design-full/references/blast-radius.md) as design-full:
  hard to undo, seen by more than one part, a real alternative.
- **Real options, real downsides.** At least two options that were actually possible, never a
  strawman. Consequences name the downsides as well as the gains; a record with only gains is a
  sales pitch.
- **A record is a choice and its reasons.** Not a changelog ("tried it, didn't work"), not a spec
  (ACs and NFRs stay in `spec.md`).
- **An Accepted record is never rewritten.** A changed decision gets a new record that marks the
  old one `Superseded by NNNN`. Only a Proposed record is edited in place.
- **Ask only what can't be found out.** What the conversation, the code, the diff or the design
  document says is read, not asked.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the draft comes back in the conversation, with no
  files and no commits. Outside a git repo: files are written, nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it.
- `<decision>`: what was decided, in a few words; the title comes from it. Not given → taken from
  the conversation, or asked once.
- `<slug>`: optional, the feature the decision belongs to. It only links the record to the
  feature's spec and design document; ADRs live in `docs/adr/` for the whole repo, or with module
  levels for the whole wrapper ([adr](../_shared/adr.md#where-they-live)).
- `<NNNN>`: an existing Proposed record to accept (step 5).
- `--from <PR number | commit range>`: catch-up. Reads that diff and its messages, lists the
  decisions in it that pass the gate and have no record, and records the ones you pick, one ADR
  each.
- Read when it's there:
  - `docs/adr/README.md`, the index; opening only the ADRs whose area matches the decision; in a
    module, each level's index, nearest first;
  - `docs/features/<slug>/spec.md` and `sad.md`: its key choices, decisions and risks give the
    context and the drivers;
  - `.claude/dh-rig.local.md`: `auto_commit`. Missing → the defaults in
    [settings-file](../_shared/settings-file.md). This skill never creates or changes it.
- Nothing is required: without a feature or a design document, the context comes from the
  conversation or the diff, and the record says so.

## Steps

1. **Gather.** Take the decision, the options that were on the table and why this one won, from
   the conversation, the code, the `--from` diff or the design document. Ask only for what none of
   them has, in one question ([ask-style](../_shared/ask-style.md)). Headless → no question: what's
   missing is listed in the output.

2. **Check it's worth a record**, against the [gate](../design-full/references/blast-radius.md):
   - 2 or 3 yes → go on;
   - 1 yes → one question, *Record it* or *Leave it*; recommend recording when the yes is "hard to
     undo";
   - 0 → say which questions said no, and one question: *Write it anyway* or *Don't*.

   With module levels, check the paths the decision governs too: some outside the wrapper's
   writable paths → it's not this level's to record. Say which level owns them all, and point to
   `/dh-rig:adr-aid --in <level> <decision>`; nothing is written here.

3. **Check it isn't recorded already.** Read `docs/adr/README.md` (create `docs/adr/` and the index
   with its header per [adr](../_shared/adr.md) when missing). Same decision already there:
   - Accepted → the new record supersedes it: the old one gets `status: Superseded by NNNN` and
     today's `updated_at`, and its index row changes too;
   - Proposed → edit that record instead of writing a new one.

   In a module, read each parent's index too: a parent's Accepted record on the same decision
   already holds here, and one this decision would contradict can only be superseded at its own
   level (`Needs <level>`).

4. **Draft.** `NNNN` is the highest number in `docs/adr/` plus one, four digits, never reused. Copy
   the template to `docs/adr/NNNN-<decision-in-kebab>.md`; the title names the decision ("Keep one
   payout table as the record"), never the topic ("Payout storage"). Fill every section per the
   template's notes: owner and deciders from the git user, `area` from the paths the decision
   governs, `ticket` when one is known. No design document → the Context says so. Show the whole
   draft once: *Accept*, or *Change these* (say which and how). Edits are applied and the draft is
   shown again.

5. **Status.**
   - Your OK → `Accepted`, `reviewers: []`.
   - You name someone who has to sign off → `Proposed`, with them in `reviewers`.
   - `adr-aid <NNNN>` later, after they agree → `Accepted`, `updated_at` today, the index row
     updated. A Proposed record is never enforced.

6. **Close the loop.** Add the record's row to `docs/adr/README.md` (number, title, status,
   area). The feature has a `sad.md` → add the record to its Decisions point. Fill `## Links`: up
   to the spec and the design point, across to a related or superseded ADR.

7. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → commit
   per [write-and-commit](../_shared/write-and-commit.md), one commit per document:
   - the record with its index row: `docs: ADR-NNNN <title>`;
   - a record it replaced: `docs: ADR-NNNN superseded`;
   - the design document: `docs(<scope>): <slug> sad.md`.

   Fail → no commits, and the output names what failed. Then:
   - **called by another skill** ("Record now"): one line with the file, the status and the
     commit, and control goes back to that skill;
   - **run on its own:** the [handoff](../_shared/handoff.md) utility block. What I did: the gate
     result, the file, the status, `self-check: N/8 pass`, the commits. Review: the record and the
     index. Run next: the skill that was waiting for it, when there is one, with `/clear` first
     (recommended); otherwise nothing.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk:

1. `NNNN` is the next free number in `docs/adr/`, and the record has its row in the index.
2. The title names the decision, not the topic.
3. At least two options under *Considered options*, each one actually possible.
4. *Consequences* has at least one negative.
5. `status` is `Accepted`, or `Proposed` with `reviewers` filled.
6. `## Links` points to the spec and the design point, or the Context says there is no design
   context.
7. When the feature has a `sad.md`, its Decisions point lists the record.
8. A record it replaced says `Superseded by NNNN` in its file and in the index.

## References

- [../design-full/templates/adr.md](../design-full/templates/adr.md): the one ADR format (step 4).
- [../design-full/references/blast-radius.md](../design-full/references/blast-radius.md): when a
  decision is worth a record (step 2).
- [../_shared/adr.md](../_shared/adr.md): where ADRs live, the index, how other skills catch
  decisions and call this one.
- [../_shared/ask-style.md](../_shared/ask-style.md): how the questions are phrased.
