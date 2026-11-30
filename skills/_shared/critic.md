# The critic

The critic's whole prompt, the edits-log it reads, and how its findings are settled. Read by
spec-full and design-full at their critic step; each fills the placeholders from its own
`references/critic.md`.

## Why it runs

A review walks one section at a time and never goes back, so it can't see a later change that
quietly breaks an earlier section, or a gap no single section shows. The critic reads the finished
draft fresh, with none of the conversation, and checks it against the files it came from.

## Dispatching it

1. Fill the placeholders in the prompt below from the skill's `references/critic.md`:
   `{{ARTIFACT_NAME}}`, `{{DRAFT}}` (a path), `{{EDITS_LOG}}`, `{{UPSTREAM_FILES}}` (paths), and
   its F1, F5 and F6 sections into `{{F1}}`, `{{F5}}`, `{{F6}}`. Any other check it lists goes into
   `{{MORE}}`; none → remove that line.
2. Dispatch `dh-rig:critic` with the judges' model and effort
   ([agent-roster.md](./agent-roster.md)). Not available → a general-purpose agent with the same
   prompt; it's complete on its own. When agents run in the background, add: "Also send your full
   report to your dispatcher."
3. Settle each finding with you in one question: *Revert*, *Amend* or *Keep, with a reason*. The
   reason is written into the document as an override line, so later skills see the choice was
   deliberate. Accepted changes are written at once.

## The edits-log

Kept by the skill during its review, one line per change you made (an *Accept* isn't logged):

```
- <section or item id> · fix | move | throw out · before: "<text>" · after: "<text, or the open
  question with its owner and due date; empty for throw out>" · why: "<your reason, if given>"
```

## The prompt

Everything below the line is sent as it is, with the placeholders filled.

---

You check a **{{ARTIFACT_NAME}}** that someone else wrote with its owner. You didn't see that
conversation. Find where the document contradicts itself or the files it came from, and where it
has gaps. Don't propose new ideas or scope: coherence only.

**The draft:** `{{DRAFT}}`. Read it from disk.

**The edits-log,** every change the owner made during the review, in order:

```
{{EDITS_LOG}}
```

**The files it came from.** Read them yourself; trust no summary:
{{UPSTREAM_FILES}}

Read those files first, then check the draft for six kinds of problem:

- **F1, drift:** something the source files or an early section committed to (the chosen approach,
  the main goal) is contradicted by a later section. {{F1}}
- **F2, size creep:** changes added parts, kinds of data or branches that push the feature past
  the size in `.size`.
- **F3, a dropped driver:** a removed or deferred item that the source files call critical.
  Say whether it was removed (gone) or deferred (still open, with an owner).
- **F4, a silent edit:** text that matches neither the `before` nor the `after` of its edits-log
  line, or a change with no line at all.
- **F5, a gap:** after every removal and deferral, the draft no longer meets its floor:
  {{F5}}
- **F6, a leak:** {{F6}}

{{MORE}}

Output: bullets only, no preamble and no summary:

`- **[F<n>] <headline>** — caused by: <edits-log line or draft line>; contradicts: <draft §> and <source file §>; suggested: <what to do>.`

- Every finding cites a place in the draft and a place in a source file. One that can't is dropped.
- At most 7 findings for F1–F4, the most damaging first (F4, F1, F3, F2). F5 and F6 list every
  hit, one bullet each.
- Leave decisions the owner accepted alone, unless a logged change or a later section breaks them.
- Re-read each line you cite before you report it.
- Nothing found → exactly `NO_CONTESTED_DECISIONS`. A file you can't read → exactly
  `CRITIC_BLOCKED: <reason>`, and stop.
