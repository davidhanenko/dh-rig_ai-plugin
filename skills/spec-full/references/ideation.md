# Checking the approach (step 3)

Which agents run before the draft, what each returns, and how it lands in the spec. Read in step 3,
only when an agent may run.

Every agent here is read-only, starts with a clean context, and stays at product level: no
datastore, framework, library or broker names. The confirmed approach becomes §1 ¶3. A brief that
already settled the approach comes first → [brief-reuse.md](brief-reuse.md).

## When each one runs

Facts and risk decide, not depth. Nothing applies → no agents, and §1 ¶3 states the approach that
follows from the idea.

| Agent | Runs when | Returns |
|---|---|---|
| `dh-rig:researcher` | An outside fact, or how others solve this, could change the approach. `mode: competitive`; a fact about this codebase → `mode: fact-check` instead | A cited table (product, URL, features, value 1–5, gap), each row with date and query, and the biggest gap in one line |
| `dh-rig:devils-advocate` | The change touches access, data or a public contract, or is hard to undo. `mode: failure` | 5–10 ways it fails, each with how it would show in monitoring, churn or an incident |
| `dh-rig:strategist` | Hard depth, or you ask | Three approaches (Simplicity, Differentiation, Balanced), each with thesis, for whom, outcome metric, trade-off and effort |
| `dh-rig:analyst` | After the strategist returns | A 3×3 matrix (engineer, executive and UX views × the three approaches), each cell scored +, 0 or − |
| RICE + feasibility (inline) | With the strategist | See below |

**Order:** the researcher, strategist and devils-advocate are dispatched together, in one message;
the analyst is dispatched once the strategist's approaches are in. The size never adds an agent: on
an XS/S feature, the researcher's table may be one `N/A: internal tool` row.

## The prompt

An agent sees only its prompt ([agent-roster](../../_shared/agent-roster.md)). Put in it:
- the idea in your words;
- the step-2 answers;
- the root `CONTEXT.md` path; in a module, each level's, nearest first;
- the brief path, with the accepted decisions and evidence it holds;
- the exact gap to close.

At hard depth, the devils-advocate also gets the leading approach. The namespaced agent isn't
available → a general-purpose agent with the same prompt (the researcher also needs `WebSearch`
and `WebFetch`). No web access → keep the researcher's `RESEARCH_LIMITED` result as a noted gap.
Never invent competitors.

## RICE and feasibility (hard only)

- **RICE**, a priority score: Reach × Impact × Confidence ÷ Effort. Propose each number from what's
  known (reach from the user segments, impact from the problem and the analyst's executive view,
  confidence from the open unknowns, effort from the approaches), then confirm them with you in one
  question. You're never asked to make the numbers up.
- **Feasibility:** read the repo for similar shipped features. Propose tech, skills and time, each
  as yes or no with the feature that shows it, and confirm in the same question.

## Into the spec

- **The approach:** one recommendation in 3–5 sentences, citing what actually ran (the researcher's
  gap, the sharpest failure mode, and at hard the RICE score, feasibility and a matrix cell).
  Confirmed with you in one question: *Accept*, *Pick another* or *Leave open* (→ §8). It becomes
  §1 ¶3.
- **The researcher's gap** may also give a §3 non-goal.
- **The failure modes:** the sharpest one goes to §6.1 abuse cases; the rest to §8 if they're open.
- **The runners-up** go to §8 only if you want them tracked.

Plan Mode: everything here is read-only, so it runs; the results stay in the conversation.
