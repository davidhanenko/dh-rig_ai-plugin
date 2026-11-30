# Spec rules

What each section of `spec.md` holds and where it comes from, plus the AC rules. This is the only
place these rules are written. Read in steps 5–6 (draft and review) and by the Done when check; the
template, the critic and clarify-full point here.

## Where the content comes from

The glossary words win over anything else. Then come your answers in this run, then the brief
([brief-reuse.md](brief-reuse.md)), then the agents' results ([ideation.md](ideation.md)), then
`docs/architecture.md` and the files you named. Files you named are cited in §1 ¶4 only.

| Section | Holds | Comes from |
|---|---|---|
| §1 Context | ¶1 the problem and who has it · ¶2 why now · ¶3 the approach in 1–2 sentences · ¶4 sources used, and the override lines from the critic step | Step 2, step 3, the brief, the map (what the system already does or can't do) |
| §2 Goals | The outcomes the approach should bring, as many as there are; numbers go in §7 | Step 2 |
| §3 Non-goals | What's out of scope, each with its reason | Step 2, the brief, the map, the researcher's gap |
| §4 User stories | `US-NN`, as many as the feature needs: at least one per role this feature involves and per §2 goal | Step 2; roles from the glossary |
| §5 ACs | `AC-NN (US-NN) — <type>`, Given / When / Then; see below | §4 |
| §6 NFRs | Each row a numeric target and a production measurement. Unknown → §8 | Step 2, the map's limits |
| §6.1 Security / privacy | Data class, personal data, permission checks, abuse cases with the business response, whether a security review is needed | Step 2, the devils-advocate |
| §7 KPIs | Each baseline → target within a timeframe. Baseline 0 is fine for something new; unknown → how it will be measured, or §8 | Step 2 |
| §8 Open questions | `- [ ] <question>? Default now: <X>. — owner: <who>, due: <date or stage>` | Steps 2–7 |

No section is padded to reach a count. A section that doesn't apply gets `<!-- N/A: <reason> -->`.

## ACs

An AC says what the actor observes, in business terms, as Given / When / Then. There's no upper
limit. Tag each AC with its user story; a concurrent edge case is `AC-NNb`.

**Two floors**, checked after the draft and again after every §5 change. An AC moved to §8 no longer
counts.
1. Every user story kept has at least one AC. A user story left without one gets a new AC to review;
   dropping the whole user story is fine.
2. Each of the five types has an AC, or one line in §5, `N/A (<type>): <reason>`, saying why it
   can't apply here, e.g. "authorization: every user sees and does the same things". An empty type
   with no reason gets a new AC to review.

**The five types:**
1. **happy:** the actor completes the main flow → the system records it and confirms.
2. **error:** invalid input → the system blocks it and says why ("the actor is told that <field>
   must be <rule>").
3. **authorization:** the actor lacks permission (another tenant, another role, not the owner) → the
   system denies it or hides that it exists, with the reason in business terms.
4. **domain invariant:** the action breaks a named business rule → the system blocks it and names
   the rule in plain words.
5. **cross-context:** the action depends on state another part of the system owns → the system
   enforces that rule.

Allowed: glossary roles and objects, and rule names written as phrases ("no published lessons").

## Forbidden in §5

The Done when scan and the critic look for these, and a single hit fails the check:

| Token | Examples |
|---|---|
| HTTP verbs | `GET`, `POST`, `PUT`, `PATCH`, `DELETE` |
| URL paths | `/orders`, `/items/{id}`, `/api/v1/...` |
| Status codes | `200`, `201`, `400`, `401`, `403`, `404`, `409`, `500`, `503`, `5xx` |
| Error-code strings | anything matching `[a-z_]+\.[a-z_]+`, e.g. `order.not_owner` |
| Payloads | `{title, description}`, `{id, status: "draft"}` |
| SQL and drivers | `UNIQUE(...)`, `FK`, `INSERT`, `SELECT`, `UPDATE`, constraint names, a driver's or ORM's error type |

These details belong to api-full (method, path, status, error codes, payloads) and to
data-model-full or adr-aid (database rules).

**§1–§3** name no technology product either: no datastore, broker, framework or library. A
constraint you set (in the brief, or now) is the exception; it's quoted as yours. Picking the
technology is design-full's job.
