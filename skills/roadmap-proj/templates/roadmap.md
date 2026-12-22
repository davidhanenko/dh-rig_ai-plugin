---
updated_at: "<MM/DD/YYYY>"
---

# Roadmap: <product or scope>

The idea broken into steps, written by `/dh-rig:roadmap-proj`. Run it again to update. A
decomposition, not a promise: no dates outside Shipped and no scores; the order is the priority,
and each step's solution lives in its spec.

## Destination

<!-- instruction: one sentence: what is true, and for whom, once the last step ships. Not a list. -->

<one sentence>

## Steps

<!-- instruction: one row per step, a slice someone can use, not a layer. Source: the brief or PRD
section it comes from (`idea-brief.md §2 Problem`); no source, no step. Size: XS–XL per
_shared/size-matrix.md, or fog when the step can't be stated yet; a fog row points to Not yet
specified. Status: idea | spec'd | building | in review | shipped; the skills in roadmap-proj's
Sync hooks keep it current, and from spec'd on the step links `docs/features/<slug>/`. A module
step, one module's whole direction (_shared/wrappers.md), links `<module>/docs/roadmap.md` (the
module's map until it has a roadmap), is never spec'd from here, and takes only idea | building |
shipped, read from the module's roadmap. Its Step text is the module's name and that link, nothing
more (`billing → [billing's roadmap](app/billing/docs/roadmap.md)`): its parts live in its own
docs. No dependency column: edges live in the graph. -->

| # | Step | Source | Size | Status |
|---|---|---|:---:|---|
| 1 | <what someone can do after it> | <doc §> | S | idea |
| 2 | <step> | <doc §> | M | idea |
| 3 | <step> → [Not yet specified](#not-yet-specified) | <doc §> | fog | idea |

## Not yet specified

<!-- instruction: in scope, but not stated precisely enough to cut. One area each, never pre-cut
into tasks. An area leaves once it's been looked into, and its step gets a real size. -->

| Area | What we'd have to learn | Blocks | How it gets sharpened |
|---|---|:---:|---|
| <area> | <what nobody has looked at yet> | 3 | <a recon pass, a prototype, a talk with …> |

## Out of scope

<!-- instruction: left out on purpose, each with its reason. Nothing here becomes a step unless the
owner changes the scope. -->

- <thing>: <why>

## Needs from other levels

<!-- instruction: only when a step needs a change that another level owns (_shared/wrappers.md):
the hub's wiring, a shared library, a root migration, a module's code. A module this level builds
on is no need: its change is part of the step. One row each, never cut into a step here. No such
need → delete this section. -->

| Step | Needs | From | Raised with |
|---|---|---|---|
| 2 | <what> | <level> | `/dh-rig:<skill> <slug> --in <level>` |

## Open decisions

<!-- instruction: what's still undecided. Type: research (a lookup an agent can close) | prototype
(has to be built to be known) | grilling (needs a talk with a person) | task (decided, not done).
Owner: agent | human, a role, never a name; grilling is always human. -->

| # | Question | Type | Owner | Blocks |
|---|---|:---:|:---:|:---:|
| D1 | <the question, stated precisely> | research | agent | 2 |

## Decisions so far

<!-- instruction: one line each, with a link to where the decision lives (an ADR, a spec, a
thread). Never the reasoning. -->

- <gist> → [`<where>`](<path>)

## Dependency graph

<!-- instruction: the only place edges live: the step ids, each edge labeled with its reason (data
model, UI zone, auth, …). An edge you can't justify in one line doesn't belong. -->

```mermaid
flowchart LR
  s1["1 · <short>"] -->|<reason>| s2["2 · <short>"]
```

## Execution path

<!-- instruction: waves from the graph: a step sits in a later wave than everything it depends on.
Steps in one wave (`1 ∥ 4`) touch different zones, the modules or UI areas from
docs/architecture.md, so they can run as parallel lanes. With no map, a zone that isn't a real
path is marked `(new)`. Fog steps never enter a wave. -->

| Wave | Steps | Zone per step | Unlocks |
|:---:|---|---|---|
| 1 | 1 | `<path>` | 2 |
| 2 | 2 | <zone> (new) | — |

## Shipped

<!-- instruction: history, the only place with dates. -->

| Step | Shipped | Link |
|---|---|---|
| <step> | <MM/DD/YYYY> | <PR or changelog> |
