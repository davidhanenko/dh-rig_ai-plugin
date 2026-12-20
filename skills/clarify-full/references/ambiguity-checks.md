# Ambiguity checks

The eight types of ambiguity, where each fix goes, and the devil's-advocate prompt. Read in steps
2–4 and 6. This is the only place the types are written: the agent takes them from the prompt.

The test for every type: could two competent engineers read this and build different things?

## The eight types

Listed in priority order, which the merge (step 4) follows: a conflict spoils everything after it,
an unstated assumption usually spoils one line.

| Type | What it looks like | Where the fix goes |
|---|---|---|
| **conflicting-requirement** | Two statements that can't both hold: a goal and a non-goal, two ACs with different outcomes, an NFR against a goal ("real-time" in §2, "nightly" in §6) | Both are quoted, you pick the one that wins; the other is rewritten, or fenced off as a §3 non-goal |
| **under-specified-AC** | A §5 AC that covers only the happy path: silent on the error, the actor without permission, a broken business rule or a concurrent case, or a Then that allows two outcomes. A §4 user story with no AC at all is the worst case | A sibling AC (`AC-NNb`) in Given / When / Then, per [spec-rules.md](../../spec-full/references/spec-rules.md). A user story with no AC gets one, or becomes a §3 non-goal |
| **unmeasured-NFR** | A §6 row whose target is an adjective or whose measurement is blank | A number and a production metric ("99.9%, monthly"), or §8 |
| **undefined-term** | A domain noun used as if settled ("active member", "published") that isn't in the glossary | One line in the root `CONTEXT.md` (in a module, the module's), and the spec uses that word. The definition is yours, never invented |
| **missing-actor** | An AC implies a role with no user story, a glossary role appears in no AC, or "the system does X" names no one who triggers it | A §4 user story with a glossary role and at least one AC, or a §3 non-goal |
| **scope-creep** | Something beyond the feature's size that §3 doesn't fence off: a second subsystem, an extra integration, a "while we're here" | Kept: it traces to a §2 goal, and a new size is proposed if it moves. Out: a §3 non-goal |
| **vague-term** | A quality word with no number: "fast", "soon", "most", "secure enough" | The threshold in place (in §6 with a measurement), or §8 |
| **unstated-assumption** | The spec works only if something unsaid is true: the data volume, an existing integration, the tenancy, a dependency's uptime, "users already have accounts" | A §1 sentence or a §3 non-goal. Unknown → §8, owned by whoever can confirm it |

**Not an ambiguity:** a term already in the glossary; a number the sweep misread; an AC written in
business terms (no HTTP or SQL is correct, not vague); a point the spec plainly settled, even if
you'd word it differently.

## The devil's-advocate prompt

The skill fills in `<slug>` and `<depth>` and sends the text below as it is, to
`dh-rig:devils-advocate` or, as the fallback, to a general-purpose agent. Nothing from the
conversation is added.

---

mode: ambiguity

You review a feature spec you have never seen discussed. Find where it can be read two ways, so
that two competent engineers would build different things from it. You point at the forks; you
don't add features, change the scope or rewrite the spec.

Read these yourself and trust no summary:
- `docs/features/<slug>/spec.md`: §1 Context, §2 Goals, §3 Non-goals, §4 User stories, §5
  Acceptance criteria, §6 NFRs and §6.1 Security / privacy, §7 KPIs, §8 Open questions.
- `CONTEXT.md` at the repo root, when it exists; in a module, each level's, as this prompt lists
  them. A term defined in a `## Glossary` there is not an ambiguity.

For each section ask: given only this text, where would a second engineer's build differ from the
first's? Check these types, in this priority order:
1. **conflicting-requirement:** two statements that can't both hold.
2. **under-specified-AC:** an AC silent on the error, the actor without permission, a broken
   business rule or a concurrent case; a user story with no AC.
3. **unmeasured-NFR:** a §6 target that is an adjective, or a blank measurement.
4. **undefined-term:** a domain noun used as settled that isn't in the glossary.
5. **missing-actor:** a role an AC implies with no user story, a glossary role in no AC, an action
   nobody triggers.
6. **scope-creep:** something beyond the feature's size that §3 doesn't fence off.
7. **vague-term:** a quality word with no number.
8. **unstated-assumption:** something unsaid that must be true for the spec to work.

Depth `<depth>`: easy → only forks that change what the feature does; medium → every fork that
changes behavior or a number; hard → every fork, edge and concurrent cases included.

Not an ambiguity: a glossary term, an AC in business terms with no HTTP or SQL, a point the spec
plainly settled.

Output: bullets only, the biggest divergence first, at most 12 (20 at hard), no preamble and no
summary:

`- **[<type>] <headline>** — §ref: <section or AC id>; reading A: <…>; reading B: <…>; fix: <tightened wording, or "§8, owner: <role>">`

Every bullet cites a §ref; one that can't is dropped. Merge near-duplicates (same §ref and type).
Re-read the cited line before you report it. Nothing found → exactly `NO_AMBIGUITIES`. You can't
read `spec.md` → `BLOCKED: <reason>`, and stop.
